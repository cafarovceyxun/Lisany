import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Crockford base32 (I, L, O, U yoxdur) — oxunanda qarışmır.
const _alphabet = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';

/// 24 simvolluq bərpa kodu (~120 bit), `XXXX-XXXX-…` şəklində.
String newRecoveryCode([Random? random]) {
  final r = random ?? Random.secure();
  final s = String.fromCharCodes(
    List.generate(24, (_) => _alphabet.codeUnitAt(r.nextInt(32))),
  );
  return formatCode(s);
}

String formatCode(String s) =>
    [for (var i = 0; i < s.length; i += 4) s.substring(i, min(i + 4, s.length))]
        .join('-');

/// Ayırıcılar atılır, böyük hərf, O→0, I/L→1. ⚠️ SQL-dəki `lisany_norm_code` ilə eyni.
String normalizeCode(String s) {
  final b = StringBuffer();
  for (final c in s.toUpperCase().runes) {
    final ch = String.fromCharCode(c);
    if (!RegExp('[0-9A-Z]').hasMatch(ch)) continue;
    b.write(switch (ch) {
      'O' => '0',
      'I' || 'L' => '1',
      _ => ch,
    });
  }
  return b.toString();
}

bool looksLikeRecoveryCode(String s) => normalizeCode(s).length == 24;

/// Bərpa kodundan Supabase Auth-dakı gizli e-poçt. ⚠️ SQL `lisany_recovery_email` ilə eyni olmalıdır
/// (hər iki tərəfin testi eyni nümunəni yoxlayır). Kodu bilməyən e-poçtu tapa bilmir.
String recoveryEmail(String code) {
  final h = sha256.convert(utf8.encode(normalizeCode(code))).toString();
  return 'r-${h.substring(0, 32)}@lisany.invalid';
}
