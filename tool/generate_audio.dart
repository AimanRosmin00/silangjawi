// Menjana audio permainan: muzik latar yang tenang dan kesan bunyi
// "Alhamdulillah" (betul) dan "Cuba lagi" (salah).
//
// Jalankan dari akar projek:
//   dart run tool/generate_audio.dart
//
// Suara diambil daripada tool/audio_src/*_raw.wav (dijana oleh
// tool/generate_voice.ps1). Untuk suara sendiri, gantikan fail itu dengan
// rakaman WAV PCM 16-bit mono, kemudian jalankan skrip ini semula.
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

const rate = 22050;

void main() {
  final music = calmMusic();
  writeWav('assets/audio/music.wav', music);

  final correct = withVoice(
    chime([84, 88, 91, 96], step: .11, gain: .32),
    readWav('tool/audio_src/alhamdulillah_raw.wav'),
    voiceAt: .42,
  );
  writeWav('assets/audio/correct.wav', correct);

  final wrong = withVoice(
    chime([76, 72], step: .2, gain: .26),
    readWav('tool/audio_src/cuba_lagi_raw.wav'),
    voiceAt: .38,
  );
  writeWav('assets/audio/wrong.wav', wrong);
  stdout.writeln('Siap: music.wav, correct.wav, wrong.wav');
}

double hz(num midi) => 440 * math.pow(2, (midi - 69) / 12).toDouble();

/// Nada lembut seperti kalimba / kotak muzik.
void bell(Float64List out, double start, num midi, double gain,
    {double decay = 1.6}) {
  final f = hz(midi);
  final s0 = (start * rate).round();
  final len = (decay * 3 * rate).round();
  for (var i = 0; i < len && s0 + i < out.length; i++) {
    final t = i / rate;
    final attack = math.min(1, t / .006);
    final env = attack * math.exp(-t / (decay * .45));
    final v = math.sin(2 * math.pi * f * t) +
        .28 * math.sin(2 * math.pi * f * 2 * t) * math.exp(-t * 4) +
        .1 * math.sin(2 * math.pi * f * 3.01 * t) * math.exp(-t * 7);
    out[s0 + i] += gain * env * v;
  }
}

/// Pad hangat dengan serangan dan pelepasan perlahan.
void pad(Float64List out, double start, double dur, List<int> notes,
    double gain) {
  final s0 = (start * rate).round();
  final len = ((dur + 1.2) * rate).round();
  for (final n in notes) {
    final f = hz(n);
    for (var i = 0; i < len && s0 + i < out.length; i++) {
      final t = i / rate;
      final a = math.min(1.0, t / 1.1);
      final r = t > dur ? math.max(0.0, 1 - (t - dur) / 1.2) : 1.0;
      final lfo = 1 + .15 * math.sin(2 * math.pi * .25 * t);
      final v = math.sin(2 * math.pi * f * t) +
          .5 * math.sin(2 * math.pi * f * 1.003 * t) +
          .12 * math.sin(2 * math.pi * f * 2 * t);
      out[s0 + i] += gain * a * r * lfo * v / notes.length;
    }
  }
}

/// Gema ringkas (delay suapan balik) untuk ruang yang lembut.
Float64List echo(Float64List dry, {double time = .36, double fb = .38}) {
  final d = (time * rate).round();
  final out = Float64List.fromList(dry);
  for (var i = d; i < out.length; i++) {
    out[i] += out[i - d] * fb;
  }
  return out;
}

Float64List calmMusic() {
  const bpm = 72.0;
  const beat = 60 / bpm;
  const bar = beat * 4;
  // F major: Fmaj7, Dm7, Bbmaj7, Csus4 | Fmaj7, Am7, Bbmaj7, C
  const chords = [
    [53, 57, 60, 64],
    [50, 53, 57, 60],
    [46, 50, 53, 57],
    [48, 53, 55, 60],
    [53, 57, 60, 64],
    [45, 52, 55, 60],
    [46, 50, 53, 57],
    [48, 52, 55, 60],
  ];
  const bass = [41, 38, 34, 36, 41, 33, 34, 36];
  // Melodi pentatonik F (F G A C D): [bar, beat, midi]
  const melody = [
    [0, 0, 72], [0, 1.5, 74], [0, 2, 77], [0, 3, 76],
    [1, 0, 74], [1, 1, 72], [1, 2.5, 69],
    [2, 0, 70], [2, 1, 74], [2, 2, 77], [2, 3, 79],
    [3, 0, 77], [3, 1.5, 76], [3, 2.5, 72],
    [4, 0, 72], [4, 1, 77], [4, 2, 81], [4, 3, 79],
    [5, 0, 76], [5, 1.5, 72], [5, 2.5, 76],
    [6, 0, 74], [6, 1, 77], [6, 2, 74], [6, 3, 70],
    [7, 0, 72], [7, 2, 79], [7, 3, 76],
  ];
  final loopLen = (chords.length * bar * rate).round();
  final buf = Float64List(loopLen + 5 * rate);

  for (var b = 0; b < chords.length; b++) {
    final t = b * bar;
    pad(buf, t, bar, chords[b], .2);
    bell(buf, t, bass[b], .16, decay: 2.4);
    bell(buf, t + beat * 2, bass[b] + 12, .06, decay: 1.6);
    // Arpeggio halus pada separuh rentak
    for (var k = 0; k < 8; k++) {
      final note = chords[b][[0, 2, 1, 3, 2, 1, 3, 2][k]] + 12;
      bell(buf, t + k * beat / 2, note, k == 0 ? .05 : .035, decay: .9);
    }
  }
  for (final m in melody) {
    bell(buf, m[0] * bar + m[1] * beat, m[2], .13, decay: 1.4);
  }

  final wet = echo(buf);
  // Bungkus ekor gema ke permulaan supaya gelung lancar.
  final loop = Float64List(loopLen);
  for (var i = 0; i < wet.length; i++) {
    loop[i % loopLen] += wet[i];
  }
  return normalize(loop, .55);
}

Float64List chime(List<int> notes, {required double step, required double gain}) {
  final out = Float64List((rate * (notes.length * step + 1.6)).round());
  for (var i = 0; i < notes.length; i++) {
    bell(out, i * step, notes[i], gain, decay: 1.1);
  }
  return echo(out, time: .12, fb: .22);
}

Float64List withVoice(Float64List chimes, Float64List voice,
    {required double voiceAt}) {
  final v = normalize(trimSilence(voice), .92);
  final s0 = (voiceAt * rate).round();
  final out = Float64List(math.max(chimes.length, s0 + v.length + rate ~/ 5));
  for (var i = 0; i < chimes.length; i++) {
    out[i] += chimes[i];
  }
  for (var i = 0; i < v.length; i++) {
    out[s0 + i] += v[i];
  }
  // Pudar di hujung
  final fade = rate ~/ 10;
  for (var i = 0; i < fade; i++) {
    out[out.length - 1 - i] *= i / fade;
  }
  return normalize(out, .95);
}

Float64List trimSilence(Float64List x) {
  var a = 0, b = x.length - 1;
  while (a < b && x[a].abs() < .01) {
    a++;
  }
  while (b > a && x[b].abs() < .01) {
    b--;
  }
  return Float64List.sublistView(x, math.max(0, a - 200), math.min(x.length, b + 800));
}

Float64List normalize(Float64List x, double peak) {
  var m = 1e-9;
  for (final v in x) {
    m = math.max(m, v.abs());
  }
  final g = peak / m;
  return Float64List.fromList([for (final v in x) v * g]);
}

/// Membaca WAV PCM 16-bit mono dan menukar kadar sampel ke [rate].
Float64List readWav(String path) {
  final bytes = File(path).readAsBytesSync();
  final data = ByteData.sublistView(bytes);
  var pos = 12, srcRate = rate, channels = 1;
  Float64List? samples;
  while (pos + 8 <= bytes.length) {
    final id = String.fromCharCodes(bytes.sublist(pos, pos + 4));
    final size = data.getUint32(pos + 4, Endian.little);
    if (id == 'fmt ') {
      channels = data.getUint16(pos + 10, Endian.little);
      srcRate = data.getUint32(pos + 12, Endian.little);
      if (data.getUint16(pos + 22, Endian.little) != 16) {
        throw 'Hanya WAV 16-bit disokong: $path';
      }
    } else if (id == 'data') {
      final n = size ~/ (2 * channels);
      samples = Float64List(n);
      for (var i = 0; i < n; i++) {
        samples[i] =
            data.getInt16(pos + 8 + i * 2 * channels, Endian.little) / 32768;
      }
    }
    pos += 8 + size + (size & 1);
  }
  final src = samples ?? (throw 'Tiada data audio: $path');
  if (srcRate == rate) return src;
  final n = (src.length * rate / srcRate).floor();
  final out = Float64List(n);
  for (var i = 0; i < n; i++) {
    final p = i * srcRate / rate;
    final j = p.floor();
    final f = p - j;
    out[i] = src[j] * (1 - f) + (j + 1 < src.length ? src[j + 1] : 0) * f;
  }
  return out;
}

void writeWav(String path, Float64List x) {
  final b = ByteData(44 + x.length * 2);
  void str(int o, String s) {
    for (var i = 0; i < s.length; i++) {
      b.setUint8(o + i, s.codeUnitAt(i));
    }
  }

  str(0, 'RIFF');
  b.setUint32(4, 36 + x.length * 2, Endian.little);
  str(8, 'WAVE');
  str(12, 'fmt ');
  b.setUint32(16, 16, Endian.little);
  b.setUint16(20, 1, Endian.little);
  b.setUint16(22, 1, Endian.little);
  b.setUint32(24, rate, Endian.little);
  b.setUint32(28, rate * 2, Endian.little);
  b.setUint16(32, 2, Endian.little);
  b.setUint16(34, 16, Endian.little);
  str(36, 'data');
  b.setUint32(40, x.length * 2, Endian.little);
  for (var i = 0; i < x.length; i++) {
    b.setInt16(44 + i * 2, (x[i].clamp(-1.0, 1.0) * 32767).round(),
        Endian.little);
  }
  File(path).writeAsBytesSync(b.buffer.asUint8List());
}
