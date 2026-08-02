import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

class PipMascot extends StatefulWidget {
  const PipMascot({
    super.key,
    this.size = 220,
    this.mood = PipMood.happy,
    this.reducedMotion = false,
  });

  final double size;
  final PipMood mood;
  final bool reducedMotion;

  @override
  State<PipMascot> createState() => _PipMascotState();
}

enum PipMood { happy, worried, pointing, sleeping }

class _PipMascotState extends State<PipMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, child) {
      final t = widget.reducedMotion ? 0.0 : _controller.value * math.pi * 2;
      final worry = widget.mood == PipMood.worried
          ? math.sin(t * 4) * .025
          : 0.0;
      final bounce = widget.mood == PipMood.happy
          ? math.sin(t) * 7
          : math.sin(t) * 3;
      return Transform.translate(
        offset: Offset(worry * widget.size, bounce),
        child: Transform.rotate(angle: worry, child: child),
      );
    },
    child: Image.asset(
      'assets/images/characters/pip.png',
      width: widget.size,
      height: widget.size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      semanticLabel: context.l10n.pipSemanticLabel,
    ),
  );
}
