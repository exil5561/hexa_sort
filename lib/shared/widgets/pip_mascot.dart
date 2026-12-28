import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../graphics3d/material_atlas.dart';
import '../graphics3d/math3.dart';
import '../graphics3d/pip_model.dart';
import '../graphics3d/renderer3.dart';

/// Pip in 3D. A picture stands in until the 3D materials are ready.
class PipMascot extends StatefulWidget {
  const PipMascot({
    super.key,
    this.size = 220,
    this.mood = PipMood.happy,
    this.reducedMotion = false,
    this.interactive = false,
  });

  final double size;
  final PipMood mood;
  final bool reducedMotion;

  /// Lets Pip jump and spin when tapped.
  final bool interactive;

  @override
  State<PipMascot> createState() => _PipMascotState();
}

enum PipMood { happy, worried, pointing, sleeping }

class _PipMascotState extends State<PipMascot> with TickerProviderStateMixin {
  late final AnimationController _time = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );
  late final AnimationController _hop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
  );

  @override
  void initState() {
    super.initState();
    if (!widget.reducedMotion) {
      _time.repeat(min: 0, max: 1200, period: const Duration(minutes: 20));
    }
    if (MaterialAtlas.ready == null) {
      unawaited(
        MaterialAtlas.shared().then((_) {
          if (mounted) setState(() {});
        }),
      );
    }
  }

  @override
  void dispose() {
    _time.dispose();
    _hop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final atlas = MaterialAtlas.ready;
    final size = Size.square(widget.size);
    final Widget pip = atlas == null
        ? Image.asset(
            'assets/images/home/pip.webp',
            width: widget.size,
            height: widget.size,
            cacheWidth: (widget.size * MediaQuery.devicePixelRatioOf(context))
                .round(),
            excludeFromSemantics: true,
          )
        : RepaintBoundary(
            child: CustomPaint(
              size: size,
              painter: _PipPainter(atlas, _time, _hop, widget.mood),
            ),
          );
    return Semantics(
      image: true,
      label: context.l10n.pipSemanticLabel,
      child: widget.interactive
          ? GestureDetector(
              onTap: () {
                if (!_hop.isAnimating) _hop.forward(from: 0);
              },
              child: pip,
            )
          : pip,
    );
  }
}

class _PipPainter extends CustomPainter {
  _PipPainter(this.atlas, this.time, this.hop, this.mood)
    : super(repaint: Listenable.merge([time, hop]));

  final MaterialAtlas atlas;
  final Animation<double> time;
  final Animation<double> hop;
  final PipMood mood;

  /// Painting is synchronous, so every Pip can use the same buffers.
  static Renderer3? _renderer;

  @override
  void paint(Canvas canvas, Size size) {
    final renderer = _renderer?.atlas == atlas
        ? _renderer!
        : _renderer = Renderer3(atlas);
    final t = time.value;
    final jump = math.sin(hop.value * math.pi);
    final turn = Curves.easeInOut.transform(hop.value) * math.pi * 2;
    final worried = mood == PipMood.worried;
    renderer.begin(
      Camera3(
        eye: const V3(0, 1.3, 11),
        target: const V3(0, .28, 0),
        focal: size.width / 4.3 * 11,
        center: size.center(Offset.zero),
      ),
    );
    PipModel.add(
      renderer,
      V3(0, math.sin(t * 1.9) * .1 + jump * .8, 0),
      size: 1,
      pose: PipPose(
        time: t,
        sitting: true,
        yaw: math.sin(t * .8) * .38 + turn,
        roll: worried ? math.sin(t * 7) * .03 - .08 : math.sin(t * 1.1) * .07,
        stretch: 1 + math.sin(t * 3.8) * .015 + jump * .08,
        face: switch (mood) {
          PipMood.worried => PipFace.worried,
          PipMood.sleeping => PipFace.sleeping,
          _ => PipFace.happy,
        },
        // Pip waves now and then, and all the time while pointing.
        wave: mood == PipMood.pointing || t % 9 > 6.8
            ? .75 + math.sin(t * 9) * .25
            : 0,
        armLift: worried ? -.3 : .25 + jump * .8,
        earLift: worried ? -.7 : math.sin(t * 1.4) * .12 + jump * .5,
      ),
    );
    renderer.render(canvas);
  }

  @override
  bool shouldRepaint(_PipPainter oldDelegate) =>
      oldDelegate.mood != mood || oldDelegate.atlas != atlas;
}
