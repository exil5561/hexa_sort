import 'dart:math' as math;

enum MoonPhase { ready, playing, won, lost }

enum Threat { crab, low, high }

typedef MoonLight = ({double at, double height});
typedef MoonThreat = ({double at, Threat kind});

/// Times refer to the instant the object passes the centre of the leaf.
/// The same timeline drives the scene, hit tests and the course indicator.
class MoonRun {
  static const duration = 26.0;
  static const target = 18;
  static const speed = 4.3;
  static const bossArrival = 13.5;
  static const threats = <MoonThreat>[
    (at: 2.8, kind: Threat.crab),
    (at: 5.4, kind: Threat.crab),
    (at: 8.3, kind: Threat.crab),
    (at: 10.5, kind: Threat.crab),
    (at: 12.2, kind: Threat.crab),
    (at: 16.0, kind: Threat.low),
    (at: 18.1, kind: Threat.high),
    (at: 20.2, kind: Threat.low),
    (at: 21.9, kind: Threat.low),
    (at: 23.4, kind: Threat.high),
    (at: 24.95, kind: Threat.low),
  ];

  static final lights = <MoonLight>[
    for (final t in [.45, 2.8, 5.4, 8.3, 10.5, 12.2, 16.0, 20.2, 21.9, 24.95])
      if (t == 5.4 || t == 12.2 || t == 20.2) ...[
        (at: t - .22, height: 2.45),
        (at: t + .12, height: 3.95),
        (at: t + .42, height: 4.7),
        (at: t + .72, height: 3.45),
      ] else ...[
        (at: t - .24, height: 2.25),
        (at: t, height: 2.95),
        (at: t + .24, height: 2.25),
      ],
    for (final t in [18.1, 23.4])
      for (final dt in [-.27, 0.0, .27]) (at: t + dt, height: .65),
  ];
  final collected = <MoonLight>{};
  final hits = <MoonThreat>{};
  MoonPhase phase = MoonPhase.ready;
  int get hearts => 3 - hits.length;
  bool get ended => phase == MoonPhase.won || phase == MoonPhase.lost;
  double time = 0, height = 0, velocity = 0;
  double sinceHit = 10, sinceLand = 10, sinceLight = 10, sinceJump = 10;
  int jumps = 0;
  double _buffer = 0;
  final void Function(String sound)? onSound;
  MoonRun({this.onSound});

  static double distance(double at, double time) => (at - time) * speed;
  static double threatHeight(Threat kind) => switch (kind) {
    Threat.high => 2.52,
    Threat.low => .57,
    Threat.crab => .45,
  };

  void tap() {
    if (ended) return;
    phase = MoonPhase.playing;
    if (jumps == 2 || (velocity < -6 && height < .6)) {
      _buffer = .12;
      return;
    }
    if (sinceJump < .12) return;
    _jump();
  }

  void _jump() {
    jumps++;
    velocity = jumps == 1 ? 10.4 : 9.25;
    sinceJump = 0;
    _buffer = 0;
    onSound?.call(jumps == 1 ? 'jump' : 'spring');
  }

  void advance(double seconds) {
    while (seconds > 0 && phase == MoonPhase.playing) {
      final dt = math.min(seconds, 1 / 120);
      _step(dt);
      seconds -= dt;
    }
  }

  void _step(double dt) {
    final previous = time;
    time += dt;
    if (time >= bossArrival && previous < bossArrival) onSound?.call('gloom');
    sinceLand += dt;
    sinceJump += dt;
    sinceHit += dt;
    sinceLight += dt;
    _buffer -= dt;
    if (jumps > 0) {
      height += velocity * dt - 11.6 * dt * dt;
      velocity -= 23.2 * dt;
      if (height <= 0) {
        height = velocity = 0;
        jumps = 0;
        sinceLand = 0;
        onSound?.call('splash');
        if (_buffer > 0) _jump();
      }
    }
    for (final light in lights) {
      if ((light.at - time).abs() > .22 || collected.contains(light)) continue;
      final dx = distance(light.at, time);
      final dy = light.height - (height + .64);
      if (dx * dx + dy * dy < .82) {
        collected.add(light);
        sinceLight = 0;
        onSound?.call(collected.length == target ? 'checkpoint' : 'pickup');
      }
    }
    for (final threat in threats) {
      if (sinceHit < 1 || (threat.at - time).abs() > .2) continue;
      final dx = distance(threat.at, time);
      final dy = threatHeight(threat.kind) - (height + .58);
      if (dx * dx + dy * dy < .82 && hits.add(threat)) {
        sinceHit = 0;
        onSound?.call('slam');
        if (hearts == 0) {
          phase = MoonPhase.lost;
          onSound?.call('fail');
          return;
        }
      }
    }
    if (time >= duration) {
      time = duration;
      phase = collected.length >= target ? MoonPhase.won : MoonPhase.lost;
      onSound?.call(phase == MoonPhase.won ? 'win' : 'fail');
    }
  }
}
