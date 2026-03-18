class UserModel {
  const UserModel({
    required this.id,
    required this.username,
    required this.coins,
    required this.streakCount,
    required this.adClaimsToday,
    this.displayName,
    this.avatarUrl,
    this.isAdmin = false,
  });

  final String id;
  final String username;
  final String? displayName;
  final String? avatarUrl;
  final int coins;
  final int streakCount;
  final int adClaimsToday;
  final bool isAdmin;

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
        id:            j['id'] as String,
        username:      j['username'] as String,
        displayName:   j['display_name'] as String?,
        avatarUrl:     j['avatar_url'] as String?,
        coins:         j['coins'] as int,
        streakCount:   j['streak_count'] as int,
        adClaimsToday: j['ad_claims_today'] as int? ?? 0,
        isAdmin:       j['is_admin'] as bool? ?? false,
      );
}
