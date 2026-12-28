import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/core/storage/save_game_repository.dart';
import 'package:hexa_bloom/features/adventure/adventure.dart';
import 'package:hexa_bloom/features/adventure/adventure_levels.dart';
import 'package:hexa_bloom/features/progression/application/progress_controller.dart';
import 'package:hexa_bloom/features/settings/application/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

Adventure _world(List<String> rows) => Adventure(AdventureMap.parse(rows));

void _play(
  Adventure run,
  double seconds, {
  double move = 0,
  bool jump = false,
}) {
  for (var i = 0; i < seconds / Adventure.stepTime; i++) {
    run.step(move: move, jump: jump);
  }
}

List<AdventureEventKind> _kinds(Adventure run) => [
  for (final event in run.events) event.kind,
];

/// Searches for inputs that lead Pip to [reached] without losing a heart.
/// Returns null when the whole reachable space was tried in vain.
Adventure? _solve(
  Adventure start,
  bool Function(Adventure run) reached,
  double Function(Adventure run) targetX,
) {
  // Buckets by distance to the target act as a simple priority queue.
  final buckets = <int, List<Adventure>>{};
  final seen = <int>{};
  void push(Adventure run, bool held) {
    final key = Object.hash(
      (run.x * 4).round(),
      (run.y * 4).round(),
      (run.vy / 5).round(),
      (run.vx / 4).round(),
      run.grounded,
      held,
      (run.time * 1.2).floor() % 7,
      switch (run.boss) {
        final boss? when boss.awake => Object.hash(
          boss.health,
          (boss.x * 2).round(),
          (boss.y * 2).round(),
          boss.safe > 0,
          (boss.rest * 4).round(),
          boss.leaps,
          Object.hashAll([for (final wave in boss.waves) wave.x.round()]),
          Object.hashAll([
            for (final g in run.gloomlings)
              if (g.alive && g.x > boss.left) g.x.round(),
          ]),
        ),
        _ => 0,
      },
    );
    if (seen.add(key)) {
      buckets
          .putIfAbsent(
            ((run.x - targetX(run)).abs() + (run.time - start.time) * 2.5)
                .round(),
            () => [],
          )
          .add(run);
    }
  }

  var high = 0.0;
  var far = 0.0;
  push(start, false);
  for (var tries = 0; tries < 60000 && buckets.isNotEmpty; tries++) {
    final best = buckets.keys.reduce((a, b) => a < b ? a : b);
    final list = buckets[best]!;
    final run = list.removeLast();
    if (list.isEmpty) buckets.remove(best);
    for (final jump in const [true, false]) {
      final next = Adventure.copy(run);
      for (var i = 0; i < 12; i++) {
        next.stepRunner(jump: jump);
        if (next.hearts != start.hearts) break;
        if (reached(next)) return next;
        if (next.y > high) high = next.y;
        if (next.x > far) far = next.x;
      }
      if (next.hearts == start.hearts &&
          next.status == AdventureStatus.playing) {
        push(next, jump);
      }
    }
  }
  if (_debug) {
    // ignore: avoid_print
    print('seen ${seen.length} high $high far $far');
  }
  return null;
}

const _debug = bool.fromEnvironment('SOLVER');

void main() {
  test('Seed Garden 1 has a three-star route with only forward jumps', () {
    final run = Adventure(AdventureLevels.all.first.build());
    // At 25 fps, each press lasts 11 frames. No braking or walking back.
    const presses = {
      0,
      56,
      72,
      97,
      141,
      190,
      204,
      222,
      246,
      301,
      350,
      369,
      387,
    };
    var heldUntil = 0;
    for (
      var frame = 0;
      frame < 500 && run.status == AdventureStatus.playing;
      frame++
    ) {
      if (presses.contains(frame)) heldUntil = frame + 11;
      while (run.time + Adventure.stepTime <= (frame + 1) / 25 + 1e-8) {
        run.stepRunner(jump: frame < heldUntil);
      }
    }
    expect(run.status, AdventureStatus.won);
    expect(run.stars, 3);
    expect(run.hearts, 3);
  });

  test('Pip runs, is stopped by walls and stands on the ground', () {
    final run = _world(['.....#..', 'P....#..', '########']);
    _play(run, 2, move: 1);
    expect(run.x, closeTo(5 - Adventure.halfWidth, .01));
    expect(run.y, 1);
    expect(run.grounded, isTrue);
  });

  test('holding jump goes higher than a tap', () {
    double peak(double hold) {
      final run = _world([for (var i = 0; i < 9; i++) '....', '.P..', '####']);
      var best = 0.0;
      for (var i = 0; i < 120; i++) {
        run.step(jump: i * Adventure.stepTime < hold);
        if (run.y > best) best = run.y;
      }
      return best - 1;
    }

    expect(peak(1), closeTo(3.3, .15));
    expect(peak(.05), lessThan(2));
  });

  test('a lucky hex pays once and a brick pops', () {
    final lucky = _world(['.?..', '....', '....', '.P..', '####']);
    _play(lucky, .5, jump: true);
    _play(lucky, .5);
    _play(lucky, .5, jump: true);
    expect(lucky.petals, 3);
    expect(lucky.tileAt(1, 4), AdventureTile.spent);

    final brick = _world(['.b..', '....', '....', '.P..', '####']);
    _play(brick, .4, jump: true);
    expect(brick.tileAt(1, 4), AdventureTile.empty);
    expect(_kinds(brick), contains(AdventureEventKind.smash));
  });

  test('platforms let Pip through from below and carry from above', () {
    final run = _world(['....', '....', '.=..', '....', '.P..', '####']);
    _play(run, .45, jump: true);
    _play(run, .6);
    expect(run.y, 4);
  });

  test('landing on a Gloomling beats it, walking into one hurts', () {
    final walk = _world(['....', 'P..g', '####']);
    while (walk.hearts == 3 && walk.time < 3) {
      walk.step(move: 1);
    }
    expect(walk.hearts, 2);
    expect(walk.gloomlings.single.alive, isTrue);

    final stomp = _world(['P...', '....', '....', 'g...', '####']);
    _play(stomp, .6);
    expect(stomp.gloomlings.single.alive, isFalse);
    expect(stomp.hearts, 3);
  });

  test('falling returns to the checkpoint and the third time ends the run', () {
    final run = _world(['P.C.......F', '####.....##']);
    _play(run, .5, move: 1);
    expect(run.checkpoint, 0);
    for (var lives = 2; lives >= 0; lives--) {
      while (run.hearts > lives) {
        run.step(move: 1);
      }
      if (lives > 0) expect(run.x, 2.5);
    }
    expect(run.status, AdventureStatus.lost);
  });

  test('a lift carries Pip sideways', () {
    final run = _world(
      ['P..........', '...........']..insert(1, 'h..........'),
    );
    _play(run, 2.7);
    expect(run.grounded, isTrue);
    expect(run.x, greaterThan(3.5));
    expect(run.hearts, 3);
  });

  group('the Gloom', () {
    Adventure den({int power = 0}) => Adventure(
      AdventureMap.parse([
        for (var i = 0; i < 8; i++) '${'.' * 17}G.....',
        'P...........B....G...F.',
        '#' * 23,
      ], power: power),
    );

    /// Drops Pip onto its head.
    void stomp(Adventure run) {
      final boss = run.boss!;
      while (boss.safe > 0) {
        run
          ..x = boss.left + 1
          ..safe = 1
          ..step();
      }
      run
        ..x = boss.x
        ..y = boss.y + 2.5
        ..vy = -3
        ..grounded = false;
      final before = boss.health;
      for (var i = 0; i < 120 && boss.health == before; i++) {
        run
          ..x = boss.x
          ..step();
      }
      expect(boss.health, before - 1);
    }

    test('sleeps until Pip comes near, then leaps at it and hurts', () {
      final run = den();
      _play(run, 3);
      expect(run.boss!.awake, isFalse);
      while (!run.boss!.awake) {
        run.step(move: 1);
      }
      final from = run.boss!.x;
      _play(run, 6);
      expect(run.boss!.x, lessThan(from));
      expect(run.hearts, lessThan(3));
      expect(
        _kinds(run),
        containsAllInOrder([
          AdventureEventKind.bossWake,
          AdventureEventKind.bossLeap,
          AdventureEventKind.bossSlam,
        ]),
      );
    });

    test('keeps the gate shut until it is beaten', () {
      final run = den()
        ..x = 9
        ..step();
      expect(run.tileAt(17, 1).solid, isTrue);
      for (var hits = run.boss!.maximumHealth; hits > 0; hits--) {
        expect(run.boss!.beaten, isFalse);
        stomp(run);
      }
      expect(run.boss!.beaten, isTrue);
      expect(_kinds(run), contains(AdventureEventKind.bossDown));
      expect(run.tileAt(17, 1).solid, isFalse);
      final hearts = run.hearts;
      _play(run, 5, move: 1);
      expect(run.status, AdventureStatus.won);
      expect(run.hearts, hearts);
    });

    test('sends waves along the ground in later gardens only', () {
      for (final (power, waves) in const [(0, 0), (1, 2)]) {
        final run = den(power: power)..x = 6;
        while (!_kinds(run).contains(AdventureEventKind.bossSlam)) {
          run
            ..safe = 1
            ..step();
        }
        expect(run.boss!.waves, hasLength(waves));
      }
    });
  });

  test('results are saved, open the next level and pay only once', () async {
    SharedPreferences.setMockInitialValues({});
    final saveGame = SaveGameRepository(await SharedPreferences.getInstance());
    final container = ProviderContainer(
      overrides: [saveGameRepositoryProvider.overrideWithValue(saveGame)],
    );
    addTearDown(container.dispose);
    final controller = container.read(progressProvider.notifier);
    PlayerProgress progress() => container.read(progressProvider);
    final before = progress().currency;

    expect(progress().adventureOpen(2), isFalse);
    expect(controller.completeAdventure(1, stars: 2, petals: 10).petals, 20);
    expect(controller.completeAdventure(1, stars: 1, petals: 9).petals, 0);
    expect(controller.completeAdventure(1, stars: 3, petals: 12).petals, 7);
    expect(progress().currency, before + 27);
    expect(progress().adventureOpen(2), isTrue);

    final loaded = PlayerProgress.fromJson(saveGame.loadProgress());
    expect(loaded.adventureStars, {1: 3});
    expect(loaded.adventurePetals, {1: 12});
  });

  test(
    'bonus records survive reload without changing numbered levels',
    () async {
      SharedPreferences.setMockInitialValues({});
      final saveGame = SaveGameRepository(
        await SharedPreferences.getInstance(),
      );
      final container = ProviderContainer(
        overrides: [saveGameRepositoryProvider.overrideWithValue(saveGame)],
      );
      addTearDown(container.dispose);
      final before = container.read(progressProvider);
      expect(before.moonBest, 0);
      container.read(progressProvider.notifier)
        ..completeMoonRun(23)
        ..completeMoonRun(34)
        ..completeMoonRun(18);
      final saved = PlayerProgress.fromJson(saveGame.loadProgress());
      expect(saved.moonBest, 34);
      expect(saved.adventureOpen(2), isFalse);
      expect(saved.currency, before.currency);
      expect(saved.savedQuests?.counts['adventureLevels'], 3);
    },
  );

  test('a won tower pays, opens the next one and is saved', () async {
    SharedPreferences.setMockInitialValues({});
    final saveGame = SaveGameRepository(await SharedPreferences.getInstance());
    final container = ProviderContainer(
      overrides: [saveGameRepositoryProvider.overrideWithValue(saveGame)],
    );
    addTearDown(container.dispose);
    final before = container.read(progressProvider).currency;
    container.read(progressProvider.notifier)
      ..completeTower(won: false, petals: 5)
      ..completeTower(won: true, petals: 30);
    final loaded = PlayerProgress.fromJson(saveGame.loadProgress());
    expect(loaded.towerWins, 1);
    expect(loaded.currency, before + 35);
  });

  group('every level', () {
    for (final level in AdventureLevels.all) {
      test('${level.number} can be finished with all three stars', () {
        final map = level.build();
        expect(map.stars, hasLength(3));
        expect(map.checkpoints, isNotEmpty);
        var run = Adventure(map);
        // Every level begins with a tap.
        for (var i = 0; i < 12; i++) {
          run.stepRunner(jump: true);
        }
        final stars = map.stars.toList()
          ..sort((a, b) => (a % map.width).compareTo(b % map.width));
        for (final star in stars) {
          final next = _solve(
            run,
            // Landing safely afterwards is part of it.
            (run) => !run.starsLeft.contains(star) && run.grounded,
            (_) => star % map.width + .5,
          );
          expect(
            next,
            isNotNull,
            reason: 'Star at column ${star % map.width} is out of reach.',
          );
          run = next!;
        }
        while (!(run.boss?.beaten ?? true)) {
          final health = run.boss!.health;
          final next = _solve(
            run,
            (run) => run.boss!.health < health,
            (run) => run.boss!.x,
          );
          expect(next, isNotNull, reason: 'The Gloom keeps $health hearts.');
          run = next!;
        }
        final end = _solve(
          run,
          (run) => run.status == AdventureStatus.won,
          (_) => map.goal.x,
        );
        expect(end, isNotNull, reason: 'The goal is out of reach.');
        expect(end!.stars, 3);
        expect(end.time, inInclusiveRange(12, 120));
      });
    }
  });
}
