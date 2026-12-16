import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

/// A parameterised arrangement of the clock and date, read from
/// `layouts/<id>.json`. Numbers in it may be formulas: a string starting with
/// `=` over the parameters and derived values (`+ - * /`, brackets).
class LayoutRecipe {
  LayoutRecipe._(this.json);

  final Map<String, dynamic> json;

  String get id => json['id'] as String;
  String get name => json['name'] as String;
  String get archetype => json['archetype'] as String? ?? '';
  String get suits => json['suits'] as String? ?? '';

  /// Where the clock sits: top, middle or bottom third.
  String get band => json['band'] as String? ?? 'top';

  /// Which side the clock leans to: left, right or centre.
  String get side => json['side'] as String? ?? 'centre';

  List<String> get users => [
    for (final u in (json['users'] as List? ?? const ['*'])) '$u',
  ];

  bool allows(String user) => users.contains('*') || users.contains(user);

  Map<String, dynamic> get _params =>
      json['params'] as Map<String, dynamic>? ?? {};

  Map<String, Object?> describe() => {
    'id': id,
    'name': name,
    'archetype': archetype,
    'band': band,
    'side': side,
    'suits': suits,
    'params': {
      for (final e in _params.entries)
        e.key: {
          'default': e.value['default'],
          if (e.value['min'] != null) 'min': e.value['min'],
          if (e.value['max'] != null) 'max': e.value['max'],
          if (e.value['note'] != null) 'note': e.value['note'],
        },
    },
  };

  /// Resolves the parameters ([overrides] clamped to their range), then the
  /// elements and anchors. Throws [FormatException] on an unknown parameter
  /// or a bad formula.
  BuiltLayout build([Map<String, num> overrides = const {}]) {
    for (final k in overrides.keys) {
      if (!_params.containsKey(k)) {
        throw FormatException(
          'Unknown parameter "$k"; this layout has ${_params.keys.join(', ')}.',
        );
      }
    }
    final scope = <String, num>{};
    final notes = <String>[];
    for (final e in _params.entries) {
      final spec = e.value as Map<String, dynamic>;
      var v = overrides[e.key] ?? _num(spec['default'], scope);
      final min = spec['min'] as num?, max = spec['max'] as num?;
      if (min != null && v < min) {
        notes.add('${e.key} $v raised to $min.');
        v = min;
      }
      if (max != null && v > max) {
        notes.add('${e.key} $v lowered to $max.');
        v = max;
      }
      scope[e.key] = v;
    }
    final derived = json['derived'] as Map<String, dynamic>? ?? {};
    for (final e in derived.entries) {
      scope[e.key] = _num(e.value, scope);
    }
    Object? resolve(Object? v) {
      if (v is String && v.startsWith('=')) {
        return double.parse(_num(v, scope).toStringAsFixed(1));
      }
      if (v is Map) {
        return {for (final e in v.entries) '${e.key}': resolve(e.value)};
      }
      if (v is List) return [for (final e in v) resolve(e)];
      return v;
    }

    final elements = [
      for (final e in (json['elements'] as List))
        resolve(e) as Map<String, dynamic>,
    ];
    final anchors = {
      for (final e in (json['anchors'] as Map<String, dynamic>? ?? {}).entries)
        e.key: resolve(e.value),
    };
    final edges = [
      for (final k in const ['left', 'right'])
        if (anchors[k] case final num v when v.abs() > 138)
          'The digits\' $k edge is at $v, off screen: lower scale or spread.',
    ];
    return BuiltLayout(
      elements,
      {
        for (final e in _params.keys)
          e: double.parse(scope[e]!.toStringAsFixed(2)),
      },
      anchors,
      [...notes, ..._safeAreaNotes(elements, scope), ...edges],
    );
  }

  /// Digits (height `h`) must stay at least 40 units from the top and bottom
  /// and inside the sides.
  List<String> _safeAreaNotes(
    List<Map<String, dynamic>> elements,
    Map<String, num> scope,
  ) {
    final h = scope['h'];
    final out = <String>[];
    for (final e in elements) {
      final type = e['type'] as String;
      final dy = (e['dy'] as num?) ?? 0;
      final dx = (e['dx'] as num?) ?? 0;
      final isDigit = const {'hourClock', 'minClock'}.contains(type);
      final half = isDigit && h != null ? h / 2 : 0;
      if (dy - half < -260 || dy + half > 260) {
        out.add('$type reaches past the top or bottom safe area (dy $dy).');
      }
      if (dx.abs() > 138) out.add('$type is off screen (dx $dx).');
    }
    return out;
  }

  static num _num(Object? v, Map<String, num> scope) {
    if (v is num) return v;
    if (v is String && v.startsWith('=')) {
      return _Expr(v.substring(1), scope).eval();
    }
    throw FormatException('Expected a number or a formula, got "$v".');
  }
}

class BuiltLayout {
  BuiltLayout(this.elements, this.params, this.anchors, this.notes);

  final List<Map<String, dynamic>> elements;
  final Map<String, num> params;

  /// Where a widget block can lock onto the clock (edges, centre, rows below
  /// and above), in canvas units.
  final Map<String, Object?> anchors;
  final List<String> notes;
}

/// The recipes in [dir] (`<rules dir>/layouts`), sorted by id; files that
/// don't parse are skipped and named in [problems].
List<LayoutRecipe> loadRecipes(String rulesDir, {List<String>? problems}) {
  final dir = Directory(p.join(rulesDir, 'layouts'));
  if (!dir.existsSync()) return [];
  final out = <LayoutRecipe>[];
  final files =
      dir
          .listSync()
          .whereType<File>()
          .where((f) => p.extension(f.path) == '.json')
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  for (final f in files) {
    try {
      final json = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
      final r = LayoutRecipe._(json);
      r.build(); // fail now, not when the agent asks
      out.add(r);
    } on Object catch (e) {
      problems?.add('${p.basename(f.path)}: $e');
    }
  }
  return out;
}

class _Expr {
  _Expr(this.src, this.scope);

  final String src;
  final Map<String, num> scope;
  var _i = 0;

  num eval() {
    final v = _sum();
    _skip();
    if (_i != src.length) throw FormatException('Bad formula "=$src".');
    return v;
  }

  void _skip() {
    while (_i < src.length && src[_i] == ' ') {
      _i++;
    }
  }

  bool _eat(String c) {
    _skip();
    if (_i < src.length && src[_i] == c) {
      _i++;
      return true;
    }
    return false;
  }

  num _sum() {
    var v = _product();
    while (true) {
      if (_eat('+')) {
        v += _product();
      } else if (_eat('-')) {
        v -= _product();
      } else {
        return v;
      }
    }
  }

  num _product() {
    var v = _factor();
    while (true) {
      if (_eat('*')) {
        v *= _factor();
      } else if (_eat('/')) {
        v /= _factor();
      } else {
        return v;
      }
    }
  }

  num _factor() {
    if (_eat('-')) return -_factor();
    if (_eat('(')) {
      final v = _sum();
      if (!_eat(')')) throw FormatException('Missing ) in "=$src".');
      return v;
    }
    _skip();
    final start = _i;
    while (_i < src.length && RegExp(r'[A-Za-z0-9_.]').hasMatch(src[_i])) {
      _i++;
    }
    final word = src.substring(start, _i);
    if (word.isEmpty) throw FormatException('Bad formula "=$src".');
    final n = num.tryParse(word);
    if (n != null) return n;
    final v = scope[word];
    if (v == null) throw FormatException('Unknown name "$word" in "=$src".');
    return v;
  }
}
