class AnimalModel {
  final String id;
  final String farmId;
  final String name;
  final String category;
  final String breed;
  final String weight;
  final String age;
  final String location;
  final int price;
  final int stock;
  final String description;
  final String? imageUrl;
  final List<String> galleryUrls;

  const AnimalModel({
    required this.id,
    required this.farmId,
    required this.name,
    required this.category,
    required this.breed,
    required this.weight,
    required this.age,
    required this.location,
    required this.price,
    required this.stock,
    required this.description,
    this.imageUrl,
    this.galleryUrls = const [],
  });

  factory AnimalModel.fromMap(Map<String, dynamic> map) {
    final gallery = (map['gallery_urls'] as List?)
            ?.map((e) => e.toString())
            .toList() ??
        const <String>[];
    return AnimalModel(
      id: (map['id'] ?? '').toString(),
      farmId: (map['farm_id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      category: (map['category'] ?? '').toString(),
      breed: (map['breed'] ?? '').toString(),
      weight: (map['weight'] ?? '').toString(),
      age: (map['age'] ?? '').toString(),
      location: (map['location'] ?? '').toString(),
      price: (map['price'] as num?)?.toInt() ?? 0,
      stock: (map['stock'] as num?)?.toInt() ?? 0,
      description: (map['description'] ?? '').toString(),
      imageUrl: map['image_url'] as String?,
      galleryUrls: gallery,
    );
  }

  static String formatRupiah(int amount) {
    final digits = amount.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final posFromEnd = digits.length - i;
      buffer.write(digits[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buffer.write('.');
      }
    }
    return 'Rp ${buffer.toString()}';
  }

  Map<String, dynamic> toLegacyMap() {
    return {
      'id': id,
      'farm_id': farmId,
      'name': name,
      'category': category,
      'breed': breed,
      'weight': weight,
      'age': age,
      'location': location,
      'price': formatRupiah(price),
      'price_int': price,
      'stock': stock,
      'description': description,
      'image': imageUrl ?? 'Asset/image/Sapi.png',
      'images': galleryUrls.isNotEmpty
          ? galleryUrls
          : [imageUrl ?? 'Asset/image/Sapi.png'],
      'favorite': false,
    };
  }
}
