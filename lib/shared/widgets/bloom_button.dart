import 'package:flutter/material.dart';

import '../../app/theme/bloom_theme.dart';

class BloomButton extends StatefulWidget {
  const BloomButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.icon,
    this.color = BloomColors.coral,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color color;
  final bool compact;

  @override
  State<BloomButton> createState() => _BloomButtonState();
}

class _BloomButtonState extends State<BloomButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: widget.label,
    excludeSemantics: true,
    child: GestureDetector(
      onTapDown: widget.onPressed == null
          ? null
          : (_) => setState(() => _pressed = true),
      onTapCancel: widget.onPressed == null
          ? null
          : () => setState(() => _pressed = false),
      onTapUp: widget.onPressed == null
          ? null
          : (_) {
              setState(() => _pressed = false);
              widget.onPressed!();
            },
      child: AnimatedScale(
        scale: _pressed ? .94 : 1,
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          constraints: BoxConstraints(
            minWidth: widget.compact ? 92 : 160,
            maxWidth: widget.compact ? 156 : 260,
            minHeight: widget.compact ? 48 : 62,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: widget.compact ? 18 : 34,
            vertical: widget.compact ? 12 : 17,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.lerp(widget.color, Colors.white, .18)!,
                widget.color,
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withValues(alpha: .75),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: .32),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: Color.lerp(widget.color, Colors.black, .22)!,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                Icon(
                  widget.icon,
                  color: Colors.white,
                  size: widget.compact ? 20 : 26,
                ),
                const SizedBox(width: 9),
              ],
              Expanded(
                child: Text(
                  widget.label,
                  maxLines: 2,
                  overflow: TextOverflow.fade,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class BloomIconButton extends StatelessWidget {
  const BloomIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    super.key,
    this.badge,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final String? badge;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: tooltip,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton.filledTonal(
          tooltip: tooltip,
          onPressed: onPressed,
          icon: Icon(icon, color: BloomColors.ink),
          style: IconButton.styleFrom(
            backgroundColor: Colors.white.withValues(alpha: .82),
            side: BorderSide(
              color: Colors.white.withValues(alpha: .9),
              width: 2,
            ),
            shadowColor: BloomColors.ink.withValues(alpha: .2),
            elevation: 5,
          ),
        ),
        if (badge != null)
          Positioned(
            right: -4,
            top: -5,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                color: BloomColors.coral,
                shape: BoxShape.circle,
              ),
              child: Padding(
                padding: const EdgeInsets.all(5),
                child: Text(
                  badge!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
