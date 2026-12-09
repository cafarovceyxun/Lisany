// Təmrin səs effektləri — marimbaya bənzər, təbii səslənən, hər biri bir neçə
// variantda ki, eyni səs bezdirməsin.
//   dart run tool/gen_sfx.dart
//
//   correct_1..3  düz cavab (təsadüfi, ardıcıl təkrarsız)
//   combo_1..3    ardıcıl 3, 4, 5+ düz cavab (getdikcə yüksələn arpecio)
//   wrong_1..2    səhv cavab (boğuq, aşağı taxta səsi — cəzalandırıcı deyil)
//   pair_1..5     cütləşdirmədə hər tapılan cüt (pentatonik pillə ilə qalxır)
//   complete      dərs/təkrar bitəndə qısa final
//
// Təbiilik üçün: marimba lövhəsinin qeyri-harmonik obertonları (1 : 3.98 : 9.9),
// çubuq zərbəsinin qısa küyü, yüksək notların tez sönməsi, hər zərbədə azacıq
// vaxt/güc fərqi və kiçik otaq əks-sədası. Təsadüf sabit toxumludur — skript
// hər dəfə eyni faylları verir.
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

const _sampleRate = 44100;
const _dir = 'assets/audio/sfx';
final _rand = Random(7);

// Notlar (Hz).
const _a3 = 220.00, _cs4 = 277.18, _d4 = 293.66, _e4 = 329.63, _g4 = 392.00;
const _c5 = 523.25, _d5 = 587.33, _e5 = 659.25, _fs5 = 739.99, _g5 = 783.99;
const _gs5 = 830.61, _a5 = 880.00, _b5 = 987.77, _c6 = 1046.50, _e6 = 1318.51;
const _c4 = 261.63, _f3 = 174.61;

void main() {
  Directory(_dir).createSync(recursive: true);
  final out = <String, Float64List>{
    // Düz: iki notlu qalxan motiv və ya tək dolğun akord.
    'correct_1': _render(0.62, [_Hit(0, _g5, .62), _Hit(.10, _c6, .78)]),
    'correct_2': _render(0.62, [_Hit(0, _e5, .62), _Hit(.09, _a5, .78)]),
    'correct_3': _render(0.62, [
      _Hit(0, _c5, .55, hardness: .5),
      _Hit(.012, _e5, .6, hardness: .5),
      _Hit(.024, _g5, .72),
    ]),
    // Kombo: sürətli arpecio, hər pillədə bir ton yuxarı.
    'combo_1': _arp([_c5, _e5, _g5, _c6]),
    'combo_2': _arp([_d5, _fs5, _a5, _d5 * 2]),
    'combo_3': _arp([_e5, _gs5, _b5, _e6], roll: true),
    // Səhv: aşağı, boğuq (çubuq lövhəni basıb saxlayır) iki zərbə.
    'wrong_1': _render(
      0.5,
      [
        _Hit(0, _d4, .7, hardness: .25, damp: 3.2),
        _Hit(.13, _a3, .8, hardness: .2, damp: 2.6),
      ],
      wet: .08,
      peak: .58,
    ),
    'wrong_2': _render(
      0.5,
      [
        _Hit(0, _e4, .65, hardness: .25, damp: 3.4),
        _Hit(.12, _cs4, .78, hardness: .2, damp: 2.8),
      ],
      wet: .08,
      peak: .58,
    ),
    'complete': _complete(),
  };
  // C5 D5 E5 G5 A5 — hər yeni cüt bir pillə yuxarı, yumşaq çubuqla.
  const pentatonic = [_c5, _d5, _e5, _g5, _a5];
  for (var i = 0; i < pentatonic.length; i++) {
    out['pair_${i + 1}'] = _render(0.4, [
      _Hit(0, pentatonic[i], .6, hardness: .4, damp: 2.2),
    ], peak: .45);
  }
  for (final e in out.entries) {
    _writeWav('$_dir/${e.key}.wav', e.value);
  }
  stdout.writeln('$_dir: ${out.length} fayl yaradıldı');
}

/// Bir çubuq zərbəsi: [at] saniyədə, [vel] gücü (0..1), [hardness] çubuğun
/// sərtliyi (yuxarı obertonlar və zərbə küyü), [damp] sönmə sürəti çarpanı.
class _Hit {
  final double at, freq, vel, hardness, damp;
  const _Hit(
    this.at,
    this.freq,
    this.vel, {
    this.hardness = .65,
    this.damp = 1,
  });
}

Float64List _arp(List<double> notes, {bool roll = false}) {
  final hits = <_Hit>[
    for (var i = 0; i < notes.length; i++)
      _Hit(.065 * i, notes[i], i == notes.length - 1 ? .8 : .58),
  ];
  if (roll) {
    // Son notda qısa marimba "trel"i — sönən təkrar zərbələr.
    final top = notes.last, t0 = .065 * (notes.length - 1);
    for (var k = 1; k <= 4; k++) {
      hits.add(_Hit(t0 + .055 * k, top, .42 - .07 * k, hardness: .45));
    }
  }
  return _render(0.85, hits);
}

Float64List _complete() {
  final hits = <_Hit>[
    for (final (i, f) in [_c5, _e5, _g5, _c6].indexed)
      _Hit(.085 * i, f, .6 + .05 * i),
  ];
  // Akord: aşağı səslər yumşaq çubuqla, üstdə C6 — və sakit trel ilə uzanır.
  const chordAt = .40;
  for (final f in [_f3 * 1.0, _c4, _g4, _e5]) {
    hits.add(_Hit(chordAt, f, .55, hardness: .35));
  }
  hits.add(_Hit(chordAt, _c6, .7));
  for (var k = 1; k <= 6; k++) {
    hits.add(_Hit(chordAt + .07 * k, _c6, .34 - .045 * k, hardness: .4));
    hits.add(_Hit(chordAt + .07 * k + .035, _e5, .3 - .04 * k, hardness: .35));
  }
  return _render(1.5, hits, wet: .16, peak: .8);
}

Float64List _render(
  double seconds,
  List<_Hit> hits, {
  double wet = .13,
  double peak = .78,
}) {
  final buf = Float64List((_sampleRate * seconds).round());
  for (final h in hits) {
    _addBar(buf, h);
  }
  _reverb(buf, wet: wet);
  return _normalize(buf, peak: peak);
}

/// Marimba lövhəsinin modal modeli.
void _addBar(Float64List buf, _Hit h) {
  if (h.vel <= 0) return;
  // İnsan əli: ±2 ms vaxt, ±6 % güc fərqi.
  final jitter = (_rand.nextDouble() - .5) * .004;
  final start = max(0, ((h.at + jitter) * _sampleRate).round());
  final vel = h.vel * (.94 + _rand.nextDouble() * .12);
  // Yüksək notlar tez sönür; marimbada aşağı notlar uzun zümzümə edir.
  final base = (2.0 + h.freq / 240) * h.damp;
  final partials = <(double ratio, double amp, double decay)>[
    (1.0, 1.0, base),
    (3.98, .28 * h.hardness, base * 3.4),
    (9.9, .09 * h.hardness * h.hardness, base * 8),
  ];
  const attack = .0012;
  final len = min(buf.length - start, (_sampleRate * 6 / base).round());
  for (final (ratio, amp, decay) in partials) {
    final f = h.freq * ratio;
    if (f > 15000 || amp <= 0) continue;
    final w = 2 * pi * f / _sampleRate;
    for (var i = 0; i < len; i++) {
      final t = i / _sampleRate;
      final att = t < attack ? .5 * (1 - cos(pi * t / attack)) : 1.0;
      buf[start + i] += vel * amp * att * exp(-t * decay) * sin(w * i);
    }
  }
  // Çubuğun lövhəyə dəyməsi: çox qısa, süzgəcdən keçmiş küy.
  final noiseN = min(buf.length - start, (_sampleRate * .02).round());
  final cut = .08 + .35 * h.hardness; // bir qütblü aşağı keçid süzgəci
  var lp = 0.0;
  for (var i = 0; i < noiseN; i++) {
    final t = i / _sampleRate;
    lp += cut * ((_rand.nextDouble() * 2 - 1) - lp);
    buf[start + i] += vel * .22 * h.hardness * exp(-t * 380) * lp;
  }
}

/// Kiçik otaq: Schroeder əks-sədası (4 daraq + 2 tam keçid süzgəci).
void _reverb(Float64List buf, {required double wet}) {
  if (wet <= 0) return;
  final n = buf.length;
  final out = Float64List(n);
  for (final (ms, g) in [(29.7, .72), (37.1, .7), (41.1, .68), (43.7, .66)]) {
    final d = (ms * _sampleRate / 1000).round();
    final line = Float64List(d);
    var idx = 0, damp = 0.0;
    for (var i = 0; i < n; i++) {
      final y = line[idx];
      damp = y * .6 + damp * .4; // yüksək tezlikləri udur
      line[idx] = buf[i] + damp * g;
      out[i] += y;
      idx = (idx + 1) % d;
    }
  }
  for (final ms in [5.0, 1.7]) {
    final d = (ms * _sampleRate / 1000).round();
    final line = Float64List(d);
    var idx = 0;
    const g = .7;
    for (var i = 0; i < n; i++) {
      final b = line[idx];
      final x = out[i];
      final y = -g * x + b;
      line[idx] = x + g * y;
      out[i] = y;
      idx = (idx + 1) % d;
    }
  }
  for (var i = 0; i < n; i++) {
    buf[i] = buf[i] * (1 - wet) + out[i] * wet * .5;
  }
}

Float64List _normalize(Float64List buf, {required double peak}) {
  var maxAbs = 0.0;
  for (final v in buf) {
    maxAbs = max(maxAbs, v.abs());
  }
  if (maxAbs == 0) return buf;
  final scale = peak / maxAbs;
  // Son 40 ms-də sıfıra yumşaq sönmə (klik olmasın).
  final fadeN = (_sampleRate * .04).round();
  for (var i = 0; i < buf.length; i++) {
    var v = buf[i] * scale;
    final rem = buf.length - 1 - i;
    if (rem < fadeN) v *= .5 * (1 - cos(pi * rem / fadeN));
    buf[i] = v.clamp(-1.0, 1.0);
  }
  return buf;
}

void _writeWav(String path, Float64List samples) {
  final dataBytes = samples.length * 2;
  final out = ByteData(44 + dataBytes);
  void ascii(int offset, String s) {
    for (var i = 0; i < s.length; i++) {
      out.setUint8(offset + i, s.codeUnitAt(i));
    }
  }

  ascii(0, 'RIFF');
  out.setUint32(4, 36 + dataBytes, Endian.little);
  ascii(8, 'WAVE');
  ascii(12, 'fmt ');
  out.setUint32(16, 16, Endian.little); // PCM
  out.setUint16(20, 1, Endian.little); // Linear PCM
  out.setUint16(22, 1, Endian.little); // Mono
  out.setUint32(24, _sampleRate, Endian.little);
  out.setUint32(28, _sampleRate * 2, Endian.little); // ByteRate
  out.setUint16(32, 2, Endian.little); // BlockAlign
  out.setUint16(34, 16, Endian.little); // BitsPerSample
  ascii(36, 'data');
  out.setUint32(40, dataBytes, Endian.little);

  for (var i = 0; i < samples.length; i++) {
    final pcm = (samples[i] * 32767.0).round().clamp(-32768, 32767);
    out.setInt16(44 + i * 2, pcm, Endian.little);
  }
  File(path).writeAsBytesSync(out.buffer.asUint8List());
}
