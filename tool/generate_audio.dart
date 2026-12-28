import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

void main() {
  final clips = <String, ({double frequency, double seconds, String wave})>{
    'assets/audio/sfx/tap.wav': (frequency: 620, seconds: .08, wave: 'sine'),
    'assets/audio/sfx/pickup.wav': (frequency: 420, seconds: .12, wave: 'sine'),
    'assets/audio/sfx/hover.wav': (frequency: 760, seconds: .05, wave: 'sine'),
    'assets/audio/sfx/place.wav': (frequency: 300, seconds: .16, wave: 'soft'),
    'assets/audio/sfx/merge.wav': (frequency: 520, seconds: .22, wave: 'chime'),
    'assets/audio/sfx/clear.wav': (frequency: 880, seconds: .38, wave: 'chime'),
    'assets/audio/sfx/invalid.wav': (
      frequency: 180,
      seconds: .16,
      wave: 'soft',
    ),
    'assets/audio/sfx/win.wav': (frequency: 660, seconds: .8, wave: 'chime'),
    'assets/audio/sfx/fail.wav': (frequency: 240, seconds: .55, wave: 'soft'),
    'assets/audio/sfx/reward.wav': (
      frequency: 940,
      seconds: .35,
      wave: 'chime',
    ),
    'assets/audio/music/home.wav': (
      frequency: 220,
      seconds: 5.0,
      wave: 'ambient',
    ),
    'assets/audio/music/gameplay.wav': (
      frequency: 196,
      seconds: 5.0,
      wave: 'ambient',
    ),
    'assets/audio/ambient/wind.wav': (
      frequency: 90,
      seconds: 4.0,
      wave: 'ambient',
    ),
  };
  for (final entry in clips.entries) {
    final file = File(
      entry.key.replaceFirst('assets/audio/', 'build/placeholder_audio/'),
    )..parent.createSync(recursive: true);
    file.writeAsBytesSync(
      _wav(entry.value.frequency, entry.value.seconds, entry.value.wave),
    );
  }
}

Uint8List _wav(double frequency, double seconds, String wave) {
  const sampleRate = 22050;
  final count = (sampleRate * seconds).round();
  final pcm = Int16List(count);
  final random = Random(7);
  for (var i = 0; i < count; i++) {
    final t = i / sampleRate;
    final fadeIn = min(1.0, t * 25);
    final fadeOut = min(1.0, (seconds - t) * (wave == 'ambient' ? 4 : 12));
    final envelope = fadeIn * fadeOut;
    final sample = switch (wave) {
      'chime' =>
        sin(2 * pi * frequency * t) * .55 +
            sin(2 * pi * frequency * 1.5 * t) * .25,
      'soft' => sin(2 * pi * (frequency - 80 * t) * t) * .65,
      'ambient' =>
        sin(2 * pi * frequency * t) * .16 +
            sin(2 * pi * frequency * 1.25 * t) * .1 +
            (random.nextDouble() - .5) * .018,
      _ => sin(2 * pi * frequency * t) * .7,
    };
    pcm[i] = (sample * envelope * 32767).clamp(-32767, 32767).round();
  }
  final bytes = ByteData(44 + pcm.lengthInBytes);
  void ascii(int offset, String text) {
    for (var i = 0; i < text.length; i++) {
      bytes.setUint8(offset + i, text.codeUnitAt(i));
    }
  }

  ascii(0, 'RIFF');
  bytes.setUint32(4, 36 + pcm.lengthInBytes, Endian.little);
  ascii(8, 'WAVEfmt ');
  bytes.setUint32(16, 16, Endian.little);
  bytes.setUint16(20, 1, Endian.little);
  bytes.setUint16(22, 1, Endian.little);
  bytes.setUint32(24, sampleRate, Endian.little);
  bytes.setUint32(28, sampleRate * 2, Endian.little);
  bytes.setUint16(32, 2, Endian.little);
  bytes.setUint16(34, 16, Endian.little);
  ascii(36, 'data');
  bytes.setUint32(40, pcm.lengthInBytes, Endian.little);
  bytes.buffer.asInt16List(44).setAll(0, pcm);
  return bytes.buffer.asUint8List();
}
