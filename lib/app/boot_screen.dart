import 'package:flutter/material.dart';

/// Shown while levels and shaders load, before translations are available.
class BootScreen extends StatelessWidget {
  const BootScreen({super.key});

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF070854), Color(0xFF1745CC), Color(0xFF280B80)],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/home/pip.webp',
              width: 190,
              height: 190,
              cacheWidth: 570,
            ),
            const SizedBox(height: 8),
            const Text(
              'Hexa Bloom',
              style: TextStyle(
                fontFamily: 'NotoSans',
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
