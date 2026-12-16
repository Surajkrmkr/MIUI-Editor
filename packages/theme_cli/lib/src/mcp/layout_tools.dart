import 'dart:convert';

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

import '../layout_recipe.dart';
import '../wallpaper_analysis.dart';
import 'library_tools.dart' show wallpaperFile;
import 'mcp_server.dart';
import 'tool_args.dart';
import 'tool_context.dart';
import 'widget_tools.dart' show requireUser, userProp;

const _wallpaperProps = {
  'folder': {'type': 'string', 'description': 'Wallpaper folder, e.g. 2.'},
  'name': {
    'type': 'string',
    'description':
        'File name from list_wallpapers; the extension may be left out.',
  },
  'path': {'type': 'string', 'description': 'Or an image file path.'},
};

List<LayoutRecipe> _recipes(ThemeToolContext ctx, String user) {
  final dir = ctx.rulesDir;
  if (dir == null) {
    throw const ToolException('There is no rules folder, so no layouts.');
  }
  return [
    for (final r in loadRecipes(dir))
      if (r.allows(user)) r,
  ];
}

const _bands = ['top', 'middle', 'bottom'];

/// How well [r] fits a wallpaper whose calmest third is [calm] and whose
/// subject is on [subject] (left, right, centre or none), with reasons.
({int score, List<String> why}) _fit(
  LayoutRecipe r,
  String? calm,
  String? subject,
) {
  var score = 0;
  final why = <String>[];
  if (calm != null) {
    final gap = (_bands.indexOf(r.band) - _bands.indexOf(calm)).abs();
    if (gap == 0) {
      score += 3;
      why.add('clock in the calm $calm third');
    } else if (gap == 1) {
      score += 1;
    } else {
      score -= 2;
      why.add('clock far from the calm $calm third');
    }
  }
  if (subject != null && subject != 'none') {
    if (subject == 'centre') {
      score += r.side == 'centre' ? -1 : 2;
      why.add(
        r.side == 'centre'
            ? 'digits would sit on a central subject'
            : 'digits leave the centre to the subject',
      );
    } else if (r.side == subject) {
      score -= 2;
      why.add('digits lean to the side of the subject');
    } else if (r.side == 'centre') {
      score += 1;
    } else {
      score += 2;
      why.add('digits lean away from the subject');
    }
  }
  return (score: score, why: why);
}

/// Tools that place the clock and date from a recipe, and read a wallpaper's
/// calm bands so the recipe can be chosen to fit it.
List<McpTool> layoutTools(ThemeToolContext ctx) => [
  McpTool(
    name: 'analyze_wallpaper',
    description:
        'Reads where a wallpaper is calm or busy: the busyness of its top, '
        'middle and bottom third, which side is busier (likely the subject) '
        'and the calmest third for the clock. With assets_dir of a theme '
        'that has a depth cutout it also gives the subject\'s box. Use it '
        'before choosing a layout; judge the picture yourself as well.',
    inputSchema: const {
      'type': 'object',
      'properties': {
        ..._wallpaperProps,
        'assets_dir': {
          'type': 'string',
          'description':
              'The theme\'s assetsDir, to read depth/depthLayer.png.',
        },
      },
    },
    readOnly: true,
    handler: (args, progress) async {
      final file = wallpaperFile(args, ctx);
      final image = img.decodeImage(file.readAsBytesSync());
      if (image == null) throw ToolException('${file.path} is not an image.');
      final assets = argPath(args, 'assets_dir', ctx);
      final cutout = assets == null
          ? null
          : subjectBoxOfPath(p.join(assets, 'depth', 'depthLayer.png'));
      return ToolResult(
        jsonEncode({
          'path': file.path,
          ...analyzeLayout(image).toJson(),
          'subject_box': ?cutout?.toJson(),
        }),
      );
    },
  ),
  McpTool(
    name: 'list_layouts',
    description:
        'Lists the clock and date layouts a user may use, each with its '
        'parameters. Give a wallpaper (or calm_band and subject_side) to '
        'rank them by how well they fit it; give avoid with the layouts of '
        'the last themes so a neighbouring theme does not repeat one. '
        'Read one with apply_layout.',
    inputSchema: {
      'type': 'object',
      'properties': {
        'user': userProp,
        ..._wallpaperProps,
        'calm_band': {
          'type': 'string',
          'enum': _bands,
          'description': 'The calmest third, if you judged it yourself.',
        },
        'subject_side': {
          'type': 'string',
          'enum': ['left', 'right', 'centre', 'none'],
          'description': 'Where the subject is, if you judged it yourself.',
        },
        'avoid': {
          'type': 'array',
          'items': {'type': 'string'},
          'description': 'Layout ids used by the last themes.',
        },
      },
      'required': ['user'],
    },
    readOnly: true,
    handler: (args, progress) async {
      final user = requireUser(args);
      var calm = args['calm_band'] as String?;
      var subject = args['subject_side'] as String?;
      Map<String, Object?>? analysis;
      if (args['path'] != null || args['name'] != null) {
        final image = img.decodeImage(
          wallpaperFile(args, ctx).readAsBytesSync(),
        );
        if (image != null) {
          final a = analyzeLayout(image);
          analysis = a.toJson();
          calm ??= a.calmBand;
          subject ??= a.busySide;
        }
      }
      final avoid = argStringList(args, 'avoid') ?? const [];
      final ranked =
          [
            for (final r in _recipes(ctx, user))
              (
                recipe: r,
                fit: _fit(r, calm, subject),
                used: avoid.contains(r.id),
              ),
          ]..sort((a, b) {
            final sa = a.fit.score - (a.used ? 5 : 0);
            final sb = b.fit.score - (b.used ? 5 : 0);
            return sb != sa
                ? sb.compareTo(sa)
                : a.recipe.id.compareTo(b.recipe.id);
          });
      return ToolResult(
        jsonEncode({
          'user': user,
          if (analysis != null) 'wallpaper': analysis,
          'ranked_for': {'calm_band': calm, 'subject_side': subject},
          'layouts': [
            for (final e in ranked)
              {
                ...e.recipe.describe(),
                if (calm != null || subject != null) 'fit': e.fit.score,
                if (e.fit.why.isNotEmpty) 'why': e.fit.why,
                if (e.used) 'recently_used': true,
              },
          ],
        }),
      );
    },
  ),
  McpTool(
    name: 'apply_layout',
    description:
        'Builds the clock and date elements of a layout, positioned by its '
        'formulas for the sizes you give. Add the elements to '
        'lockscreen.elements, then set fonts and colours from the user\'s '
        'lane, preview_lockscreen and nudge. anchors say where a widget '
        'block can lock onto the digits (their left and right edges, the '
        'centre, and rows below and above). Digit height is about 17 units '
        'per 1.0 of scale.',
    inputSchema: {
      'type': 'object',
      'properties': {
        'user': userProp,
        'layout': {'type': 'string', 'description': 'An id from list_layouts.'},
        'params': {
          'type': 'object',
          'description': 'Parameter values to change, e.g. {"scale": 3.4}.',
        },
      },
      'required': ['user', 'layout'],
    },
    readOnly: true,
    handler: (args, progress) async {
      final user = requireUser(args);
      final id = args['layout'];
      final recipe = _recipes(ctx, user).where((r) => r.id == id).firstOrNull;
      if (recipe == null) {
        throw ToolException('No layout "$id" for $user. See list_layouts.');
      }
      final given = args['params'];
      final overrides = <String, num>{};
      if (given is Map) {
        for (final e in given.entries) {
          final v = e.value;
          if (v is! num) {
            throw ToolException('Parameter "${e.key}" must be a number.');
          }
          overrides['${e.key}'] = v;
        }
      }
      final BuiltLayout built;
      try {
        built = recipe.build(overrides);
      } on FormatException catch (e) {
        throw ToolException(e.message);
      }
      return ToolResult(
        jsonEncode({
          'layout': recipe.id,
          'params': built.params,
          'elements': built.elements,
          'anchors': built.anchors,
          if (built.notes.isNotEmpty) 'notes': built.notes,
          'next':
              'Add these elements, set fonts and colours from $user\'s lane, '
              'then preview_lockscreen. Check hour and minute do not touch '
              'at 00:00 and 12:48, and nudge dx or dy by what you see.',
        }),
      );
    },
  ),
];
