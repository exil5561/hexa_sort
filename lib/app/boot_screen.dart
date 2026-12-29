import 'package:flutter/material.dart';

/// Shown while levels and shaders load, before translations are available.
class BootScreen extends StatelessWidget {
  const BootScreen({super.key});

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: FilmFrame(
      child: Image.asset(
        'assets/images/home/opening.webp',
        fit: BoxFit.cover,
        excludeFromSemantics: true,
      ),
    ),
  );
}

/// Share the crop between the loading poster and the first video frame.
/// Leave room for the logo on tall phones and the portal on wide tablets.
class FilmFrame extends StatelessWidget {
  const FilmFrame({required this.child, this.maxRatio = .72, super.key});

  final Widget child;
  final double maxRatio;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xff0b1045),
    child: LayoutBuilder(
      builder: (context, box) => Center(
        child: AspectRatio(
          aspectRatio: (box.maxWidth / box.maxHeight).clamp(.48, maxRatio),
          child: child,
        ),
      ),
    ),
  );
}
