import 'suraj_icon_looks.dart';

enum UserProfileType {
  subhangi,
  annapurna,
  suraj,
  rajat,
  abhishek,
  piyush,
  risecraft,
  defaultUser,
}

class UserProfile {
  const UserProfile({
    required this.type,
    required this.iconFolder,
    required this.avatarAsset,
    required this.fontApiUrl,
    required this.displayName,
    required this.authorTag,
    this.isPaidThemeCreator = false,
    this.frameAsset,
    this.iconLooks = const [],
    this.iconPadding = 9,
  });

  final UserProfileType type;
  final String iconFolder;
  final String avatarAsset;
  final String fontApiUrl;
  final String displayName;
  final String authorTag;
  final bool isPaidThemeCreator;
  final String? frameAsset;
  final List<IconLook> iconLooks;

  /// Inner padding of normal icons; smaller means a bigger vector.
  final double iconPadding;
}

const Map<UserProfileType, UserProfile> kUserProfiles = {
  UserProfileType.subhangi: UserProfile(
    type: UserProfileType.subhangi,
    iconFolder: 'u2',
    avatarAsset: 'assets/users/subhangi.png',
    frameAsset: 'assets/users/frame_subhangi_food.png',
    fontApiUrl: 'https://gitlab.com/piyushkpv/font-api/-/raw/main/fonts.json',
    displayName: 'Subhangi',
    authorTag: 'Subhangi',
    isPaidThemeCreator: true,
  ),
  UserProfileType.annapurna: UserProfile(
    type: UserProfileType.annapurna,
    iconFolder: 'u5',
    avatarAsset: 'assets/users/annapurna.png',
    frameAsset: 'assets/users/frame_annapurna_panda.png',
    fontApiUrl: 'https://gitlab.com/piyushkpv/font-api/-/raw/main/fonts.json',
    displayName: 'Annapurna',
    authorTag: 'Annapurna',
    isPaidThemeCreator: true,
  ),
  UserProfileType.suraj: UserProfile(
    type: UserProfileType.suraj,
    iconFolder: 'u1',
    avatarAsset: 'assets/users/suraj.png',
    fontApiUrl: 'https://gitlab.com/Surajkrmkr/font-api/-/raw/main/fonts.json',
    displayName: 'Suraj',
    authorTag: 'Sj',
    iconLooks: kSurajIconLooks,
    iconPadding: 2,
  ),
  UserProfileType.rajat: UserProfile(
    type: UserProfileType.rajat,
    iconFolder: 'u3',
    avatarAsset: 'assets/users/rajat.png',
    fontApiUrl: 'https://gitlab.com/piyushkpv/font-api/-/raw/main/fonts.json',
    displayName: 'Rajat',
    authorTag: 'Rajat',
  ),
  UserProfileType.abhishek: UserProfile(
    type: UserProfileType.abhishek,
    iconFolder: 'u4',
    avatarAsset: 'assets/users/abhishek.png',
    fontApiUrl: 'https://gitlab.com/piyushkpv/shadowgirl/-/raw/main/fonts.json',
    displayName: 'Abhishek',
    authorTag: 'Abhishek',
  ),
  UserProfileType.piyush: UserProfile(
    type: UserProfileType.piyush,
    iconFolder: 'u6',
    avatarAsset: 'assets/users/piyush.png',
    fontApiUrl: 'https://gitlab.com/piyushkpv/font-api/-/raw/main/fonts.json',
    displayName: 'Piyush KPV',
    authorTag: 'Piyush KPV',
  ),
  UserProfileType.risecraft: UserProfile(
    type: UserProfileType.risecraft,
    iconFolder: 'u7',
    avatarAsset: 'assets/users/risecraft.png',
    fontApiUrl: 'https://gitlab.com/piyushkpv/font-api/-/raw/main/fonts.json',
    displayName: 'RiseCraft',
    authorTag: 'RiseCraft',
  ),
};
