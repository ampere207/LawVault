import 'dart:convert';

/// RFC 8785 JSON Canonicalization Scheme for JSON-like Dart values (Map with String keys, List, String, num, bool,
/// null). Must match the server's `canonicalize` byte for byte: the device signs these bytes and the API verifies
/// them (spec §12.1). Checked against packages/contracts/test-vectors/jcs.json.
String canonicalize(Object? value) {
  final out = StringBuffer();
  _write(out, value);
  return out.toString();
}

void _write(StringBuffer out, Object? v) {
  switch (v) {
    case null:
      out.write('null');
    case final bool b:
      out.write(b ? 'true' : 'false');
    case final num n:
      out.write(_number(n));
    case final String s:
      out.write(jsonEncode(s));
    case final List<Object?> list:
      out.write('[');
      for (var i = 0; i < list.length; i++) {
        if (i > 0) out.write(',');
        _write(out, list[i]);
      }
      out.write(']');
    case final Map<Object?, Object?> map:
      // Keys sort by UTF-16 code units, which is how Dart compares strings.
      final keys = map.keys.cast<String>().toList()..sort();
      out.write('{');
      for (var i = 0; i < keys.length; i++) {
        if (i > 0) out.write(',');
        out
          ..write(jsonEncode(keys[i]))
          ..write(':');
        _write(out, map[keys[i]]);
      }
      out.write('}');
    default:
      throw ArgumentError('not a JSON value: ${v.runtimeType}');
  }
}

/// ECMAScript Number.prototype.toString, as RFC 8785 §3.2.2.3 requires.
String _number(num n) {
  if (n is int) return n.toString();
  final d = n.toDouble();
  if (d.isNaN || d.isInfinite) throw ArgumentError('JSON has no NaN/Infinity');
  if (d == 0) return '0'; // also -0
  if (d == d.truncateToDouble() && d.abs() < 1e21) {
    return BigInt.from(d).toString();
  }
  // Dart's shortest round-trip digits match ECMAScript; normalise the exponent spelling to JS's ("1e+21").
  var s = d.toString();
  if (s.contains('e')) {
    final parts = s.split('e');
    var mant = parts[0];
    if (mant.endsWith('.0')) mant = mant.substring(0, mant.length - 2);
    final exp = parts[1].startsWith('-') || parts[1].startsWith('+')
        ? parts[1]
        : '+${parts[1]}';
    s = '${mant}e$exp';
  }
  return s;
}
