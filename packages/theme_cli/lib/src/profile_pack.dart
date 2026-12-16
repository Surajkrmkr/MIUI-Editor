import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:theme_core/theme_core.dart';

/// Who owns each font: `rules/font-sheets/assignment.json`.
class FontAssignment {
  FontAssignment._(this.clock, this.date, this.broken);

  final Map<String, Set<String>> clock;
  final Map<String, Set<String>> date;
  final Set<String> broken;

  static String _key(String family) => family.trim().toLowerCase();

  static FontAssignment? load(String rulesDir) {
    final file = File(
      p.join(rulesDir, 'rules', 'font-sheets', 'assignment.json'),
    );
    if (!file.existsSync()) return null;
    final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final clock = <String, Set<String>>{};
    final date = <String, Set<String>>{};
    final assigned = json['assigned'] as Map<String, dynamic>? ?? {};
    for (final e in assigned.entries) {
      final lanes = e.value as Map<String, dynamic>;
      Set<String> names(String k) => {
        for (final f in (lanes[k] as List? ?? const [])) _key(f as String),
      };
      clock[e.key] = names('clock');
      date[e.key] = names('date');
    }
    return FontAssignment._(clock, date, {
      for (final f in (json['broken'] as List? ?? const [])) _key(f as String),
    });
  }

  /// The profile that owns [family], or null.
  String? ownerOf(String family) {
    final k = _key(family);
    for (final e in {...clock, ...date}.keys) {
      if ((clock[e]?.contains(k) ?? false) || (date[e]?.contains(k) ?? false)) {
        return e;
      }
    }
    return null;
  }

  bool owns(String user, String family) {
    final k = _key(family);
    return (clock[user]?.contains(k) ?? false) ||
        (date[user]?.contains(k) ?? false);
  }
}

/// One profile's lane data from `profiles/<user>/profile.json`.
class ProfilePack {
  ProfilePack._({
    required this.user,
    required this.status,
    required this.summary,
    required this.lanes,
    required this.shortcutsAllowed,
    required this.shortcutsMax,
    required this.setPreferred,
    required this.unlockExtra,
    required this.iconPacks,
    required this.glass,
    required this.textures,
    required this.materials,
    required this.fonts,
  });

  final String user;
  final String status;
  final String summary;

  /// Lane name (gauges, dayStrips, ...) to the enum names the profile may
  /// use; a lane that is absent or empty is not enforced.
  final Map<String, Set<String>> lanes;
  final Set<String> shortcutsAllowed;
  final int shortcutsMax;
  final bool setPreferred;

  /// Unlock controls allowed beside the required swipe-up, at most one.
  final Set<String> unlockExtra;

  /// The vector icon packs (`assets/icons/<pack>`) the profile may use; empty
  /// means any.
  final Set<String> iconPacks;
  final bool glass;
  final Set<String> textures;
  final Set<String> materials;
  final FontAssignment? fonts;

  bool get provisional => status != 'complete';

  static const laneNames = [
    'gauges',
    'dayStrips',
    'tickers',
    'calendars',
    'unlockSkins',
    'iconShapes',
    'iconEffects',
    'iconTextures',
  ];

  /// Null when the pack does not exist; throws [FormatException] when it is
  /// malformed.
  static ProfilePack? load(String rulesDir, String user) {
    final file = File(p.join(rulesDir, 'profiles', user, 'profile.json'));
    if (!file.existsSync()) return null;
    final json = jsonDecode(file.readAsStringSync());
    if (json is! Map<String, dynamic>) {
      throw FormatException('${file.path} is not a JSON object');
    }
    Set<String> set(Object? v) => {
      for (final s in (v as List? ?? const [])) '$s',
    };
    final lanes = json['lanes'] as Map<String, dynamic>? ?? {};
    final shortcuts = json['shortcuts'] as Map<String, dynamic>? ?? {};
    final clock = json['clock'] as Map<String, dynamic>? ?? {};
    final unlock = json['unlock'] as Map<String, dynamic>? ?? {};
    return ProfilePack._(
      user: user,
      status: json['status'] as String? ?? 'provisional',
      summary: json['summary'] as String? ?? '',
      lanes: {
        ...styleLanesOf(user),
        for (final e in lanes.entries) e.key: set(e.value),
      },
      shortcutsAllowed: set(shortcuts['allowed']),
      shortcutsMax: (shortcuts['max'] as num?)?.toInt() ?? 0,
      setPreferred: shortcuts['setPreferred'] as bool? ?? false,
      unlockExtra: set(unlock['extra']),
      iconPacks: set(json['iconPacks']),
      glass: clock['glass'] as bool? ?? false,
      textures: set(clock['textures']),
      materials: set(clock['materials']),
      fonts: FontAssignment.load(rulesDir),
    );
  }

  Map<String, Object?> toJson() => {
    'user': user,
    'status': status,
    'summary': summary,
    'lanes': {for (final e in lanes.entries) e.key: e.value.toList()},
    'shortcuts': {
      'allowed': shortcutsAllowed.toList(),
      'max': shortcutsMax,
      if (setPreferred) 'use': 'shortcutSet from this profile\'s own styles',
    },
    'unlock': {'required': 'swipeUpUnlock', 'extra': unlockExtra.toList()},
    if (iconPacks.isNotEmpty) 'iconPacks': iconPacks.toList(),
    'clock': {
      'glass': glass,
      'textures': textures.toList(),
      'materials': materials.toList(),
    },
  };

  /// Warnings for choices outside this profile's lanes.
  List<SpecIssue> check(ThemeSpec spec) {
    final issues = <SpecIssue>[];

    void warn(String code, String path, String message, String hint) =>
        issues.add(
          SpecIssue(
            code: code,
            path: path,
            message: message,
            hint: hint,
            severity: IssueSeverity.warning,
          ),
        );

    void lane(
      String lane,
      String value,
      String path,
      String what, {
      bool allowNone = false,
    }) {
      final allowed = lanes[lane] ?? const <String>{};
      // A widget look has one owner, so an empty list means none is allowed.
      if (allowed.isEmpty && !styleLanes.containsKey(lane)) return;
      if (allowNone && (value == 'none' || value.isEmpty)) return;
      if (allowed.contains(value)) return;
      warn(
        'lane.$lane',
        path,
        '$what "$value" is not in $user\'s lane.',
        allowed.isEmpty
            ? '$user has no $lane looks; leave this widget out.'
            : 'Use one of: ${allowed.join(', ')}.',
      );
    }

    final els = spec.lockscreen.elements;
    final icons = <int>[];
    var hasSwipeUp = false;
    var extras = 0;
    var glass = false;
    var textured = false;
    for (var i = 0; i < els.length; i++) {
      final e = els[i];
      if (!e.isVisible) continue;
      final path = '/lockscreen/elements/$i';
      final t = e.type;
      switch (t) {
        case ElementType.gaugeSet:
          lane('gauges', e.gaugeStyle.name, path, 'Gauge style');
        case ElementType.dayStrip:
          lane('dayStrips', e.dayStripStyle.name, path, 'Day strip style');
        case ElementType.countdownTicker:
          lane('tickers', e.tickerStyle.name, path, 'Ticker style');
        case ElementType.calendarGrid:
          lane('calendars', e.calendarStyle.name, path, 'Calendar style');
        default:
          break;
      }
      if (t == ElementType.swipeUpUnlock || t.isUnlockControl) {
        lane('unlockSkins', e.unlockSkin.name, path, 'Unlock skin');
      }
      if (t == ElementType.swipeUpUnlock) hasSwipeUp = true;
      if (t.isUnlockControl) {
        if (unlockExtra.contains(t.name)) {
          extras++;
        } else {
          warn(
            'lane.unlock_type',
            path,
            '${t.name} is not an unlock control for $user.',
            unlockExtra.isEmpty
                ? 'Use swipeUpUnlock only.'
                : 'Use swipeUpUnlock, with at most one of: '
                      '${unlockExtra.join(', ')}.',
          );
        }
      }
      if (t.isIcon) icons.add(i);
      if (t.isClock) {
        if (e.isWallpaperGlass) glass = true;
        final texture = e.surfaceTexture;
        if (texture.isNotEmpty && texture != 'none') {
          textured = true;
          if (!textures.contains(texture)) {
            warn(
              'lane.clock_texture',
              path,
              'Clock texture "$texture" is not in $user\'s lane.',
              textures.isEmpty
                  ? '$user has no clock texture; use plain digits.'
                  : 'Use one of: ${textures.join(', ')}.',
            );
          }
        }
        if (e.clockMaterial != ClockMaterial.none &&
            !materials.contains(e.clockMaterial.name)) {
          warn(
            'lane.clock_material',
            path,
            'Clock material "${e.clockMaterial.name}" is not in $user\'s lane.',
            materials.isEmpty
                ? 'Only abhishek uses material clocks.'
                : 'Use one of: ${materials.join(', ')}.',
          );
        }
      }
      final family = e.font.trim();
      if ((t.isClock || t.isText) && family.isNotEmpty && family != 'Roboto') {
        final fonts = this.fonts;
        if (fonts != null) {
          if (fonts.broken.contains(FontAssignment._key(family))) {
            warn(
              'lane.font_broken',
              path,
              'Font "$family" renders badly or lacks digits.',
              'Pick another font from $user\'s lane.',
            );
          } else if (!fonts.owns(user, family)) {
            final owner = fonts.ownerOf(family);
            warn(
              'lane.font',
              path,
              owner == null
                  ? 'Font "$family" is not assigned to any profile.'
                  : 'Font "$family" belongs to $owner, not $user.',
              'Use a font from rules/font-sheets/assignment.json for $user.',
            );
          }
        }
      }
    }
    if (!hasSwipeUp) {
      warn(
        'lane.unlock_swipe_up',
        '/lockscreen/elements',
        'There is no swipeUpUnlock; every theme needs it.',
        'Add swipeUpUnlock, with a skin from the profile.',
      );
    }
    if (extras > 1) {
      warn(
        'lane.unlock_extra',
        '/lockscreen/elements',
        'More than one extra unlock control beside swipe-up.',
        'Keep swipeUpUnlock and at most one of: ${unlockExtra.join(', ')}.',
      );
    }
    if (glass && !this.glass) {
      warn(
        'lane.clock_glass',
        '/lockscreen/elements',
        'Frosted glass digits are not in $user\'s lane.',
        'Use solid or two-tone digits, or the profile\'s own effect.',
      );
    }
    if (glass && textured) {
      warn(
        'lane.clock_effects',
        '/lockscreen/elements',
        'Glass and a clock texture are both on.',
        'One effect per theme: texture or glass, not both.',
      );
    }

    if (icons.length > shortcutsMax) {
      warn(
        'lane.shortcut_count',
        '/lockscreen/elements/${icons.first}',
        '$user uses at most $shortcutsMax corner icon(s); this has '
            '${icons.length}.',
        setPreferred
            ? 'Use a shortcutSet from $user\'s own styles instead.'
            : 'Remove the extra icons; see the profile guide.',
      );
    } else {
      for (final i in icons) {
        final t = els[i].type.name;
        if (!shortcutsAllowed.contains(t)) {
          warn(
            'lane.shortcut_type',
            '/lockscreen/elements/$i',
            '$t is not one of $user\'s corner icons.',
            'Use: ${shortcutsAllowed.join(', ')}.',
          );
        }
      }
    }

    final ic = spec.icons;
    if (iconPacks.isNotEmpty && !iconPacks.contains(ic.pack)) {
      warn(
        'lane.icon_pack',
        '/icons/pack',
        'Icon pack "${ic.pack}" is not $user\'s.',
        'Use ${iconPacks.join(' or ')}, $user\'s own vector icons.',
      );
    }
    lane('iconShapes', ic.shape.name, '/icons/shape', 'Icon shape');
    lane(
      'iconEffects',
      ic.effect.type.name,
      '/icons/effect/type',
      'Icon effect',
      allowNone: true,
    );
    lane(
      'iconTextures',
      ic.texture.type.name,
      '/icons/texture/type',
      'Icon texture',
      allowNone: true,
    );
    return issues;
  }
}
