import 'package:theme_core/theme_core.dart';

typedef IconLook = ({IconShape shape, IconEffect effect, IconTexture texture});

// Suraj's normal icons: every shape once, effects and textures spread across them.
const List<IconLook> kSurajIconLooks = [
  (
    shape: IconShape.squircle,
    effect: IconEffect.neon,
    texture: IconTexture.grid,
  ),
  (
    shape: IconShape.circle,
    effect: IconEffect.glass,
    texture: IconTexture.none,
  ),
  (
    shape: IconShape.square,
    effect: IconEffect.bevel,
    texture: IconTexture.paper,
  ),
  (
    shape: IconShape.cookie4,
    effect: IconEffect.gloss,
    texture: IconTexture.dots,
  ),
  (
    shape: IconShape.cookie7,
    effect: IconEffect.clay,
    texture: IconTexture.grain,
  ),
  (
    shape: IconShape.scallop,
    effect: IconEffect.holographic,
    texture: IconTexture.glitter,
  ),
  (
    shape: IconShape.clover,
    effect: IconEffect.chrome,
    texture: IconTexture.brushedMetal,
  ),
  (
    shape: IconShape.flower,
    effect: IconEffect.softUi,
    texture: IconTexture.linen,
  ),
  (shape: IconShape.sunny, effect: IconEffect.gold, texture: IconTexture.wood),
  (
    shape: IconShape.burst,
    effect: IconEffect.spotlight,
    texture: IconTexture.halftone,
  ),
  (
    shape: IconShape.arch,
    effect: IconEffect.glass,
    texture: IconTexture.marble,
  ),
  (
    shape: IconShape.pill,
    effect: IconEffect.aurora,
    texture: IconTexture.stripes,
  ),
  (
    shape: IconShape.hexagon,
    effect: IconEffect.chrome,
    texture: IconTexture.carbonFiber,
  ),
  (
    shape: IconShape.pentagon,
    effect: IconEffect.neon,
    texture: IconTexture.waves,
  ),
  (
    shape: IconShape.diamond,
    effect: IconEffect.holographic,
    texture: IconTexture.terrazzo,
  ),
  (
    shape: IconShape.leaf,
    effect: IconEffect.clay,
    texture: IconTexture.topographic,
  ),
  (
    shape: IconShape.heart,
    effect: IconEffect.gloss,
    texture: IconTexture.concrete,
  ),
  (
    shape: IconShape.shield,
    effect: IconEffect.bevel,
    texture: IconTexture.leather,
  ),
  (
    shape: IconShape.blob,
    effect: IconEffect.liquidGlass,
    texture: IconTexture.none,
  ),
];
