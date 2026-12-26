import 'dart:math';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';

import '../models/game_models.dart';

enum _WaveType { sine, triangle, sawtooth }

class _ToneSpec {
  const _ToneSpec({
    required this.frequency,
    this.endFrequency,
    this.type = _WaveType.sine,
    required this.startSec,
    required this.durationSec,
    this.gain = 0.2,
  });

  final double frequency;
  final double? endFrequency;
  final _WaveType type;
  final double startSec;
  final double durationSec;
  final double gain;
}

/// Synthesizes OX Arena's exact Web Audio sound effects as in-memory PCM WAVs.
class SoundService {
  SoundService() {
    _cache['X'] = _renderWav([
      const _ToneSpec(
        frequency: 520,
        endFrequency: 740,
        type: _WaveType.triangle,
        startSec: 0,
        durationSec: 0.11,
        gain: 0.24,
      ),
      const _ToneSpec(
        frequency: 1040,
        type: _WaveType.sine,
        startSec: 0.015,
        durationSec: 0.08,
        gain: 0.08,
      ),
    ]);

    _cache['O'] = _renderWav([
      const _ToneSpec(
        frequency: 392,
        endFrequency: 310,
        type: _WaveType.sine,
        startSec: 0,
        durationSec: 0.13,
        gain: 0.26,
      ),
      const _ToneSpec(
        frequency: 588,
        type: _WaveType.triangle,
        startSec: 0.01,
        durationSec: 0.085,
        gain: 0.09,
      ),
    ]);

    _cache['win'] = _renderWav([
      const _ToneSpec(frequency: 523.25, startSec: 0.000, durationSec: 0.20, gain: 0.18),
      const _ToneSpec(frequency: 659.25, startSec: 0.075, durationSec: 0.20, gain: 0.18),
      const _ToneSpec(frequency: 783.99, startSec: 0.150, durationSec: 0.20, gain: 0.18),
      const _ToneSpec(
        frequency: 1046.50,
        type: _WaveType.triangle,
        startSec: 0.225,
        durationSec: 0.42,
        gain: 0.24,
      ),
    ]);

    _cache['lose'] = _renderWav([
      const _ToneSpec(
        frequency: 392.00,
        endFrequency: 392.00 * 0.94,
        type: _WaveType.sawtooth,
        startSec: 0.000,
        durationSec: 0.16,
        gain: 0.08,
      ),
      const _ToneSpec(
        frequency: 349.23,
        endFrequency: 349.23 * 0.94,
        type: _WaveType.sawtooth,
        startSec: 0.095,
        durationSec: 0.16,
        gain: 0.08,
      ),
      const _ToneSpec(
        frequency: 293.66,
        endFrequency: 293.66 * 0.94,
        type: _WaveType.sawtooth,
        startSec: 0.190,
        durationSec: 0.16,
        gain: 0.08,
      ),
      const _ToneSpec(
        frequency: 220.00,
        endFrequency: 220.00 * 0.94,
        type: _WaveType.sawtooth,
        startSec: 0.285,
        durationSec: 0.38,
        gain: 0.08,
      ),
    ]);

    _cache['draw'] = _renderWav([
      const _ToneSpec(
        frequency: 440.0,
        type: _WaveType.triangle,
        startSec: 0.00,
        durationSec: 0.16,
        gain: 0.18,
      ),
      const _ToneSpec(
        frequency: 415.3,
        type: _WaveType.triangle,
        startSec: 0.13,
        durationSec: 0.22,
        gain: 0.15,
      ),
    ]);

    _cache['click'] = _renderWav([
      const _ToneSpec(
        frequency: 660,
        endFrequency: 520,
        type: _WaveType.sine,
        startSec: 0,
        durationSec: 0.05,
        gain: 0.12,
      ),
    ]);

    _cache['reset'] = _renderWav([
      const _ToneSpec(
        frequency: 340,
        endFrequency: 580,
        type: _WaveType.sine,
        startSec: 0,
        durationSec: 0.15,
        gain: 0.16,
      ),
    ]);
  }

  static const int _sampleRate = 22050;
  final Map<String, Uint8List> _cache = {};
  final List<AudioPlayer> _pool = List.generate(3, (_) => AudioPlayer());
  int _nextPlayer = 0;

  Future<void> _play(String key, bool enabled, double volume) async {
    if (!enabled || volume <= 0.001) return;
    final bytes = _cache[key];
    if (bytes == null) return;
    final player = _pool[_nextPlayer];
    _nextPlayer = (_nextPlayer + 1) % _pool.length;
    try {
      await player.stop();
      await player.setVolume(volume.clamp(0.0, 1.0));
      await player.play(BytesSource(bytes, mimeType: 'audio/wav'));
    } catch (_) {
      // Ignore audio backend errors on headless/restricted platforms.
    }
  }

  void playMove(PlayerMark mark, bool enabled, double volume) =>
      _play(mark == PlayerMark.x ? 'X' : 'O', enabled, volume);

  void playWin(bool enabled, double volume) => _play('win', enabled, volume);

  void playLose(bool enabled, double volume) => _play('lose', enabled, volume);

  void playDraw(bool enabled, double volume) => _play('draw', enabled, volume);

  void playClick(bool enabled, double volume) =>
      _play('click', enabled, volume);

  void playReset(bool enabled, double volume) =>
      _play('reset', enabled, volume);

  void dispose() {
    for (final p in _pool) {
      p.dispose();
    }
  }

  static Uint8List _renderWav(List<_ToneSpec> specs) {
    var maxEnd = 0.0;
    for (final s in specs) {
      final end = s.startSec + s.durationSec + 0.025;
      if (end > maxEnd) maxEnd = end;
    }
    final numSamples = (maxEnd * _sampleRate).ceil();
    final mix = Float64List(numSamples);

    for (final s in specs) {
      final startIdx = (s.startSec * _sampleRate).round();
      final totalLen = (s.durationSec * _sampleRate).round();
      var phase = 0.0;
      final endFreq = s.endFrequency ?? s.frequency;
      for (var i = 0; i < totalLen && (startIdx + i) < numSamples; i++) {
        final t = i / _sampleRate;
        final progress = i / max(1, totalLen - 1);
        final freq = s.endFrequency != null
            ? s.frequency * pow(max(40.0, endFreq) / s.frequency, progress)
            : s.frequency;
        phase += 2 * pi * freq / _sampleRate;

        final raw = switch (s.type) {
          _WaveType.sine => sin(phase),
          _WaveType.triangle => (2 / pi) * asin(sin(phase)),
          _WaveType.sawtooth => 2 * ((phase / (2 * pi)) % 1.0) - 1,
        };

        // Smooth attack (15ms) and exponential release envelope.
        final attack = t < 0.015 ? (t / 0.015) : 1.0;
        final decay = pow(1 - progress, 1.85).toDouble();
        mix[startIdx + i] += raw * s.gain * attack * decay;
      }
    }

    final dataSize = numSamples * 2;
    final buffer = ByteData(44 + dataSize);
    void writeAscii(int offset, String s) {
      for (var i = 0; i < s.length; i++) {
        buffer.setUint8(offset + i, s.codeUnitAt(i));
      }
    }

    writeAscii(0, 'RIFF');
    buffer.setUint32(4, 36 + dataSize, Endian.little);
    writeAscii(8, 'WAVE');
    writeAscii(12, 'fmt ');
    buffer.setUint32(16, 16, Endian.little); // PCM chunk size
    buffer.setUint16(20, 1, Endian.little); // PCM format
    buffer.setUint16(22, 1, Endian.little); // mono
    buffer.setUint32(24, _sampleRate, Endian.little);
    buffer.setUint32(28, _sampleRate * 2, Endian.little); // byte rate
    buffer.setUint16(32, 2, Endian.little); // block align
    buffer.setUint16(34, 16, Endian.little); // bits per sample
    writeAscii(36, 'data');
    buffer.setUint32(40, dataSize, Endian.little);

    for (var i = 0; i < numSamples; i++) {
      final sample = (mix[i].clamp(-0.98, 0.98) * 32767).round();
      buffer.setInt16(44 + i * 2, sample, Endian.little);
    }
    return buffer.buffer.asUint8List();
  }
}
