// Generates the old journey effects for comparison outside the asset bundle.
// Run from the repository root: dart run tool/generate_journey_audio.dart
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

const _rate = 44100;

void main() {
  // Rising pentatonic marimba notes: every merge in a chain climbs higher.
  const scale = [523.25, 587.33, 659.25, 783.99, 880.0, 1046.5];
  for (var i = 0; i < scale.length; i++) {
    _write('merge_${i + 1}', .32, (t) => _marimba(scale[i], t) * .6);
  }
  _write('clear', .9, (t) {
    var value = 0.0;
    for (final (index, note) in [523.25, 659.25, 783.99, 1046.5].indexed) {
      final local = t - index * .055;
      if (local > 0) value += _bell(note, local) * .34;
    }
    return value;
  });
  _write('chain', 1.1, (t) {
    var value = 0.0;
    for (final (index, note) in [
      659.25,
      783.99,
      1046.5,
      1318.5,
      1568.0,
    ].indexed) {
      final local = t - index * .05;
      if (local > 0) value += _bell(note, local) * .32;
    }
    return value;
  });
  final random = Random(5);
  var low = 0.0;
  _write('crack', .38, (t) {
    low += ((random.nextDouble() * 2 - 1) - low) * .32;
    final knock = sin(2 * pi * (190 - 170 * t) * t) * exp(-t * 26);
    final debris = low * exp(-t * 13) * (.6 + .4 * sin(t * 160));
    return knock * .7 + debris * .8;
  });
  _write('gloom', .85, (t) {
    final wobble = 1 + .02 * sin(2 * pi * 6 * t);
    final envelope = sin(pi * min(1, t / .85));
    return (sin(2 * pi * 110 * wobble * t) * .45 +
            sin(2 * pi * 116.5 * wobble * t) * .35 +
            sin(2 * pi * 233 * t) * .12) *
        envelope;
  });
  _write('win', 1.9, (t) {
    var value = 0.0;
    for (final (index, note) in [
      523.25,
      659.25,
      783.99,
      1046.5,
      783.99,
      1046.5,
      1318.5,
    ].indexed) {
      final local = t - index * .11;
      if (local > 0) value += _bell(note, local) * .3;
    }
    return value;
  });
}

double _marimba(double f, double t) =>
    sin(2 * pi * f * t) * exp(-t * 11) +
    sin(2 * pi * f * 3.93 * t) * exp(-t * 32) * .3 +
    sin(2 * pi * f * .5 * t) * exp(-t * 14) * .2;

double _bell(double f, double t) =>
    sin(2 * pi * f * t) * exp(-t * 4.2) +
    sin(2 * pi * f * 2.005 * t) * exp(-t * 7) * .32 +
    sin(2 * pi * f * 3.01 * t) * exp(-t * 11) * .14;

void _write(String name, double seconds, double Function(double t) sample) {
  final count = (_rate * seconds).round();
  final pcm = Int16List(count);
  for (var i = 0; i < count; i++) {
    final t = i / _rate;
    final edge = min(1.0, t * 400) * min(1.0, (seconds - t) * 40);
    // Soft clipping keeps stacked notes warm instead of harsh.
    final value = sample(t) * edge;
    pcm[i] = (value / (1 + value.abs() * .35) * 30000).round().clamp(
      -32767,
      32767,
    );
  }
  final header = ByteData(44);
  void ascii(int offset, String text) {
    for (var i = 0; i < text.length; i++) {
      header.setUint8(offset + i, text.codeUnitAt(i));
    }
  }

  ascii(0, 'RIFF');
  header.setUint32(4, 36 + pcm.lengthInBytes, Endian.little);
  ascii(8, 'WAVEfmt ');
  header
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little)
    ..setUint16(22, 1, Endian.little)
    ..setUint32(24, _rate, Endian.little)
    ..setUint32(28, _rate * 2, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little);
  ascii(36, 'data');
  header.setUint32(40, pcm.lengthInBytes, Endian.little);
  final file = File('build/placeholder_audio/sfx/$name.wav');
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync([
    ...header.buffer.asUint8List(),
    ...pcm.buffer.asUint8List(),
  ]);
}
