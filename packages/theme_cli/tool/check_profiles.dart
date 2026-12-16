// Guardrails for the per-profile rule packs. Run from packages/theme_cli:
//   dart run tool/check_profiles.dart
// Exits 1 when a pack is inconsistent.
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:theme_cli/src/composition_lint.dart';
import 'package:theme_cli/src/layout_recipe.dart';
import 'package:theme_cli/src/profile_pack.dart';
import 'package:theme_core/theme_core.dart';

Map<String, Set<String>> _valid() => {
  'gauges': {for (final v in GaugeStyle.values) v.name},
  'dayStrips': {for (final v in DayStripStyle.values) v.name},
  'tickers': {for (final v in TickerStyle.values) v.name},
  'calendars': {for (final v in CalendarStyle.values) v.name},
  'unlockSkins': {for (final v in UnlockSkin.values) v.name},
  'iconShapes': {for (final v in IconShape.values) v.name},
  'iconEffects': {for (final v in IconEffect.values) v.name},
  'iconTextures': {for (final v in IconTexture.values) v.name},
};

int _lines(String path) => File(path).readAsLinesSync().length;

void main() {
  final dir = Directory.current.path;
  final problems = <String>[];
  void fail(String m) => problems.add(m);

  final core = p.join(dir, 'Rules.md');
  if (_lines(core) > 110) fail('Rules.md is over 110 lines; move detail out.');

  final valid = _valid();
  final fonts = FontAssignment.load(dir);
  if (fonts == null) fail('rules/font-sheets/assignment.json is missing.');
  final seen = <String, Map<String, String>>{};

  for (final user in themeUsers) {
    final guide = p.join(dir, 'profiles', user, 'guide.md');
    if (!File(guide).existsSync()) {
      fail('$user: guide.md is missing.');
    } else if (_lines(guide) > 80) {
      fail('$user: guide.md is over 80 lines.');
    }
    final ProfilePack? pack;
    try {
      pack = ProfilePack.load(dir, user);
    } on Object catch (e) {
      fail('$user: profile.json unreadable: $e');
      continue;
    }
    if (pack == null) {
      fail('$user: profile.json is missing.');
      continue;
    }
    final raw =
        jsonDecode(
              File(
                p.join(dir, 'profiles', user, 'profile.json'),
              ).readAsStringSync(),
            )
            as Map<String, dynamic>;
    for (final k in (raw['lanes'] as Map? ?? {}).keys) {
      if (styleLanes.containsKey(k)) {
        fail(
          '$user: profile.json lane "$k" belongs in theme_core style_lanes.',
        );
      }
    }
    for (final lane in ProfilePack.laneNames) {
      for (final v in pack.lanes[lane] ?? const <String>{}) {
        if (!valid[lane]!.contains(v)) {
          fail('$user: $lane "$v" is not a spec value.');
        }
        final owner = (seen[lane] ??= {}).putIfAbsent(v, () => user);
        if (owner != user) fail('$lane "$v" is in both $owner and $user.');
      }
    }
    final extra = pack.lanes.keys.where(
      (k) => !ProfilePack.laneNames.contains(k),
    );
    for (final k in extra) {
      fail('$user: unknown lane "$k".');
    }
    for (final t in pack.shortcutsAllowed) {
      if (!ElementType.values.any((e) => e.name == t && e.isIcon)) {
        fail('$user: shortcut "$t" is not an icon element.');
      }
    }
    for (final t in pack.unlockExtra) {
      if (!ElementType.values.any((e) => e.name == t && e.isUnlockControl)) {
        fail('$user: unlock extra "$t" is not an unlock control.');
      }
    }
    for (final pk in pack.iconPacks) {
      if (pk != themeIconPacks[user]) {
        fail('$user: icon pack $pk is not its own (${themeIconPacks[user]}).');
      }
      if (!Directory(
        p.join(dir, '..', '..', 'assets', 'icons', pk),
      ).existsSync()) {
        fail('$user: assets/icons/$pk does not exist.');
      }
    }
    for (final m in pack.materials) {
      if (!ClockMaterial.values.any((e) => e.name == m)) {
        fail('$user: clock material "$m" is unknown.');
      }
    }
    if (fonts != null && (fonts.clock[user]?.isEmpty ?? true)) {
      fail('$user: no clock fonts in assignment.json.');
    }
  }

  _selfTest(dir, fail);
  _checkLayouts(dir, fail);

  for (final lane in ProfilePack.laneNames) {
    final free = valid[lane]!.difference((seen[lane] ?? {}).keys.toSet())
      ..remove('none');
    if (free.isEmpty) continue;
    if (styleLanes.containsKey(lane)) {
      fail('Nobody owns $lane: ${free.join(', ')}');
    } else {
      stdout.writeln('Unassigned $lane: ${free.join(', ')}');
    }
  }
  for (final e in styleLanes.entries) {
    for (final u in e.value.keys) {
      if (!themeUsers.contains(u)) {
        fail('style_lanes ${e.key}: unknown user $u.');
      }
    }
  }

  if (problems.isEmpty) {
    stdout.writeln('Profile packs are consistent.');
  } else {
    problems.forEach(stderr.writeln);
    exit(1);
  }
}

/// A spec that breaks piyush's and abhishek's lanes must warn; a clean one must not.
void _selfTest(String dir, void Function(String) fail) {
  Set<String> codes(
    String user,
    List<Map<String, Object?>> extra, {
    Map<String, Object?>? icons,
  }) {
    final json = baseSpec(title: 'T', user: user);
    final lockscreen = json['lockscreen'] as Map<String, Object?>;
    lockscreen['elements'] = extra;
    if (icons != null) json['icons'] = {'pack': 'u7', ...icons};
    final spec = ThemeSpec.parse(json).spec;
    if (spec == null) {
      fail('self-test: spec for $user did not parse.');
      return {};
    }
    return {for (final i in ProfilePack.load(dir, user)!.check(spec)) i.code};
  }

  final bad = codes(
    'piyush',
    [
      {'type': 'hourClock', 'font': 'Orbitron'},
      {'type': 'gaugeSet', 'gaugeStyle': 'neonOrbit'},
      {'type': 'swipeUpUnlock', 'unlockSkin': 'glowOrb'},
      {'type': 'cameraIcon'},
      {'type': 'dialerIcon'},
      {'type': 'themeIcon'},
    ],
    icons: {'shape': 'hexagon'},
  );
  for (final c in [
    'lane.font',
    'lane.gauges',
    'lane.unlockSkins',
    'lane.shortcut_count',
    'lane.iconShapes',
  ]) {
    if (!bad.contains(c)) {
      fail('self-test: piyush breaks $c but it did not warn.');
    }
  }
  final good = codes(
    'piyush',
    [
      {'type': 'hourClock', 'font': 'Tungsten', 'isWallpaperGlass': true},
      {'type': 'dayStrip', 'dayStripStyle': 'glassPills'},
      {'type': 'swipeUpUnlock', 'unlockSkin': 'liquidGlass'},
      {'type': 'settingIcon'},
      {'type': 'cameraIcon'},
    ],
    icons: {'shape': 'pill'},
  );
  if (good.isNotEmpty) fail('self-test: clean piyush spec warned: $good');
  final abhishek = codes('abhishek', [
    {'type': 'hourClock', 'font': 'Chewy-Regular', 'clockMaterial': 'felt'},
    {'type': 'settingIcon'},
  ]);
  if (abhishek.contains('lane.clock_material')) {
    fail('self-test: abhishek felt material warned.');
  }
  if (!abhishek.contains('lane.shortcut_count')) {
    fail('self-test: abhishek corner icon did not warn.');
  }
  final other = codes('suraj', [
    {'type': 'hourClock', 'clockMaterial': 'felt'},
  ]);
  if (!other.contains('lane.clock_material')) {
    fail('self-test: suraj material did not warn.');
  }
  final slide = codes('suraj', [
    {'type': 'swipeUpUnlock', 'unlockSkin': 'keycap'},
    {'type': 'slideToUnlock', 'unlockSkin': 'arrowTrack'},
  ]);
  if (slide.any((c) => c.startsWith('lane.unlock'))) {
    fail('self-test: suraj swipe-up plus slide warned: $slide');
  }
  final foreign = codes('suraj', [
    {'type': 'swipeUpUnlock', 'unlockSkin': 'liquidGlass'},
    {'type': 'calendarGrid', 'calendarStyle': 'notebookSpiral'},
  ]);
  if (!foreign.contains('lane.unlockSkins') ||
      !foreign.contains('lane.calendars')) {
    fail('self-test: suraj using other profiles\' looks did not warn.');
  }
  final ownPack = codes('suraj', [], icons: {'pack': 'u1'});
  final otherPack = codes('suraj', [], icons: {'pack': 'u7'});
  if (ownPack.contains('lane.icon_pack') ||
      !otherPack.contains('lane.icon_pack')) {
    fail('self-test: suraj icon pack check is wrong.');
  }
  final gauges = codes('suraj', [
    {'type': 'gaugeSet', 'gaugeStyle': 'bezelBold'},
  ]);
  if (gauges.contains('lane.gauges')) {
    fail('self-test: suraj gauge warned.');
  }
  for (final user in ['piyush', 'risecraft', 'abhishek', 'rajat']) {
    final other = codes(user, [
      {'type': 'gaugeSet', 'gaugeStyle': 'tickDial'},
    ]);
    if (!other.contains('lane.gauges')) {
      fail('self-test: $user gauge did not warn.');
    }
  }
  final two = codes('suraj', [
    {'type': 'swipeUpUnlock'},
    {'type': 'slideToUnlock'},
    {'type': 'tapToUnlock'},
  ]);
  if (!two.contains('lane.unlock_extra')) {
    fail('self-test: two extra unlock controls did not warn.');
  }
  final tap = codes('piyush', [
    {'type': 'swipeUpUnlock'},
    {'type': 'tapToUnlock'},
  ]);
  if (!tap.contains('lane.unlock_type')) {
    fail('self-test: piyush tap unlock did not warn.');
  }
  final none = codes('suraj', [
    {'type': 'slideToUnlock'},
  ]);
  if (!none.contains('lane.unlock_swipe_up')) {
    fail('self-test: missing swipe-up did not warn.');
  }
}

/// Every recipe must build at its defaults and at its limits, produce valid
/// elements and trigger no layout warning.
void _checkLayouts(String dir, void Function(String) fail) {
  final problems = <String>[];
  final recipes = loadRecipes(dir, problems: problems);
  problems.forEach(fail);
  if (recipes.length < 8) fail('Only ${recipes.length} layouts load.');
  final ids = <String>{};
  for (final r in recipes) {
    if (!ids.add(r.id)) fail('Layout id ${r.id} is used twice.');
    for (final u in r.users) {
      if (u != '*' && !themeUsers.contains(u)) {
        fail('${r.id}: unknown user $u.');
      }
    }
    final described = r.describe()['params'] as Map<String, Object?>;
    final cases = <Map<String, num>>[
      {},
      for (final e in described.entries) ...[
        if ((e.value as Map)['min'] is num)
          {e.key: (e.value as Map)['min'] as num},
        if ((e.value as Map)['max'] is num)
          {e.key: (e.value as Map)['max'] as num},
      ],
    ];
    for (final c in cases) {
      final BuiltLayout built;
      try {
        built = r.build(c);
      } on Object catch (e) {
        fail('${r.id} $c: $e');
        continue;
      }
      final json = baseSpec(title: 'T', user: 'suraj');
      (json['lockscreen'] as Map<String, Object?>)['elements'] = built.elements;
      final spec = ThemeSpec.parse(json).spec;
      if (spec == null) {
        fail('${r.id} $c: elements do not parse.');
        continue;
      }
      if (c.isEmpty) {
        if (built.notes.isNotEmpty) fail('${r.id}: ${built.notes}');
        final lint = compositionIssues(spec).map((i) => i.code).toList();
        if (lint.isNotEmpty) fail('${r.id} defaults warn: $lint');
      }
    }
  }
  final bad = baseSpec(title: 'T');
  (bad['lockscreen'] as Map<String, Object?>)['elements'] = [
    {'type': 'hourClock', 'dx': -20, 'dy': -150, 'scale': 3.0},
    {'type': 'minClock', 'dx': 20, 'dy': -150, 'scale': 3.0},
  ];
  final codes = compositionIssues(
    ThemeSpec.parse(bad).spec!,
  ).map((i) => i.code);
  if (!codes.contains('layout.clock_touch')) {
    fail('self-test: touching digits did not warn.');
  }
}
