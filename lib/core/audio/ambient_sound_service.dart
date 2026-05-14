import 'dart:math' as math;
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';

class AmbientSoundService {
  final AudioPlayer _player = AudioPlayer(playerId: 'momentum_ambient');
  String? _playingSound;

  Future<void> play(String sound) async {
    if (_playingSound == sound) return;

    _playingSound = sound;
    await _player.stop();
    await _player.setReleaseMode(ReleaseMode.loop);
    await _player.setVolume(0.52);
    await _player.play(
      BytesSource(_AmbientSoundFactory.build(sound), mimeType: 'audio/wav'),
    );
  }

  Future<void> stop() async {
    _playingSound = null;
    await _player.stop();
  }

  Future<void> dispose() async {
    await _player.dispose();
  }
}

class _AmbientSoundFactory {
  static Uint8List build(String sound) {
    return switch (sound) {
      'forest' => _wav(_forest),
      'coffee' => _wav(_coffee),
      _ => _wav(_rain),
    };
  }

  static const _sampleRate = 22050;
  static const _seconds = 5;

  static double _rain(double t, math.Random random) {
    final noise = random.nextDouble() * 2 - 1;
    final shimmer = math.sin(t * math.pi * 2 * 90) * 0.08;
    return (noise * 0.32 + shimmer) * 0.7;
  }

  static double _forest(double t, math.Random random) {
    final leaves = (random.nextDouble() * 2 - 1) * 0.08;
    final birds =
        math.sin(t * math.pi * 2 * 880) * _pulse(t, 0.8, 0.055) * 0.25 +
        math.sin(t * math.pi * 2 * 1320) * _pulse(t, 2.65, 0.045) * 0.18;
    final breeze = math.sin(t * math.pi * 2 * 0.35) * 0.12;
    return leaves + birds + breeze;
  }

  static double _coffee(double t, math.Random random) {
    final murmur =
        math.sin(t * math.pi * 2 * 95) * 0.12 +
        math.sin(t * math.pi * 2 * 132) * 0.08 +
        (random.nextDouble() * 2 - 1) * 0.05;
    final cup =
        math.sin(t * math.pi * 2 * 1800) * _pulse(t, 1.2, 0.03) * 0.24 +
        math.sin(t * math.pi * 2 * 2300) * _pulse(t, 3.4, 0.025) * 0.18;
    return murmur + cup;
  }

  static double _pulse(double t, double center, double width) {
    final distance = (t - center).abs();
    if (distance > width) return 0;
    return 1 - distance / width;
  }

  static Uint8List _wav(double Function(double t, math.Random random) signal) {
    final samples = _sampleRate * _seconds;
    final dataSize = samples * 2;
    final bytes = Uint8List(44 + dataSize);
    final data = ByteData.sublistView(bytes);
    final random = math.Random(42);

    _writeAscii(bytes, 0, 'RIFF');
    data.setUint32(4, 36 + dataSize, Endian.little);
    _writeAscii(bytes, 8, 'WAVE');
    _writeAscii(bytes, 12, 'fmt ');
    data.setUint32(16, 16, Endian.little);
    data.setUint16(20, 1, Endian.little);
    data.setUint16(22, 1, Endian.little);
    data.setUint32(24, _sampleRate, Endian.little);
    data.setUint32(28, _sampleRate * 2, Endian.little);
    data.setUint16(32, 2, Endian.little);
    data.setUint16(34, 16, Endian.little);
    _writeAscii(bytes, 36, 'data');
    data.setUint32(40, dataSize, Endian.little);

    var smooth = 0.0;
    for (var i = 0; i < samples; i++) {
      final t = i / _sampleRate;
      smooth = smooth * 0.86 + signal(t, random) * 0.14;
      final sample = (smooth.clamp(-1.0, 1.0) * 32767).round();
      data.setInt16(44 + i * 2, sample, Endian.little);
    }

    return bytes;
  }

  static void _writeAscii(Uint8List bytes, int offset, String value) {
    for (var i = 0; i < value.length; i++) {
      bytes[offset + i] = value.codeUnitAt(i);
    }
  }
}
