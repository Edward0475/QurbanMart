class FarmModel {
  final String id;
  final String name;
  final String location;
  final double rating;
  final int reviewsCount;
  final String about;
  final String? bannerUrl;
  final String? avatarUrl;

  const FarmModel({
    required this.id,
    required this.name,
    required this.location,
    required this.rating,
    required this.reviewsCount,
    required this.about,
    this.bannerUrl,
    this.avatarUrl,
  });

  factory FarmModel.fromMap(Map<String, dynamic> map) {
    return FarmModel(
      id: (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      location: (map['location'] ?? '').toString(),
      rating: (map['rating'] as num?)?.toDouble() ?? 5.0,
      reviewsCount: (map['reviews_count'] as num?)?.toInt() ?? 0,
      about: (map['about'] ?? '').toString(),
      bannerUrl: map['banner_url'] as String?,
      avatarUrl: map['avatar_url'] as String?,
    );
  }

  Map<String, dynamic> toLegacyMap() {
    return {
      'id': id,
      'name': name,
      'rating': rating.toStringAsFixed(1),
      'reviews': '$reviewsCount ulasan',
      'location': location,
      'about': about,
      'banner': bannerUrl ?? 'Asset/image/Berkah.jpg',
      'image': avatarUrl ?? 'Asset/image/Bali.png',
    };
  }
}
