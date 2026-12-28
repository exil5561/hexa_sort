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
    this.trailing,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color color;
  final bool compact;

  /// Shown after the label, for example a price.
  final Widget? trailing;

  @override
  State<BloomButton> createState() => _BloomButtonState();
}

class _BloomButtonState extends State<BloomButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final color = enabled ? widget.color : const Color(0xFFA9B0C6);
    final height = widget.compact ? 50.0 : 64.0;
    final depth = widget.compact ? 5.0 : 6.0;
    final radius = BorderRadius.circular(height * .42);
    final edge = Color.lerp(color, const Color(0xFF3A236E), .38)!;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      excludeSemantics: true,
      onTap: widget.onPressed,
      child: GestureDetector(
        onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
        onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
        onTapUp: enabled
            ? (_) {
                setState(() => _pressed = false);
                widget.onPressed!();
              }
            : null,
        child: Container(
          constraints: BoxConstraints(
            minWidth: widget.compact ? 96 : 180,
            minHeight: height + depth,
          ),
          decoration: BoxDecoration(
            color: edge,
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: edge.withValues(alpha: .38),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: AnimatedPadding(
            duration: const Duration(milliseconds: 80),
            padding: EdgeInsets.only(
              top: _pressed ? depth * .8 : 0,
              bottom: _pressed ? depth * .2 : depth,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(
                  color: Colors.white.withValues(alpha: .8),
                  width: 2,
                ),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  // The hard stop draws the glossy upper half.
                  stops: const [0, .48, .5, 1],
                  colors: [
                    Color.lerp(color, Colors.white, .42)!,
                    Color.lerp(color, Colors.white, .16)!,
                    color,
                    Color.lerp(color, edge, .16)!,
                  ],
                ),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: widget.compact ? 16 : 26,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.icon != null) ...[
                      Icon(
                        widget.icon,
                        color: Colors.white,
                        size: widget.compact ? 22 : 30,
                      ),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      // Long words shrink; they are never split.
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          widget.label,
                          maxLines: 1,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.labelLarge!
                              .copyWith(
                                fontSize: widget.compact ? 16 : 22,
                                height: 1.1,
                                shadows: [
                                  Shadow(
                                    color: edge.withValues(alpha: .7),
                                    offset: const Offset(0, 1.5),
                                    blurRadius: 2,
                                  ),
                                ],
                              ),
                        ),
                      ),
                    ),
                    if (widget.trailing != null) ...[
                      const SizedBox(width: 8),
                      widget.trailing!,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BloomIconButton extends StatelessWidget {
  const BloomIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    super.key,
    this.badge,
    this.moonlit = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final String? badge;
  final bool moonlit;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: tooltip,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        if (moonlit)
          Positioned.fill(
            child: Container(
              margin: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFA477FF),
                    Color(0xFF5226C1),
                    Color(0xFF825BFF),
                  ],
                ),
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: const Color(0xFFD6AFFE), width: 1.6),
                boxShadow: const [
                  BoxShadow(color: Color(0x77321394), offset: Offset(0, 3)),
                  BoxShadow(color: Color(0x775E59FF), blurRadius: 12),
                ],
              ),
            ),
          ),
        IconButton.filledTonal(
          tooltip: tooltip,
          onPressed: onPressed,
          icon: Icon(icon, color: moonlit ? Colors.white : BloomColors.ink),
          style: IconButton.styleFrom(
            backgroundColor: moonlit
                ? Colors.transparent
                : Colors.white.withValues(alpha: .82),
            side: moonlit
                ? BorderSide.none
                : BorderSide(
                    color: Colors.white.withValues(alpha: .9),
                    width: 2,
                  ),
            shadowColor: BloomColors.ink.withValues(alpha: .2),
            elevation: moonlit ? 0 : 5,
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
