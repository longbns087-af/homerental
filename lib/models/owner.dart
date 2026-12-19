class PropertyOwner {
  final String id;
  final String name;
  final String role;
  final String avatarUrl;
  final String phone;
  final String email;
  final String responseTime;
  final int responseRatePercent;
  final double rating;
  final int reviewCount;
  final List<String> languages;
  final bool isVerified;
  final String bio;

  const PropertyOwner({
    required this.id,
    required this.name,
    required this.role,
    required this.avatarUrl,
    required this.phone,
    required this.email,
    required this.responseTime,
    required this.responseRatePercent,
    required this.rating,
    required this.reviewCount,
    required this.languages,
    required this.isVerified,
    required this.bio,
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
