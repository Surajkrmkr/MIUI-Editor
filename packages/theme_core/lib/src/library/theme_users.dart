/// The editor's user profiles (`UserProfileType`) a theme can be built for.
const themeUsers = [
  'suraj',
  'subhangi',
  'rajat',
  'abhishek',
  'annapurna',
  'piyush',
  'risecraft',
];

/// The vector icon pack (`assets/icons/<pack>`) each profile's home screen
/// icons come from; the editor's `UserProfile.iconFolder`.
const themeIconPacks = {
  'suraj': 'u1',
  'subhangi': 'u2',
  'rajat': 'u3',
  'abhishek': 'u4',
  'annapurna': 'u5',
  'piyush': 'u6',
  'risecraft': 'u7',
};

/// The profile name [input] stands for, ignoring case and spaces; null when
/// it is not one of [themeUsers].
String? themeUserOf(Object? input) {
  if (input is! String) return null;
  final name = input.trim().toLowerCase();
  if (themeUsers.contains(name)) return name;
  if (name == 'piyush kpv' || name == 'piyushkpv') return 'piyush';
  if (name == 'rise craft' || name == 'risecraft') return 'risecraft';
  return null;
}
