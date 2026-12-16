import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:theme_core/theme_core.dart';

import '../depth.dart';
import '../wallpaper_analysis.dart';
import 'mcp_server.dart';
import 'tool_args.dart';
import 'tool_context.dart';
import 'widget_tools.dart' show requireUser, userProp;

const _imageExtensions = {'.jpg', '.jpeg', '.png', '.webp'};

/// Tools that look things up in the designer's folders: wallpapers, fonts and
/// the preset lockscreens that serve as references.
List<McpTool> libraryTools(ThemeToolContext ctx) => [
  McpTool(
    name: 'list_fonts',
    description:
        'Lists the font families the designer has files for (THEME_FONTS_DIR '
        'and fonts_dirs). Put a family in an element\'s font exactly as '
        'listed, e.g. "font": "GoBold"; the build finds its file, so the spec '
        'needs no fonts entry. used_by_presets counts saved presets that '
        'already use it: prefer fonts few presets use, and give the clock, '
        'the date and the other texts a deliberate pairing instead of one '
        'font everywhere. Roboto and RobotoCondensed are built in.',
    inputSchema: const {
      'type': 'object',
      'properties': {
        'fonts_dirs': {
          'type': 'array',
          'items': {'type': 'string'},
          'description': 'Extra font folders to list.',
        },
      },
    },
    readOnly: true,
    handler: (args, progress) async {
      final dirs = argFontsDirs(args, ctx);
      final usage = _presetFontUsage(ctx);
      final fonts =
          [
            for (final f in listFontFamilies(dirs))
              {
                'family': f.family,
                'file': p.basename(f.path),
                'used_by_presets': usage[_fontKey(f.family)] ?? 0,
              },
          ]..sort(
            (a, b) => (a['used_by_presets']! as int).compareTo(
              b['used_by_presets']! as int,
            ),
          );
      return ToolResult(
        jsonEncode({
          'dirs': dirs,
          'built_in': const ['Roboto', 'RobotoCondensed'],
          'fonts': fonts,
          if (fonts.isEmpty)
            'hint':
                'No font files found. Call set_fonts_dir with the folder that '
                'holds the .ttf/.otf files (sub-folders are searched), or '
                'set THEME_FONTS_DIR, or pass fonts_dirs.',
        }),
      );
    },
  ),
  McpTool(
    name: 'set_fonts_dir',
    description:
        'Saves the folder that holds the designer\'s font files (.ttf and '
        '.otf, sub-folders included) so list_fonts, validate_spec and '
        'build_theme find them from now on, in every session. The editor\'s '
        'font picker saves the same folder when a local folder is chosen.',
    inputSchema: const {
      'type': 'object',
      'properties': {
        'folder': {
          'type': 'string',
          'description': 'Absolute path of the font folder.',
        },
      },
      'required': ['folder'],
    },
    handler: (args, progress) async {
      final folder = args['folder'];
      if (folder is! String || folder.trim().isEmpty) {
        throw const ToolException('folder must be the path of a folder.');
      }
      if (!saveFontsDir(p.normalize(p.absolute(ctx.cwd.path, folder.trim())))) {
        throw ToolException('Could not save $folder: it is not a folder.');
      }
      final dirs = argFontsDirs(const {}, ctx);
      return ToolResult(
        jsonEncode({
          'saved':
              dirs.first ==
              p.normalize(p.absolute(ctx.cwd.path, folder.trim())),
          'dirs': dirs,
          'families': listFontFamilies(dirs).length,
        }),
      );
    },
  ),
  McpTool(
    name: 'list_wallpapers',
    description:
        'Lists the wallpapers in Wall/<folder>. Without folder it lists the '
        'folders and how many wallpapers each holds. A wallpaper\'s name '
        'without its extension is the theme name the desktop editor uses.',
    inputSchema: const {
      'type': 'object',
      'properties': {
        'folder': {
          'type': 'string',
          'description': 'Wallpaper folder, e.g. 2.',
        },
      },
    },
    readOnly: true,
    handler: (args, progress) async {
      final root = requireRoot(ctx);
      final folder = argId(args, 'folder');
      if (folder == null) {
        final dir = Directory(root.wallDir);
        if (!dir.existsSync()) {
          throw ToolException('No wallpaper folder at ${root.wallDir}.');
        }
        final folders =
            [
              for (final d in dir.listSync().whereType<Directory>())
                {
                  'folder': p.basename(d.path),
                  'wallpapers': _wallpapers(d).length,
                },
            ]..sort(
              (a, b) =>
                  _natural(a['folder']! as String, b['folder']! as String),
            );
        return ToolResult(
          jsonEncode({'root': root.wallDir, 'folders': folders}),
        );
      }
      final dir = Directory(root.wallFolder(folder));
      if (!dir.existsSync()) {
        throw ToolException(
          'No wallpaper folder $folder (looked in ${dir.path}).',
        );
      }
      return ToolResult(
        jsonEncode({
          'folder': folder,
          'dir': dir.path,
          'wallpapers': [
            for (final f in _wallpapers(dir))
              {
                'name': p.basename(f.path),
                'theme_name': p.basenameWithoutExtension(f.path),
                'path': f.path,
                'bytes': f.lengthSync(),
              },
          ],
        }),
      );
    },
  ),
  McpTool(
    name: 'view_wallpaper',
    description:
        'Shows a wallpaper (scaled down) and tells its dominant colors and '
        'whether it is dark or light, so text and icon colors can be chosen '
        'to match and stay legible. Give folder and name, or a path.',
    inputSchema: const {
      'type': 'object',
      'properties': {
        'folder': {
          'type': 'string',
          'description': 'Wallpaper folder, e.g. 2.',
        },
        'name': {
          'type': 'string',
          'description':
              'File name from list_wallpapers; the extension may '
              'be left out.',
        },
        'path': {'type': 'string', 'description': 'Or an image file path.'},
        'max_width': {
          'type': 'integer',
          'minimum': 64,
          'maximum': 1080,
          'description': 'Width of the returned image. Default 540.',
        },
      },
    },
    readOnly: true,
    handler: (args, progress) async {
      final width = argInt(args, 'max_width') ?? 540;
      if (width < 64 || width > 1080) {
        throw const ToolException('max_width must be from 64 to 1080.');
      }
      final file = wallpaperFile(args, ctx);
      final image = img.decodeImage(file.readAsBytesSync());
      if (image == null) throw ToolException('${file.path} is not an image.');

      final shown = image.width > width
          ? img.copyResize(
              image,
              width: width,
              interpolation: img.Interpolation.average,
            )
          : image;
      final palette = _palette(image);
      return ToolResult(
        jsonEncode({
          'path': file.path,
          'width': image.width,
          'height': image.height,
          'palette': palette.colors,
          'average_luminance': double.parse(
            palette.luminance.toStringAsFixed(2),
          ),
          'tone': palette.luminance < .35
              ? 'dark'
              : palette.luminance > .65
              ? 'light'
              : 'mid',
        }),
        images: [
          ToolImage(
            Uint8List.fromList(img.encodeJpg(shown, quality: 85)),
            mimeType: 'image/jpeg',
          ),
        ],
      );
    },
  ),
  McpTool(
    name: 'make_depth',
    description:
        'Cuts the foreground subject out of a wallpaper for a depthLayer '
        '(the subject then sits in front of the clock digits). Writes '
        '<assets_dir>/depth/depthLayer.png and returns a picture of the '
        'cutout over magenta: LOOK at it. Use depth only when the edge is '
        'clean and the subject overlaps the digits; if the subject covers '
        'under 4% or over 70% of the picture, or the edge is ragged, skip '
        'it. Then add {"type":"depthLayer","width":1440,"height":3200,'
        '"path":"","isLocked":true} after the clocks and set the '
        'lockscreen assetsDir to <assets_dir>. First use needs '
        'packages/theme_cli/tool/setup_depth.sh run once.',
    inputSchema: const {
      'type': 'object',
      'properties': {
        'folder': {
          'type': 'string',
          'description': 'Wallpaper folder, e.g. 2.',
        },
        'name': {
          'type': 'string',
          'description': 'Wallpaper name from list_wallpapers.',
        },
        'path': {'type': 'string', 'description': 'Or an image file path.'},
        'assets_dir': {
          'type': 'string',
          'description':
              'The theme\'s lockscreen assetsDir (a copy of the base '
              'lockscreen assets); depth/depthLayer.png is written inside.',
        },
      },
      'required': ['assets_dir'],
    },
    handler: (args, progress) async {
      final file = wallpaperFile(args, ctx);
      final assets = argPath(args, 'assets_dir', ctx, required: true)!;
      final out = p.join(assets, 'depth', 'depthLayer.png');
      final preview = p.join(
        Directory.systemTemp.path,
        'depth-check-${p.basenameWithoutExtension(file.path)}.png',
      );
      try {
        final r = await DepthRunner(
          rootPath: ctx.root?.path,
          projectPath: ctx.project,
        ).cut(file.path, out, preview: preview);
        final info = r.toJson();
        final verdict = r.coverage < .04
            ? 'Subject too small: skip depth.'
            : r.coverage > .70
            ? 'Subject fills the picture: skip depth.'
            : 'Judge the edge in the picture before using it.';
        return ToolResult(
          jsonEncode({
            ...info,
            'verdict': verdict,
            'subject_box': ?subjectBoxOfPath(out)?.toJson(),
          }),
          images: [
            ToolImage(File(preview).readAsBytesSync(), mimeType: 'image/png'),
          ],
        );
      } on DepthException catch (e) {
        throw ToolException(e.message);
      }
    },
  ),
  McpTool(
    name: 'list_presets',
    description:
        'Lists saved presets, with their visible lockscreen element types. '
        'Presets may include a complete theme spec. Use only when the '
        'designer asks for a preset by name; design references come from '
        'list_references.',
    inputSchema: const {
      'type': 'object',
      'properties': {
        'query': {
          'type': 'string',
          'description': 'Only presets whose name contains this text.',
        },
        'min_elements': {
          'type': 'integer',
          'minimum': 0,
          'description':
              'Only presets with at least this many visible elements. Rich '
              'lockscreens have 6 or more.',
        },
        'sort': {
          'type': 'string',
          'enum': ['name', 'elements'],
          'description':
              'name (default), or elements to list the richest presets first.',
        },
        'limit': {
          'type': 'integer',
          'minimum': 1,
          'maximum': 300,
          'description': 'How many to return. Default 50.',
        },
      },
    },
    readOnly: true,
    handler: (args, progress) async {
      final root = requireRoot(ctx);
      final query = (args['query'] as String? ?? '').toLowerCase();
      final limit = argInt(args, 'limit') ?? 50;
      if (limit < 1 || limit > 300) {
        throw const ToolException('limit must be from 1 to 300.');
      }
      final minElements = argInt(args, 'min_elements') ?? 0;
      final sort = args['sort'] as String? ?? 'name';
      if (sort != 'name' && sort != 'elements') {
        throw const ToolException('sort must be name or elements.');
      }
      final dir = Directory(root.presetsDir);
      if (!dir.existsSync()) {
        throw ToolException('No preset folder at ${root.presetsDir}.');
      }
      final all =
          <({Directory dir, List<Map<String, dynamic>> elements})>[
              for (final d in dir.listSync().whereType<Directory>())
                if (p.basename(d.path).toLowerCase().contains(query) &&
                    File(p.join(d.path, 'preset.json')).existsSync())
                  (dir: d, elements: _presetElements(d)),
            ].where((e) => visibleCount(e.elements) >= minElements).toList()
            ..sort((a, b) {
              if (sort == 'elements') {
                final by = visibleCount(
                  b.elements,
                ).compareTo(visibleCount(a.elements));
                if (by != 0) return by;
              }
              return p.basename(a.dir.path).compareTo(p.basename(b.dir.path));
            });
      return ToolResult(
        jsonEncode({
          'total': all.length,
          'presets': [
            for (final e in all.take(limit))
              {
                'name': p.basename(e.dir.path),
                'visible_elements': visibleCount(e.elements),
                'elements': e.elements
                    .map((x) => '${x['type']}')
                    .toSet()
                    .toList(),
                'has_preview': File(
                  p.join(e.dir.path, 'preview.png'),
                ).existsSync(),
              },
          ],
        }),
      );
    },
  ),
  McpTool(
    name: 'get_preset',
    description:
        'Reads a preset, including its complete theme spec when available, '
        'lockscreen elements and preview. Adapt its wallpaper, icons, '
        'lockscreen and system-UI style to the requested theme. Fonts it '
        'lists need font files. Use only when the designer asks for a preset '
        'by name; design references come from get_reference.',
    inputSchema: const {
      'type': 'object',
      'properties': {
        'name': {'type': 'string', 'description': 'From list_presets.'},
        'image': {
          'type': 'boolean',
          'description': 'Return the preview image. Default true.',
        },
      },
      'required': ['name'],
    },
    readOnly: true,
    handler: (args, progress) async {
      final root = requireRoot(ctx);
      final name = args['name'];
      if (name is! String ||
          name.isEmpty ||
          name != p.basename(name) ||
          name == '..') {
        throw const ToolException(
          'name must be a preset name from list_presets.',
        );
      }
      final dir = Directory(p.join(root.presetsDir, name));
      if (!File(p.join(dir.path, 'preset.json')).existsSync()) {
        throw ToolException('No preset called "$name".');
      }
      final presetJson = jsonDecode(
        File(p.join(dir.path, 'preset.json')).readAsStringSync(),
      );
      final fullSpec =
          presetJson is Map && ThemeSpec.parse(presetJson).spec != null
          ? presetJson
          : null;
      final elements = _presetElements(dir);
      final unreadable = readyElements(elements, dir.path);
      final fonts = {
        for (final e in elements)
          if (e['font'] is String &&
              FontRef.parse(e['font'] as String).needsFile)
            e['font'] as String,
      }.toList();

      final preview = File(p.join(dir.path, 'preview.png'));
      final images = <ToolImage>[
        if ((argBool(args, 'image') ?? true) && preview.existsSync())
          ?scaledPicture(preview, 360),
      ];
      return ToolResult(
        jsonEncode({
          'name': name,
          if (fullSpec != null) 'spec': fullSpec,
          if (unreadable > 0)
            'note':
                '$unreadable alignment values in this preset were unreadable '
                'and are set to Alignment.center, as the editor does.',
          if (fonts.isNotEmpty) 'fonts_needed': fonts,
          'elements': elements,
        }),
        images: images,
      );
    },
  ),
  McpTool(
    name: 'get_rules',
    description:
        'The designer\'s rules for themes. Call it with the user before '
        'designing and follow it; validate_spec checks only the lane data. '
        'With user it returns the core rules, then that user\'s guide and '
        'lessons. kind picks one part: core, guide, lessons, craft '
        '(shared technique) or lanes (the checked data as JSON).',
    inputSchema: const {
      'type': 'object',
      'properties': {
        'user': userProp,
        'kind': {
          'type': 'string',
          'enum': ['core', 'guide', 'lessons', 'craft', 'lanes'],
          'description':
              'Only this part. Default: core plus guide and lessons.',
        },
        'section': {
          'type': 'string',
          'description': 'Only the rules under this heading, e.g. Icons.',
        },
      },
    },
    readOnly: true,
    handler: (args, progress) async {
      final core = File(ctx.rulesFile ?? requireRoot(ctx).rulesFile);
      if (!core.existsSync()) {
        return ToolResult('There are no rules; ${core.path} does not exist.');
      }
      final dir = p.dirname(core.path);
      String read(String relative) {
        final f = File(p.join(dir, relative));
        return f.existsSync() ? f.readAsStringSync() : '';
      }

      final kind = args['kind'] as String?;
      final user = args['user'] == null ? null : requireUser(args);
      if (kind != null &&
          !const {'core', 'craft'}.contains(kind) &&
          user == null) {
        throw ToolException('kind "$kind" needs a user.');
      }
      final parts = <String>[];
      switch (kind) {
        case 'core':
          parts.add(read('Rules.md'));
        case 'craft':
          parts.add(read(p.join('rules', 'craft.md')));
        case 'guide':
          parts.add(read(p.join('profiles', user!, 'guide.md')));
        case 'lessons':
          parts.add(read(p.join('profiles', user!, 'lessons.md')));
        case 'lanes':
          final pack = ctx.profilePack(user!);
          if (pack == null) throw ToolException('$user has no profile.json.');
          return ToolResult(jsonEncode(pack.toJson()));
        default:
          parts.add(read('Rules.md'));
          if (user != null) {
            final pack = ctx.profilePack(user);
            parts.add(read(p.join('profiles', user, 'guide.md')));
            parts.add(read(p.join('profiles', user, 'lessons.md')));
            if (pack != null && pack.provisional) {
              parts.add(
                '$user\'s rules are provisional: ask the designer to confirm '
                'fonts, widget lanes and shortcuts before building a batch.',
              );
            }
          }
      }
      final text = parts.where((s) => s.trim().isNotEmpty).join('\n\n---\n\n');
      if (text.isEmpty) {
        return ToolResult(
          'Nothing found for ${user ?? 'core'} / ${kind ?? 'all'}.',
        );
      }
      final section = (args['section'] as String? ?? '').trim().toLowerCase();
      if (section.isEmpty) return ToolResult(text);
      final picked = _rulesSection(text, section);
      if (picked == null) {
        throw ToolException('No heading "$section" in the rules.');
      }
      return ToolResult(picked);
    },
  ),
];

/// The lines under the Markdown heading named [heading], up to the next
/// heading of the same or a higher level; null when there is none.
String? _rulesSection(String text, String heading) {
  final lines = text.split('\n');
  final level = RegExp(r'^(#+)\s*(.*?)\s*$');
  int? depth;
  final out = <String>[];
  for (final line in lines) {
    final m = level.firstMatch(line);
    if (depth == null) {
      if (m != null && m[2]!.toLowerCase() == heading) {
        depth = m[1]!.length;
        out.add(line);
      }
    } else if (m != null && m[1]!.length <= depth) {
      break;
    } else {
      out.add(line);
    }
  }
  return depth == null ? null : out.join('\n').trim();
}

List<File> _wallpapers(Directory dir) =>
    dir
        .listSync()
        .whereType<File>()
        .where(
          (f) => _imageExtensions.contains(p.extension(f.path).toLowerCase()),
        )
        .toList()
      ..sort((a, b) => _natural(p.basename(a.path), p.basename(b.path)));

File wallpaperFile(Map<String, dynamic> args, ThemeToolContext ctx) {
  final path = argPath(args, 'path', ctx);
  if (path != null) {
    final f = File(path);
    if (!f.existsSync()) throw ToolException('No such file: $path');
    return f;
  }
  final root = requireRoot(ctx);
  final folder = argId(args, 'folder');
  final name = args['name'];
  if (folder == null ||
      name is! String ||
      name.isEmpty ||
      name != p.basename(name)) {
    throw const ToolException('Give folder and name, or a path.');
  }
  final dir = Directory(root.wallFolder(folder));
  final match = _wallpapers(dir)
      .where(
        (f) =>
            p.basename(f.path) == name ||
            p.basenameWithoutExtension(f.path) == name,
      )
      .firstOrNull;
  if (match == null) {
    throw ToolException(
      'No wallpaper "$name" in ${dir.path}; see list_wallpapers.',
    );
  }
  return match;
}

/// Makes preset elements fit for a spec: old unreadable alignments become the
/// center, as the editor reads them, and images stored beside the preset get
/// absolute paths. Returns how many alignments were unreadable.
int readyElements(List<Map<String, dynamic>> elements, String dir) {
  var unreadable = 0;
  for (final e in elements) {
    for (final key in LockscreenSpec.alignKeys) {
      final v = e[key];
      if (v != null && Alignment2.tryParse(v) == null) {
        e[key] = 'Alignment.center';
        unreadable++;
      }
    }
    for (final key in ['unlockIconPath', 'unlockTargetPath']) {
      final v = e[key];
      if (v is String && v.isNotEmpty && !p.isAbsolute(v)) {
        e[key] = p.join(dir, v);
      }
    }
  }
  return unreadable;
}

/// [file] as a JPEG at most [width] wide; null when it isn't an image.
ToolImage? scaledPicture(File file, int width) {
  final decoded = img.decodeImage(file.readAsBytesSync());
  if (decoded == null) return null;
  final small = decoded.width > width
      ? img.copyResize(
          decoded,
          width: width,
          interpolation: img.Interpolation.average,
        )
      : decoded;
  return ToolImage(
    Uint8List.fromList(img.encodeJpg(small, quality: 85)),
    mimeType: 'image/jpeg',
  );
}

List<Map<String, dynamic>> _presetElements(Directory dir) {
  try {
    final json = jsonDecode(
      File(p.join(dir.path, 'preset.json')).readAsStringSync(),
    );
    final lockscreen = json is Map ? json['lockscreen'] : null;
    final elements = json is List
        ? json
        : lockscreen is Map
        ? lockscreen['elements']
        : null;
    return [
      if (elements is List)
        for (final e in elements)
          if (e is Map) Map<String, dynamic>.from(e),
    ];
  } on Object {
    return [];
  }
}

/// How many of preset [elements] are shown.
int visibleCount(List<Map<String, dynamic>> elements) =>
    elements.where((e) => e['isVisible'] != false).length;

String _fontKey(String family) =>
    family.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');

/// Font family key -> number of saved presets whose lockscreen uses it.
Map<String, int> _presetFontUsage(ThemeToolContext ctx) {
  final dir = Directory(ctx.root?.presetsDir ?? '');
  if (ctx.root == null || !dir.existsSync()) return const {};
  final counts = <String, int>{};
  for (final preset in dir.listSync().whereType<Directory>()) {
    final families = {
      for (final e in _presetElements(preset))
        if (e['font'] is String) _fontKey(FontRef.parse(e['font']).family),
    };
    for (final f in families) {
      counts[f] = (counts[f] ?? 0) + 1;
    }
  }
  return counts;
}

/// Orders "2" before "10" and "a2" before "a10".
int _natural(String a, String b) {
  final x = int.tryParse(a), y = int.tryParse(b);
  if (x != null && y != null) return x.compareTo(y);
  return a.toLowerCase().compareTo(b.toLowerCase());
}

class _Palette {
  _Palette(this.colors, this.luminance);

  final List<Map<String, Object>> colors;
  final double luminance;
}

/// The few colors that cover the most of the picture, and its brightness.
_Palette _palette(img.Image source) {
  final small = source.width > 64
      ? img.copyResize(
          source,
          width: 64,
          interpolation: img.Interpolation.average,
        )
      : source;
  final buckets = <int, List<num>>{}; // key -> [count, sumR, sumG, sumB]
  var luma = 0.0;
  for (final px in small) {
    final r = px.r.toInt(), g = px.g.toInt(), b = px.b.toInt();
    luma += .2126 * r + .7152 * g + .0722 * b;
    final b4 = buckets.putIfAbsent(
      (r >> 4) << 8 | (g >> 4) << 4 | (b >> 4),
      () => [0, 0, 0, 0],
    );
    b4[0]++;
    b4[1] += r;
    b4[2] += g;
    b4[3] += b;
  }
  final total = small.width * small.height;

  final picks = <List<num>>[]; // [count, r, g, b]
  final sorted = buckets.values.toList()..sort((a, b) => b[0].compareTo(a[0]));
  for (final b in sorted) {
    final r = b[1] / b[0], g = b[2] / b[0], bl = b[3] / b[0];
    List<num>? near;
    for (final pick in picks) {
      final d =
          (pick[1] - r).abs() + (pick[2] - g).abs() + (pick[3] - bl).abs();
      if (d < 90) {
        near = pick;
        break;
      }
    }
    if (near != null) {
      near[0] += b[0];
    } else if (picks.length < 6) {
      picks.add([b[0], r, g, bl]);
    }
  }
  picks.sort((a, b) => b[0].compareTo(a[0]));
  String hex(num v) =>
      v.round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
  return _Palette([
    for (final c in picks)
      {
        'color': '#${hex(c[1])}${hex(c[2])}${hex(c[3])}'.toUpperCase(),
        'share': double.parse((c[0] / total).toStringAsFixed(2)),
      },
  ], luma / total / 255);
}
