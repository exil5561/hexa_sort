import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../features/worlds/domain/world_definition.dart';

enum WorldVisualQuality { low, medium, high }

enum WorldLayerKind {
  distantCloud,
  farIsland,
  midCloud,
  creature,
  nearIsland,
  foreground,
}

class WorldLayerPlacement {
  const WorldLayerPlacement({
    required this.kind,
    required this.assetPath,
    required this.x,
    required this.y,
    required this.scale,
    required this.opacity,
    required this.parallaxSpeed,
    required this.phase,
  });

  final WorldLayerKind kind;
  final String assetPath;
  final double x;
  final double y;
  final double scale;
  final double opacity;
  final double parallaxSpeed;
  final double phase;

  String get signature =>
      '${kind.name}:$assetPath:${x.toStringAsFixed(3)}:'
      '${y.toStringAsFixed(3)}:${scale.toStringAsFixed(3)}:'
      '${opacity.toStringAsFixed(3)}:${parallaxSpeed.toStringAsFixed(3)}';
}

class DynamicWorldLayout {
  const DynamicWorldLayout({required this.layers, required this.particles});

  final List<WorldLayerPlacement> layers;
  final List<Offset> particles;

  String get signature => [
    ...layers.map((layer) => layer.signature),
    ...particles.map(
      (particle) =>
          'p:${particle.dx.toStringAsFixed(3)},${particle.dy.toStringAsFixed(3)}',
    ),
  ].join('|');

  factory DynamicWorldLayout.generate({
    required WorldDefinition world,
    required int seed,
    WorldVisualQuality quality = WorldVisualQuality.high,
    int progressionStage = 0,
  }) {
    final random = math.Random(Object.hash(world.id, seed, progressionStage));
    final layers = <WorldLayerPlacement>[];
    int countFor(int low, int medium, int high) => switch (quality) {
      WorldVisualQuality.low => low,
      WorldVisualQuality.medium => medium,
      WorldVisualQuality.high => high,
    };

    WorldLayerPlacement placement(
      WorldLayerKind kind,
      List<String> pool, {
      required double x,
      required double y,
      required double scaleMin,
      required double scaleMax,
      required double opacityMin,
      required double opacityMax,
      required double speed,
    }) => WorldLayerPlacement(
      kind: kind,
      assetPath: pool[random.nextInt(pool.length)],
      x: x,
      y: y,
      scale: scaleMin + random.nextDouble() * (scaleMax - scaleMin),
      opacity: opacityMin + random.nextDouble() * (opacityMax - opacityMin),
      parallaxSpeed: speed * (.82 + random.nextDouble() * .36),
      phase: random.nextDouble() * math.pi * 2,
    );

    for (var index = 0; index < countFor(2, 3, 4); index++) {
      layers.add(
        placement(
          WorldLayerKind.distantCloud,
          world.cloudSet,
          x: random.nextDouble(),
          y: .08 + random.nextDouble() * .28,
          scaleMin: .26,
          scaleMax: .46,
          opacityMin: .18,
          opacityMax: .38,
          speed: .018,
        ),
      );
    }
    for (var index = 0; index < countFor(1, 2, 2); index++) {
      layers.add(
        placement(
          WorldLayerKind.farIsland,
          world.farIslandSet,
          x: index.isEven
              ? .03 + random.nextDouble() * .14
              : .82 + random.nextDouble() * .14,
          y: .47 + random.nextDouble() * .25,
          scaleMin: .18,
          scaleMax: .3,
          opacityMin: .42,
          opacityMax: .68,
          speed: .009,
        ),
      );
    }
    for (var index = 0; index < countFor(1, 2, 3); index++) {
      layers.add(
        placement(
          WorldLayerKind.midCloud,
          world.cloudSet,
          x: random.nextDouble(),
          y: .18 + random.nextDouble() * .34,
          scaleMin: .18,
          scaleMax: .34,
          opacityMin: .3,
          opacityMax: .56,
          speed: .035,
        ),
      );
    }
    if (progressionStage >= 1 || world.id == 'butterfly_meadow') {
      for (var index = 0; index < countFor(1, 1, 2); index++) {
        layers.add(
          placement(
            WorldLayerKind.creature,
            world.creatureSet,
            x: random.nextDouble(),
            y: .12 + random.nextDouble() * .22,
            scaleMin: .11,
            scaleMax: .18,
            opacityMin: .62,
            opacityMax: .9,
            speed: .065,
          ),
        );
      }
    }
    if (progressionStage >= 2) {
      layers.add(
        placement(
          WorldLayerKind.nearIsland,
          world.nearIslandSet,
          x: random.nextBool() ? -.12 : .76,
          y: .49 + random.nextDouble() * .14,
          scaleMin: .34,
          scaleMax: .48,
          opacityMin: .72,
          opacityMax: .94,
          speed: .006,
        ),
      );
    }
    if (progressionStage >= 3) {
      layers.add(
        placement(
          WorldLayerKind.foreground,
          world.foregroundSet,
          x: random.nextBool() ? -.22 : .5,
          y: .78,
          scaleMin: .48,
          scaleMax: .68,
          opacityMin: .82,
          opacityMax: 1,
          speed: .003,
        ),
      );
    }
    final particleCount = countFor(10, 18, 28) + progressionStage * 2;
    return DynamicWorldLayout(
      layers: List.unmodifiable(layers),
      particles: List.unmodifiable(
        List.generate(
          particleCount,
          (_) => Offset(random.nextDouble(), random.nextDouble()),
        ),
      ),
    );
  }
}

class DynamicWorldBackground extends StatefulWidget {
  const DynamicWorldBackground({
    required this.world,
    required this.seed,
    super.key,
    this.reducedMotion = false,
    this.quality = WorldVisualQuality.high,
    this.progressionStage = 0,
    this.child,
  });

  final WorldDefinition world;
  final int seed;
  final bool reducedMotion;
  final WorldVisualQuality quality;
  final int progressionStage;
  final Widget? child;

  @override
  State<DynamicWorldBackground> createState() => _DynamicWorldBackgroundState();
}

class _DynamicWorldBackgroundState extends State<DynamicWorldBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 28),
  )..repeat();
  late DynamicWorldLayout _layout = _generateLayout();

  DynamicWorldLayout _generateLayout() => DynamicWorldLayout.generate(
    world: widget.world,
    seed: widget.seed,
    quality: widget.quality,
    progressionStage: widget.progressionStage,
  );

  @override
  void didUpdateWidget(covariant DynamicWorldBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.world.id != widget.world.id ||
        oldWidget.seed != widget.seed ||
        oldWidget.quality != widget.quality ||
        oldWidget.progressionStage != widget.progressionStage) {
      _layout = _generateLayout();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final asset in widget.world.assetPaths) {
      precacheImage(AssetImage(asset), context);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    child: widget.child,
    builder: (context, child) {
      final progress = widget.reducedMotion ? 0.0 : _controller.value;
      return LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          return Stack(
            fit: StackFit.expand,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      widget.world.lighting.skyTop,
                      widget.world.lighting.skyMiddle,
                      widget.world.lighting.skyBottom,
                    ],
                    stops: const [0, .56, 1],
                  ),
                ),
              ),
              _AtmosphericHaze(
                color: widget.world.lighting.haze,
                seed: widget.seed,
              ),
              for (final kind in const [
                WorldLayerKind.distantCloud,
                WorldLayerKind.farIsland,
              ])
                for (final layer in _layout.layers.where(
                  (layer) => layer.kind == kind,
                ))
                  _AnimatedWorldAsset(
                    layer: layer,
                    progress: progress,
                    canvasSize: size,
                    reducedMotion: widget.reducedMotion,
                  ),
              _SunLighting(
                color: widget.world.lighting.haze,
                seed: widget.seed,
              ),
              for (final kind in const [
                WorldLayerKind.midCloud,
                WorldLayerKind.creature,
                WorldLayerKind.nearIsland,
              ])
                for (final layer in _layout.layers.where(
                  (layer) => layer.kind == kind,
                ))
                  _AnimatedWorldAsset(
                    layer: layer,
                    progress: progress,
                    canvasSize: size,
                    reducedMotion: widget.reducedMotion,
                  ),
              CustomPaint(
                painter: _WorldParticlePainter(
                  particles: _layout.particles,
                  progress: progress,
                  accent: widget.world.lighting.accent,
                  particleSet: widget.world.particleSet,
                  reducedMotion: widget.reducedMotion,
                ),
              ),
              for (final layer in _layout.layers.where(
                (layer) => layer.kind == WorldLayerKind.foreground,
              ))
                _AnimatedWorldAsset(
                  layer: layer,
                  progress: progress,
                  canvasSize: size,
                  reducedMotion: widget.reducedMotion,
                ),
              ?child,
            ],
          );
        },
      );
    },
  );
}

class _AnimatedWorldAsset extends StatelessWidget {
  const _AnimatedWorldAsset({
    required this.layer,
    required this.progress,
    required this.canvasSize,
    required this.reducedMotion,
  });

  final WorldLayerPlacement layer;
  final double progress;
  final Size canvasSize;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    final moving =
        layer.kind == WorldLayerKind.distantCloud ||
        layer.kind == WorldLayerKind.midCloud ||
        layer.kind == WorldLayerKind.creature;
    final drift = reducedMotion
        ? 0.0
        : moving
        ? progress * layer.parallaxSpeed * 18
        : math.sin(progress * math.pi * 2 + layer.phase) * .012;
    final x = moving ? (layer.x + drift) % 1.35 - .16 : layer.x + drift;
    final bob = reducedMotion
        ? 0.0
        : math.sin(progress * math.pi * 2 + layer.phase) * 7;
    final baseWidth = switch (layer.kind) {
      WorldLayerKind.distantCloud ||
      WorldLayerKind.midCloud => canvasSize.width,
      WorldLayerKind.creature => canvasSize.width * .72,
      WorldLayerKind.farIsland => canvasSize.width * .82,
      WorldLayerKind.nearIsland => canvasSize.width,
      WorldLayerKind.foreground => canvasSize.width * 1.08,
    };
    return Positioned(
      left: x * canvasSize.width,
      top: layer.y * canvasSize.height + bob,
      width: baseWidth * layer.scale,
      child: IgnorePointer(
        child: Opacity(
          opacity: layer.opacity,
          child: Image.asset(
            layer.assetPath,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
            gaplessPlayback: true,
          ),
        ),
      ),
    );
  }
}

class _AtmosphericHaze extends StatelessWidget {
  const _AtmosphericHaze({required this.color, required this.seed});

  final Color color;
  final int seed;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: RadialGradient(
        center: Alignment(seed.isEven ? .72 : -.68, -.62),
        radius: .7,
        colors: [color.withValues(alpha: .28), color.withValues(alpha: 0)],
      ),
    ),
  );
}

class _SunLighting extends StatelessWidget {
  const _SunLighting({required this.color, required this.seed});

  final Color color;
  final int seed;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment(seed.isEven ? .78 : -.74, -.78),
    child: FractionallySizedBox(
      widthFactor: .46,
      child: AspectRatio(
        aspectRatio: 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [color.withValues(alpha: .3), color.withValues(alpha: 0)],
            ),
          ),
        ),
      ),
    ),
  );
}

class _WorldParticlePainter extends CustomPainter {
  const _WorldParticlePainter({
    required this.particles,
    required this.progress,
    required this.accent,
    required this.particleSet,
    required this.reducedMotion,
  });

  final List<Offset> particles;
  final double progress;
  final Color accent;
  final String particleSet;
  final bool reducedMotion;

  @override
  void paint(Canvas canvas, Size size) {
    for (var index = 0; index < particles.length; index++) {
      final particle = particles[index];
      final drift = reducedMotion
          ? 0.0
          : math.sin(progress * math.pi * 2 + index) * .025;
      final fall = reducedMotion ? 0.0 : progress * (.05 + index % 5 * .012);
      final position = Offset(
        ((particle.dx + drift) % 1) * size.width,
        ((particle.dy + fall) % 1) * size.height,
      );
      final paint = Paint()
        ..color =
            (particleSet == 'fireflies' && index.isEven
                    ? const Color(0xFFFFF18A)
                    : accent)
                .withValues(alpha: .32 + index % 4 * .09);
      if (particleSet == 'petals' && index % 3 == 0) {
        canvas.drawOval(
          Rect.fromCenter(center: position, width: 5, height: 2.8),
          paint,
        );
      } else {
        canvas.drawCircle(position, 1.2 + index % 3 * .65, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_WorldParticlePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.particles != particles ||
      oldDelegate.accent != accent;
}
