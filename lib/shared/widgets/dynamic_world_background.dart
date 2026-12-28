import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../features/worlds/domain/world_definition.dart';
import '../graphics/shader_library.dart';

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

/// Animated scenery behind every screen.
///
/// The sky is a fragment shader rendered at a fraction of the screen size and
/// scaled up, so the volumetric clouds stay cheap on older phones. Everything
/// is drawn by one painter and never rebuilds the interface on top of it.
class DynamicWorldBackground extends StatefulWidget {
  const DynamicWorldBackground({
    required this.world,
    required this.seed,
    super.key,
    this.reducedMotion = false,
    this.moonlit = false,
    this.moonlitImage = 'assets/images/home/night.webp',
    this.smallFireflies = true,
    this.quality = WorldVisualQuality.high,
    this.progressionStage = 0,
    this.gloom,
    this.child,
  });

  final WorldDefinition world;
  final int seed;
  final bool reducedMotion;
  final bool moonlit;
  final String moonlitImage;
  final bool smallFireflies;
  final WorldVisualQuality quality;
  final int progressionStage;

  /// How strongly the Gloom drains the sky, 0 to 1.
  final ValueListenable<double>? gloom;
  final Widget? child;

  @override
  State<DynamicWorldBackground> createState() => _DynamicWorldBackgroundState();
}

class _DynamicWorldBackgroundState extends State<DynamicWorldBackground>
    with SingleTickerProviderStateMixin {
  final _WorldScene _scene = _WorldScene();
  late final Ticker _ticker = createTicker(_tick);
  final Map<String, (ImageStream, ImageStreamListener)> _streams = {};

  @override
  void initState() {
    super.initState();
    _updateScene();
    if (!widget.moonlit) _loadSky();
    if (!widget.reducedMotion) _ticker.start();
  }

  void _loadSky() {
    ShaderLibrary.load().then((_) {
      if (!mounted) return;
      _scene
        ..shader ??= ShaderLibrary.sky()
        ..refresh();
    });
  }

  void _tick(Duration elapsed) {
    final seconds = elapsed.inMicroseconds / Duration.microsecondsPerSecond;
    // Half the display rate is plenty for slow scenery.
    if (seconds - _scene.time < 1 / 31) return;
    final target = widget.gloom?.value ?? 0;
    _scene
      ..gloom += (target - _scene.gloom) * .06
      ..time = seconds
      ..refresh();
  }

  void _updateScene() {
    _scene
      ..world = widget.world
      ..moonlit = widget.moonlit
      ..seed = widget.seed
      ..reducedMotion = widget.reducedMotion
      ..layout = DynamicWorldLayout.generate(
        world: widget.world,
        seed: widget.seed,
        quality: widget.quality,
        progressionStage: widget.progressionStage,
      );
  }

  void _loadImages() {
    if (widget.moonlit) return;
    final configuration = createLocalImageConfiguration(context);
    for (final layer in _scene.layout.layers) {
      final asset = layer.assetPath;
      if (_streams.containsKey(asset)) continue;
      final stream = AssetImage(asset).resolve(configuration);
      final listener = ImageStreamListener((info, _) {
        _scene.images.remove(asset)?.dispose();
        _scene.images[asset] = info;
        _scene.refresh();
      }, onError: (error, _) => debugPrint('Scenery $asset failed: $error'));
      _streams[asset] = (stream, listener);
      stream.addListener(listener);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadImages();
  }

  @override
  void didUpdateWidget(covariant DynamicWorldBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.moonlit && !widget.moonlit) _loadSky();
    if (oldWidget.world.id != widget.world.id ||
        oldWidget.moonlit != widget.moonlit ||
        oldWidget.seed != widget.seed ||
        oldWidget.quality != widget.quality ||
        oldWidget.reducedMotion != widget.reducedMotion ||
        oldWidget.progressionStage != widget.progressionStage) {
      _updateScene();
      _loadImages();
      _scene.refresh();
    }
    if (widget.reducedMotion && _ticker.isActive) _ticker.stop();
    if (!widget.reducedMotion && !_ticker.isActive) {
      _scene.time = 0;
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    for (final (stream, listener) in _streams.values) {
      stream.removeListener(listener);
    }
    _scene.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      if (widget.moonlit)
        DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFF152693),
            image: DecorationImage(
              image: AssetImage(widget.moonlitImage),
              fit: BoxFit.fill,
            ),
          ),
        ),
      RepaintBoundary(
        child: CustomPaint(
          painter: _WorldPainter(
            _scene,
            smallFireflies: widget.moonlit && widget.smallFireflies,
          ),
        ),
      ),
      ?widget.child,
    ],
  );
}

class _WorldScene extends ChangeNotifier {
  late WorldDefinition world;
  late DynamicWorldLayout layout;
  int seed = 0;
  bool reducedMotion = false;
  bool moonlit = false;
  double time = 0;
  double gloom = 0;
  ui.FragmentShader? shader;
  final Map<String, ImageInfo> images = {};
  ui.Image? _sky;

  void refresh() => notifyListeners();

  /// Keeps the previous frame alive until the next one replaces it.
  void retainSky(ui.Image image) {
    _sky?.dispose();
    _sky = image;
  }

  @override
  void dispose() {
    shader?.dispose();
    _sky?.dispose();
    for (final image in images.values) {
      image.dispose();
    }
    super.dispose();
  }
}

class _WorldPainter extends CustomPainter {
  _WorldPainter(this.scene, {required this.smallFireflies})
    : super(repaint: scene);

  final _WorldScene scene;
  final bool smallFireflies;

  /// One sky pixel covers this many logical pixels.
  static const _skyScale = 3.0;

  Offset get _sun => Offset(scene.seed.isEven ? .82 : .16, .1);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    if (scene.moonlit) {
      if (scene.gloom > 0) {
        canvas.drawRect(
          Offset.zero & size,
          Paint()
            ..color = const Color(
              0xFF2A0F48,
            ).withValues(alpha: scene.gloom * .62),
        );
      }
      _paintParticles(canvas, size);
      return;
    }
    _paintSky(canvas, size);
    _paintLayers(canvas, size, const {
      WorldLayerKind.distantCloud,
      WorldLayerKind.farIsland,
    });
    _paintLayers(canvas, size, const {
      WorldLayerKind.midCloud,
      WorldLayerKind.creature,
      WorldLayerKind.nearIsland,
    });
    _paintParticles(canvas, size);
    _paintLayers(canvas, size, const {WorldLayerKind.foreground});
  }

  void _paintSky(Canvas canvas, Size size) {
    final light = scene.world.lighting;
    final shader = scene.shader;
    if (shader == null) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [light.skyTop, light.skyMiddle, light.skyBottom],
            stops: const [0, .56, 1],
          ).createShader(Offset.zero & size),
      );
      return;
    }
    final width = (size.width / _skyScale).ceil();
    final height = (size.height / _skyScale).ceil();
    var index = 0;
    void value(double number) => shader.setFloat(index++, number);
    void color(Color color) {
      value(color.r);
      value(color.g);
      value(color.b);
    }

    value(width.toDouble());
    value(height.toDouble());
    value(scene.time + scene.seed % 97);
    color(light.skyTop);
    color(light.skyMiddle);
    color(light.skyBottom);
    color(light.haze);
    value(_sun.dx);
    value(_sun.dy);
    value(scene.gloom);

    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawRect(
      Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
      Paint()..shader = shader,
    );
    final picture = recorder.endRecording();
    final image = picture.toImageSync(width, height);
    picture.dispose();
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.medium,
    );
    scene.retainSky(image);
  }

  void _paintLayers(Canvas canvas, Size size, Set<WorldLayerKind> kinds) {
    final time = scene.reducedMotion ? 0.0 : scene.time;
    for (final layer in scene.layout.layers) {
      if (!kinds.contains(layer.kind)) continue;
      final image = scene.images[layer.assetPath]?.image;
      if (image == null) continue;
      final moving =
          layer.kind == WorldLayerKind.distantCloud ||
          layer.kind == WorldLayerKind.midCloud ||
          layer.kind == WorldLayerKind.creature;
      final sway = math.sin(time * .5 + layer.phase);
      final width =
          layer.scale *
          size.width *
          switch (layer.kind) {
            WorldLayerKind.distantCloud || WorldLayerKind.midCloud => 1.0,
            WorldLayerKind.creature => .72,
            WorldLayerKind.farIsland => .82,
            WorldLayerKind.nearIsland => 1.0,
            WorldLayerKind.foreground => 1.08,
          };
      final height = width * image.height / image.width;
      // Drifting layers leave the screen completely before they wrap.
      final span = size.width + width;
      final left = moving
          ? (layer.x * span + time * layer.parallaxSpeed * size.width * .55) %
                    span -
                width
          : layer.x * size.width + sway * size.width * .012;
      canvas.drawImageRect(
        image,
        Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
        Rect.fromLTWH(left, layer.y * size.height + sway * 7, width, height),
        Paint()
          ..filterQuality = FilterQuality.medium
          ..color = Color.fromRGBO(255, 255, 255, layer.opacity)
          ..colorFilter = scene.gloom < .02
              ? null
              : ColorFilter.mode(
                  Color.fromRGBO(58, 40, 98, scene.gloom * .55),
                  BlendMode.srcATop,
                ),
      );
    }
  }

  void _paintParticles(Canvas canvas, Size size) {
    final time = scene.reducedMotion ? 0.0 : scene.time;
    final set = scene.moonlit ? 'fireflies' : scene.world.particleSet;
    final accent = scene.world.lighting.accent;
    final glowing = set == 'fireflies' || set == 'crystalDust';
    for (var index = 0; index < scene.layout.particles.length; index++) {
      final seed = scene.layout.particles[index];
      final direction = glowing ? -1 : 1;
      final x = (seed.dx + math.sin(time * .32 + index) * .035) % 1;
      final y = (seed.dy + direction * time * (.006 + index % 5 * .002)) % 1;
      final center = Offset(x * size.width, y * size.height);
      final twinkle = .55 + .45 * math.sin(time * 1.8 + index * 2.1);
      final radius = smallFireflies
          ? .9 + index % 3 * .57
          : 1.6 + index % 3 * .9;
      if (glowing) {
        final color = set == 'fireflies' ? const Color(0xFFFFF18A) : accent;
        canvas.drawCircle(
          center,
          radius * 4.5,
          Paint()
            ..blendMode = BlendMode.plus
            ..shader = ui.Gradient.radial(center, radius * 4.5, [
              color.withValues(alpha: .55 * twinkle),
              color.withValues(alpha: 0),
            ]),
        );
        canvas.drawCircle(
          center,
          radius * .7,
          Paint()..color = Colors.white.withValues(alpha: twinkle),
        );
      } else if (set == 'petals' && index.isEven) {
        canvas
          ..save()
          ..translate(center.dx, center.dy)
          ..rotate(time * .5 + index)
          ..drawOval(
            Rect.fromCenter(
              center: Offset.zero,
              width: radius * 4.4,
              height: radius * 2.4 * (.4 + twinkle * .6),
            ),
            Paint()..color = const Color(0xC9FFB7C8),
          )
          ..restore();
      } else {
        canvas.drawCircle(
          center,
          radius,
          Paint()
            ..color = Color.lerp(
              Colors.white,
              scene.world.lighting.haze,
              .5,
            )!.withValues(alpha: .3 + .5 * twinkle),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_WorldPainter oldDelegate) =>
      oldDelegate.scene != scene ||
      oldDelegate.smallFireflies != smallFireflies;
}
