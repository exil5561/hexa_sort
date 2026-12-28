// flutter test tool/render_moon_test.dart --dart-define=MOVIE=true
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_bloom/app/theme/bloom_theme.dart';
import 'package:hexa_bloom/features/adventure/moon_screen.dart';
import 'package:hexa_bloom/l10n/app_localizations.dart';
import 'package:hexa_bloom/shared/graphics3d/material_atlas.dart';

void main() {
  testWidgets('Moonlit Lake preview', (tester) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(720, 1440);
    addTearDown(tester.view.reset);
    const out = 'artifacts/previews/moon_run';
    const movie = bool.fromEnvironment('MOVIE');
    const dir = 'build/moon_frames';
    final sounds = <String>[];
    late Process encoder;
    var frame = 0;
    final key = GlobalKey();
    await tester.runAsync(() async {
      Directory(dir).createSync(recursive: true);
      Directory(out).createSync(recursive: true);
      for (final (family, file) in const [
        ('NotoSans', 'assets/fonts/NotoSans-Bold.ttf'),
        ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
      ]) {
        await (FontLoader(family)..addFont(rootBundle.load(file))).load();
      }
      await MaterialAtlas.shared();
      if (movie) {
        encoder = await Process.start('ffmpeg', [
          '-loglevel',
          'error',
          '-y',
          '-f',
          'rawvideo',
          '-pix_fmt',
          'rgba',
          '-s',
          '720x1440',
          '-r',
          '25',
          '-i',
          'pipe:0',
          '-an',
          '-c:v',
          'libx264',
          '-pix_fmt',
          'yuv420p',
          '-preset',
          'veryfast',
          '-crf',
          '16',
          '$dir/silent.mp4',
        ]);
        encoder.stderr.listen(stderr.add);
      }
    });
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          theme: BloomTheme.theme,
          debugShowCheckedModeBanner: false,
          locale: const Locale('tr'),
          supportedLocales: BloomLocales.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: MoonScreen(
            onSound: (name) => sounds.add('${frame * 40} $name'),
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      await precacheImage(
        const AssetImage('assets/images/worlds/common/moon_run.png'),
        tester.element(find.byType(MoonScreen)),
      );
    });
    await tester.pump();
    const jumps = [
      0,
      2.36,
      4.96,
      5.4,
      7.84,
      10.04,
      11.76,
      12.2,
      15.56,
      19.76,
      20.2,
      21.44,
      24.52,
    ];
    const shots = {
      30: 'ready',
      90: 'light',
      115: 'crab',
      181: 'flight',
      418: 'owl',
      446: 'jump',
      482: 'duck',
      706: 'finish',
      744: 'win',
    };
    for (frame = 0; frame < 750; frame++) {
      if (jumps.any((at) => frame == 50 + (at * 25).round())) {
        await tester.tapAt(const Offset(80, 500));
      }
      await tester.pump(const Duration(milliseconds: 40));
      if (movie || shots.containsKey(frame)) {
        await tester.runAsync(() async {
          final image =
              await (key.currentContext!.findRenderObject()!
                      as RenderRepaintBoundary)
                  .toImage(pixelRatio: 2);
          if (movie) {
            encoder.stdin.add((await image.toByteData())!.buffer.asUint8List());
            await encoder.stdin.flush();
          }
          if (shots[frame] != null) {
            final bytes = (await image.toByteData(
              format: ui.ImageByteFormat.png,
            ))!.buffer.asUint8List();
            File('$out/${shots[frame]}.png').writeAsBytesSync(bytes);
          }
          image.dispose();
        });
      }
    }
    if (movie) {
      await tester.runAsync(() async {
        await encoder.stdin.close();
        expect(await encoder.exitCode, 0);
      });
    }
    File('$dir/sounds.txt').writeAsStringSync(sounds.join('\n'));
    expect(find.text('Göl aydınlandı!'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  }, timeout: const Timeout(Duration(minutes: 5)));
}
