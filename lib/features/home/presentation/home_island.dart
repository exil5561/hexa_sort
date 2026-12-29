import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/bloom_ui.dart';
import '../../garden/garden_decor.dart';

/// A single animation clock keeps the jump, island drift and path in sync.
class HomeIsland extends StatefulWidget {
  const HomeIsland({
    required this.farIsland,
    required this.decor,
    required this.reducedMotion,
    required this.onMap,
    super.key,
  });

  final String farIsland;
  final Map<GardenDecor, GardenSpot> decor;
  final bool reducedMotion;
  final VoidCallback onMap;

  @override
  State<HomeIsland> createState() => _HomeIslandState();
}

class _HomeIslandState extends State<HomeIsland>
    with SingleTickerProviderStateMixin {
  late final AnimationController clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  );

  @override
  void initState() {
    super.initState();
    if (!widget.reducedMotion) clock.repeat();
  }

  @override
  void didUpdateWidget(covariant HomeIsland oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reducedMotion == oldWidget.reducedMotion) return;
    if (widget.reducedMotion) {
      clock.reset();
    } else {
      clock.repeat();
    }
  }

  @override
  void dispose() {
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = math.min(box.maxWidth, box.maxHeight * 1.02);
      final h = math.min(box.maxHeight, w * 1.07);
      if (h < 100) {
        return Center(
          child: TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            onPressed: widget.onMap,
            icon: const Icon(Icons.map_rounded),
            label: BloomTitle(context.l10n.map, size: 16),
          ),
        );
      }
      final decorations = widget.decor.entries.toList()
        ..sort((a, b) => a.value.y.compareTo(b.value.y));
      final mapLabel = context.l10n.map;
      return Center(
        child: SizedBox(
          width: w,
          height: h,
          child: Stack(
            children: [
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(painter: _PathLights(clock)),
                ),
              ),
              Positioned(
                left: 0,
                top: 0,
                width: w,
                height: h * .36,
                child: Semantics(
                  button: true,
                  label: mapLabel,
                  excludeSemantics: true,
                  onTap: widget.onMap,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: widget.onMap,
                    child: Stack(
                      children: [
                        for (final right in [false, true]) ...[
                          Positioned(
                            left: w * (right ? .62 : .12),
                            top: h * (right ? .094 : .008),
                            width: w * (right ? .28 : .23),
                            height: h * (right ? .25 : .20),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Positioned.fill(
                                  child: Image.asset(
                                    widget.farIsland,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                                Align(
                                  alignment: const Alignment(0, -.48),
                                  child: Icon(
                                    right
                                        ? Icons.map_rounded
                                        : Icons.lock_rounded,
                                    color: const Color(0xFFFFECC4),
                                    size: w * (right ? .079 : .058),
                                    shadows: const [
                                      Shadow(
                                        color: Color(0xFF25084B),
                                        blurRadius: 5,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Positioned(
                            left: w * (right ? .56 : .035),
                            top: h * (right ? .222 : .112),
                            width: w * .40,
                            height: h * .115,
                            child: BloomTitle(
                              right ? mapLabel : context.l10n.locked,
                              size: (w * .067).clamp(14.0, 21.0),
                              outline: const Color(0xFF490985),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: w * .08,
                bottom: h * .002,
                width: w * .84,
                height: w * .56,
                child: AnimatedBuilder(
                  animation: clock,
                  builder: (_, child) => Transform.translate(
                    offset: Offset(
                      0,
                      h * .012 * math.sin(clock.value * 4 * math.pi),
                    ),
                    child: child,
                  ),
                  child: RepaintBoundary(
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: Image.asset(
                            'assets/images/home/island.webp',
                            excludeFromSemantics: true,
                          ),
                        ),
                        for (final entry in decorations)
                          Positioned(
                            left: w * (.17 + .5 * entry.value.x),
                            top: entry.key.flies
                                ? h * (-.37 + .32 * entry.value.y)
                                : w * (.11 + .095 * entry.value.y),
                            child: FractionalTranslation(
                              translation: Offset(
                                -.5,
                                entry.key.flies ? -.5 : -1,
                              ),
                              child: Transform.flip(
                                flipX: entry.value.flipped,
                                child: Image.asset(
                                  entry.key.asset,
                                  height: w * entry.key.size * .67,
                                  excludeFromSemantics: true,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: w * .23,
                bottom: w * .41,
                width: w * .39,
                height: w * .39,
                child: AnimatedBuilder(
                  animation: clock,
                  builder: (_, child) {
                    final t = clock.value * math.pi * 2;
                    final lift = math.sin(t * 3);
                    return Transform.translate(
                      offset: Offset(
                        w * .016 * math.sin(t * 2),
                        h * (.012 * math.sin(t * 2) - .039 * lift),
                      ),
                      child: Transform.rotate(
                        angle: .053 * math.cos(3 * t),
                        child: child,
                      ),
                    );
                  },
                  child: Image.asset(
                    'assets/images/home/pip.webp',
                    excludeFromSemantics: true,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _PathLights extends CustomPainter {
  _PathLights(this.clock) : super(repaint: clock);
  final Animation<double> clock;
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final path = Path()
      ..moveTo(.61 * w, .59 * h)
      ..cubicTo(.89 * w, .44 * h, .96 * w, .12 * h, .28 * w, .088 * h);
    final line = path.computeMetrics().first;
    final paint = Paint();
    final halo = Paint()
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * .011);
    for (var i = 0; i < 24; i++) {
      final p = line.getTangentForOffset(line.length * i / 24)!.position;
      final pulse =
          .5 + .5 * math.cos((i / 24 - clock.value * 3) * 2 * math.pi);
      final radius = w * (.005 + .003 * pulse);
      paint.color = Color.lerp(const Color(0xFFFFBA61), Colors.white, pulse)!;
      halo.color = const Color(0xFFFF8B19).withValues(alpha: .5 + pulse * .5);
      canvas.drawCircle(p, radius * 2, halo);
      canvas.drawCircle(p, radius, paint);
    }
  }

  @override
  bool shouldRepaint(_PathLights oldDelegate) => clock != oldDelegate.clock;
}
