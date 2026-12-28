import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../shared/graphics/gloom_painter.dart';
import '../../shared/widgets/pip_mascot.dart';
import '../progression/application/progress_controller.dart';
import '../worlds/domain/world_definition.dart';
import 'garden_decor.dart';

/// Pip's island with everything the player has put on it. It starts drained
/// of colour and recovers with the chapter.
class GardenView extends StatefulWidget {
  const GardenView({
    required this.world,
    required this.level,
    required this.storyFinished,
    required this.reducedMotion,
    required this.decor,
    this.onChanged,
    super.key,
  });

  final WorldDefinition world;
  final int level;
  final bool storyFinished;
  final bool reducedMotion;
  final Map<GardenDecor, GardenSpot> decor;

  /// Makes decorations movable: dragging moves one and tapping turns it.
  final void Function(GardenDecor decor, GardenSpot spot)? onChanged;

  @override
  State<GardenView> createState() => _GardenViewState();
}

class _GardenViewState extends State<GardenView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _time = AnimationController.unbounded(
    vsync: this,
  );

  /// The decoration under the finger. The place may lie outside the garden, so
  /// that it follows the finger again as soon as that comes back.
  GardenDecor? _held;
  Offset _heldAt = Offset.zero;

  @override
  void initState() {
    super.initState();
    if (!widget.reducedMotion) {
      _time.repeat(min: 0, max: 1200, period: const Duration(minutes: 20));
    }
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  static List<double> _saturation(double s) {
    const r = .2126, g = .7152, b = .0722;
    return [
      r + (1 - r) * s, g - g * s, b - b * s, 0, 0, //
      r - r * s, g + (1 - g) * s, b - b * s, 0, 0, //
      r - r * s, g - g * s, b + (1 - b) * s, 0, 0, //
      0, 0, 0, 1, 0,
    ];
  }

  GardenSpot _spotOf(GardenDecor decor) {
    final spot = widget.decor[decor]!;
    return decor == _held
        ? GardenSpot(
            _heldAt.dx.clamp(0.0, 1.0),
            _heldAt.dy.clamp(0.0, 1.0),
            flipped: spot.flipped,
          )
        : spot;
  }

  Widget _decoration(GardenDecor decor, _Ground ground, double t) {
    final spot = _spotOf(decor);
    final at = decor.flies ? ground.sky(spot) : ground.point(spot);
    final phase = decor.index * 1.7;
    // Things at the back are a little smaller.
    final near = decor.flies ? 1.0 : .86 + .14 * spot.y;
    Widget child = Image.asset(
      decor.asset,
      height: ground.size.height * decor.size * near,
      excludeFromSemantics: true,
    );
    if (decor.flaps) {
      child = _Flutter(phase: math.sin(t * 8.5 + phase), child: child);
    }
    child = Transform.flip(flipX: spot.flipped, child: child);
    final onChanged = widget.onChanged;
    if (onChanged != null) {
      final reach = decor.flies ? ground.skySize : ground.area(spot.y).size;
      child = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(decor, spot.turned),
        onPanStart: (_) => setState(() {
          _held = decor;
          _heldAt = Offset(spot.x, spot.y);
        }),
        onPanUpdate: (details) => setState(
          () => _heldAt += Offset(
            details.delta.dx / reach.width,
            details.delta.dy / reach.height,
          ),
        ),
        onPanEnd: (_) => _drop(),
        onPanCancel: _drop,
        child: AnimatedScale(
          scale: decor == _held ? 1.12 : 1,
          duration: const Duration(milliseconds: 120),
          alignment: Alignment.bottomCenter,
          child: child,
        ),
      );
    }
    return Positioned(
      key: ValueKey(decor),
      left: at.dx + (decor.flies ? math.sin(t * .6 + phase) * 8 : 0),
      top: at.dy + (decor.flies ? math.sin(t * 1.1 + phase) * 5 : 0),
      child: FractionalTranslation(
        translation: Offset(-.5, decor.flies ? -.5 : -1),
        child: child,
      ),
    );
  }

  void _drop() {
    final decor = _held;
    if (decor == null) return;
    final spot = _spotOf(decor);
    setState(() => _held = null);
    widget.onChanged?.call(decor, spot);
  }

  @override
  Widget build(BuildContext context) {
    final recovered = widget.storyFinished
        ? 1.0
        : ((widget.level - 1) % 25) / 24;
    final stage = widget.storyFinished ? 4 : chapterStage(widget.level);
    return LayoutBuilder(
      builder: (context, constraints) {
        // Small phones need the room for the games.
        if (constraints.maxHeight < 70) return const SizedBox.expand();
        final height = math.min(
          constraints.maxHeight,
          constraints.maxWidth * 1.12,
        );
        final ground = _Ground(
          widget.world.id,
          Size(constraints.maxWidth, height),
        );
        final pip = height * .44;
        Widget prop(String name, double size) =>
            Image.asset('assets/images/props/$name.webp', height: size);
        return Center(
          child: SizedBox.fromSize(
            size: ground.size,
            child: AnimatedBuilder(
              animation: _time,
              builder: (context, _) {
                final t = _time.value;
                double wave(double speed, [double phase = 0]) =>
                    math.sin(t * speed + phase);
                Widget place(double x, double y, Widget child) =>
                    Align(alignment: Alignment(x, y), child: child);
                final standing = [
                  for (final decor in widget.decor.keys)
                    if (!decor.flies) decor,
                ]..sort((a, b) => _spotOf(a).y.compareTo(_spotOf(b).y));
                return Transform.translate(
                  offset: Offset(0, wave(.9) * 6),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: _TintedPicture(
                          asset: widget.world.nearIslandSet.first,
                          height: ground.island.height,
                          filter: ColorFilter.matrix(
                            _saturation(.3 + .7 * recovered),
                          ),
                        ),
                      ),
                      if (!widget.storyFinished)
                        Positioned(
                          right: 6,
                          top: height * .06 + wave(1.3) * 7,
                          child: IgnorePointer(
                            child: Opacity(
                              opacity: .95 - .45 * recovered,
                              child: SizedBox.square(
                                dimension: height * (.3 - .12 * recovered),
                                child: CustomPaint(
                                  painter: GloomPainter(
                                    _time,
                                    health: 1 - recovered * .8,
                                    scale: .36,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      for (final decor in standing)
                        _decoration(decor, ground, t),
                      // Pip floats in front, so that nothing hides the face.
                      KeyedSubtree(
                        key: const ValueKey('pip'),
                        child: IgnorePointer(
                          ignoring: widget.onChanged != null,
                          child: place(
                            0,
                            -.02,
                            PipMascot(
                              size: pip,
                              interactive: true,
                              reducedMotion: widget.reducedMotion,
                            ),
                          ),
                        ),
                      ),
                      if (stage >= 1)
                        place(
                          -.7 + wave(.6) * .12,
                          -.62 + wave(1.1, 1) * .1,
                          _Flutter(
                            phase: wave(9),
                            child: prop('butterfly_coral', height * .12),
                          ),
                        ),
                      if (stage >= 3)
                        place(
                          .52 + wave(.5, 2) * .14,
                          -.38 + wave(.9, 3) * .1,
                          _Flutter(
                            phase: wave(8, 1),
                            child: prop('butterfly_violet', height * .1),
                          ),
                        ),
                      if (stage >= 4)
                        place(
                          -.2 + wave(.35, 4) * .35,
                          -.94 + wave(.8, 2) * .05,
                          prop('bird_teal', height * .13),
                        ),
                      for (final decor in widget.decor.keys)
                        if (decor.flies) _decoration(decor, ground, t),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

/// Where decorations can stand in a garden of a given size.
class _Ground {
  _Ground(this.worldId, this.size);

  final String worldId;
  final Size size;

  /// The two painted islands differ in shape; the other worlds are graded
  /// copies of them.
  bool get _wide => worldId == 'butterfly_meadow' || worldId == 'bloom_forest';

  Rect get island {
    final height = size.height * .86;
    final width = height * (_wide ? 556 / 590 : 500 / 589);
    return Rect.fromLTWH(
      (size.width - width) / 2,
      size.height - height,
      width,
      height,
    );
  }

  /// The grass, as shares of the picture of the island.
  Rect get _grass => _wide
      ? const Rect.fromLTRB(.1, .47, .92, .64)
      : const Rect.fromLTRB(.1, .36, .9, .54);

  /// The strip of grass at depth [y]; it narrows to the back and the front.
  Rect area(double y) {
    final grass = _grass;
    final picture = island;
    final width =
        grass.width * picture.width * (.78 + .22 * math.sin(math.pi * y));
    return Rect.fromCenter(
      center: Offset(
        picture.left + grass.center.dx * picture.width,
        picture.top + grass.center.dy * picture.height,
      ),
      width: width,
      height: grass.height * picture.height,
    );
  }

  Offset point(GardenSpot spot) {
    final strip = area(spot.y);
    return Offset(
      strip.left + spot.x * strip.width,
      strip.top + spot.y * strip.height,
    );
  }

  Size get skySize =>
      Size(math.min(size.width, size.height * 1.1) * .86, size.height * .48);

  Offset sky(GardenSpot spot) => Offset(
    size.width / 2 + (spot.x - .5) * skySize.width,
    size.height * .06 + spot.y * skySize.height,
  );
}

class _Flutter extends StatelessWidget {
  const _Flutter({required this.phase, required this.child});
  final double phase;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Transform.scale(scaleX: .78 + .22 * phase, child: child);
}

/// Draws an image through a colour filter without an extra layer.
class _TintedPicture extends StatefulWidget {
  const _TintedPicture({
    required this.asset,
    required this.height,
    required this.filter,
  });

  final String asset;
  final double height;
  final ColorFilter filter;

  @override
  State<_TintedPicture> createState() => _TintedPictureState();
}

class _TintedPictureState extends State<_TintedPicture> {
  ImageStream? _stream;
  ImageInfo? _info;
  late final _listener = ImageStreamListener((info, _) {
    setState(() {
      _info?.dispose();
      _info = info;
    });
  });

  void _load() {
    final stream = AssetImage(
      widget.asset,
    ).resolve(createLocalImageConfiguration(context));
    if (stream.key == _stream?.key) return;
    _stream?.removeListener(_listener);
    _stream = stream..addListener(_listener);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load();
  }

  @override
  void didUpdateWidget(_TintedPicture oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.asset != widget.asset) _load();
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    _info?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final image = _info?.image;
    return SizedBox(
      height: widget.height,
      width: image == null ? 0 : widget.height * image.width / image.height,
      child: image == null
          ? null
          : CustomPaint(painter: _TintedPainter(image, widget.filter)),
    );
  }
}

class _TintedPainter extends CustomPainter {
  const _TintedPainter(this.image, this.filter);

  final ui.Image image;
  final ColorFilter filter;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawImageRect(
    image,
    Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
    Offset.zero & size,
    Paint()
      ..colorFilter = filter
      ..filterQuality = FilterQuality.medium,
  );

  @override
  bool shouldRepaint(_TintedPainter oldDelegate) =>
      oldDelegate.image != image || oldDelegate.filter != filter;
}
