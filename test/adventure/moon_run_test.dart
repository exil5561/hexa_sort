import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/features/adventure/moon_run.dart';

void main() {
  test('waiting is safe, and a third tap cannot grant a third jump', () {
    final run = MoonRun()..advance(10);
    expect(run.phase, MoonPhase.ready);
    expect(run.time, 0);
    run
      ..tap()
      ..advance(.4)
      ..tap()
      ..advance(.2);
    final speed = run.velocity;
    expect(run.height, greaterThan(3));
    run.tap();
    expect(run.velocity, speed);
    run.advance(.9);
    expect(run.jumps, 0);
  });

  test('each collision costs one heart and defeat stops the run', () {
    final run = MoonRun()
      ..tap()
      ..advance(3.2);
    expect(run.hearts, 2);
    run.advance(10);
    expect(run.phase, MoonPhase.lost);
    expect(run.hearts, 0);
    final end = run.time;
    run
      ..tap()
      ..advance(4);
    expect(run.time, end);
  });

  test('the entire light trail is reachable without damage', () {
    final run = MoonRun();
    for (final time in [
      0.0,
      2.36,
      4.96,
      5.4,
      7.84,
      10.04,
      11.76,
      12.2,
      15.56,
      19.76,
      20.2,
      21.44,
      24.52,
    ]) {
      run
        ..advance(time - run.time)
        ..tap();
    }
    run.advance(2);
    expect(run.phase, MoonPhase.won);
    expect(run.hearts, 3);
    expect(run.collected, containsAll(MoonRun.lights));
  });

  test('single jumps suffice, the extra jump is optional', () {
    final run = MoonRun()..tap();
    for (final enemy in MoonRun.threats.where((e) => e.kind != Threat.high)) {
      run
        ..advance(enemy.at - .45 - run.time)
        ..tap();
    }
    run.advance(2);
    expect(run.phase, MoonPhase.won);
    expect(run.hearts, 3);
    expect(run.collected.length, lessThan(MoonRun.lights.length));
  });
}
