import '../lockscreen/element_enums.dart';

/// Which profile owns each look of the widgets whose style is a spec value:
/// gauges, day strips, tickers, calendars and unlock skins. A look belongs to
/// exactly one profile; a profile uses and is offered only its own.
const styleLanes = <String, Map<String, List<String>>>{
  'gauges': {
    'suraj': [
      'openArc',
      'fullRing',
      'glassDisc',
      'tickDial',
      'segmentRing',
      'neonOrbit',
      'pieFill',
      'halfDial',
      'compassRose',
      'bezelBold',
    ],
  },
  'dayStrips': {
    'piyush': ['glassPills', 'underlineTabs', 'dotIndicator', 'fadeCarousel'],
    'risecraft': ['softClay', 'circleBadges', 'calendarTear'],
    'abhishek': ['neoBrutal', 'bracketMono', 'outlineCapsules', 'dateStack'],
    'rajat': ['neonTube', 'orbitArc', 'segmentedBar'],
  },
  'tickers': {
    'piyush': ['rulerTicks', 'focusLens', 'dialArc'],
    'risecraft': ['progressTrack', 'glowLine'],
    'abhishek': ['odometer', 'perspectiveFloor'],
    'rajat': ['scanBeam', 'pulseWave', 'neonRing'],
  },
  'calendars': {
    'piyush': [
      'glassCard',
      'minimalDots',
      'windowChrome',
      'monolith',
      'classic',
      'pillColumn',
    ],
    'risecraft': [
      'notebookSpiral',
      'tearOff',
      'washiTape',
      'postageStamp',
      'chalkboard',
      'ticketStub',
    ],
    'abhishek': [
      'neoBrutalism',
      'editorial',
      'graphPaper',
      'ledger',
      'abstractGeometric',
      'bentoGrid',
    ],
    'rajat': [
      'neonCyber',
      'cyberMatrix',
      'lunarPhase',
      'polarArc',
      'blueprintGrid',
      'retroLcd',
      'outlineRings',
    ],
    'subhangi': [
      'bracketModern',
      'gradientAura',
      'softNeumorphism',
      'stripHeader',
    ],
    'annapurna': ['capsuleRow', 'floatingBadges', 'plusCircles', 'splitFlap'],
    'suraj': [
      'holoGlass',
      'leatherStitch',
      'paperLayers',
      'pixelArcade',
      'plannerTab',
      'ribbonHeader',
      'starryNight',
      'sunsetBands',
      'terrazzoChips',
    ],
  },
  'unlockSkins': {
    'piyush': ['liquidGlass', 'dialKnob', 'ringButton', 'classic'],
    'risecraft': ['insetTile', 'gemDiamond', 'waveTrack'],
    'abhishek': ['stairSteps', 'waveNotch', 'carved', 'ghostStack'],
    'rajat': [
      'glowOrb',
      'neonLine',
      'radarPulse',
      'hexBadge',
      'gradientFlow',
      'outlineTile',
    ],
    'subhangi': ['cardStack', 'groove', 'meet'],
    'annapurna': ['gradientPill', 'neonOrbs', 'pillStack'],
    'suraj': [
      'domeRay',
      'dotTrail',
      'keycap',
      'sealScallop',
      'shieldCrest',
      'speechBubble',
      'ticketPunch',
      'arrowTrack',
      'batteryCharge',
      'bracketTrack',
      'capsuleSplit',
      'cloudPuff',
      'droplet',
      'dualPill',
      'filmStrip',
      'glassTube',
      'gradientRail',
      'heartbeat',
      'homePlate',
      'keyhole',
      'layeredDiscs',
      'nightSky',
      'petalFlower',
      'pixelRun',
      'ribbonBanner',
      'ropeBead',
      'roundTriangle',
      'rulerSlide',
      'slotPlate',
      'starPath',
      'stubTicket',
      'sunMoon',
      'viewfinder',
      'zipper',
    ],
  },
};

/// The lane and the look a style of [type] is judged by, from its appearance
/// or element JSON; null for widgets without a lane (analog clocks, shortcut
/// sets, clocks).
({String lane, String look})? styleLookOf(
  ElementType type,
  Map<String, dynamic> appearance,
) {
  final (lane, key) = switch (type) {
    ElementType.gaugeSet => ('gauges', 'gaugeStyle'),
    ElementType.dayStrip => ('dayStrips', 'dayStripStyle'),
    ElementType.countdownTicker => ('tickers', 'tickerStyle'),
    ElementType.calendarGrid => ('calendars', 'calendarStyle'),
    ElementType.swipeUpUnlock ||
    ElementType.tapToUnlock ||
    ElementType.slideToUnlock ||
    ElementType.dragToUnlock => ('unlockSkins', 'unlockSkin'),
    _ => ('', ''),
  };
  final look = appearance[key];
  if (lane.isEmpty || look is! String) return null;
  return (lane: lane, look: look);
}

/// The profile that owns [look] in [lane]; null when nobody does.
String? styleLaneOwner(String lane, String look) {
  for (final e in (styleLanes[lane] ?? const {}).entries) {
    if (e.value.contains(look)) return e.key;
  }
  return null;
}

/// The looks [user] owns, per lane.
Map<String, Set<String>> styleLanesOf(String user) => {
  for (final e in styleLanes.entries) e.key: {...?e.value[user]},
};

/// Whether [user] may use a style of [type] with this [appearance]: it has no
/// lane, or the look is the user's own.
bool userMayUseStyle(
  String user,
  ElementType type,
  Map<String, dynamic> appearance,
) {
  final look = styleLookOf(type, appearance);
  return look == null || styleLaneOwner(look.lane, look.look) == user;
}
