class Product {
  final String id;
  final String name;
  final double price;
  final String location;
  final String imageUrl;
  final List<String> imageUrls;
  final bool isFeatured;
  final String description;
  final String sellerId;
  final String sellerName;
  final String sellerAvatar;
  final double sellerRating;
  final double? sellerLatitude;
  final double? sellerLongitude;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.location,
    required this.imageUrl,
    required this.imageUrls,
    required this.isFeatured,
    required this.description,
    required this.sellerId,
    required this.sellerName,
    required this.sellerAvatar,
    required this.sellerRating,
    required this.sellerLatitude,
    required this.sellerLongitude,
  });

  factory Product.fromMap(Map<String, dynamic> map) {
    final rawImages = map['image_urls'];

    final parsedImages = rawImages is List
        ? rawImages
            .where((image) => image != null)
            .map((image) => image.toString())
            .where((image) => image.isNotEmpty)
            .toList()
        : <String>[];

    final mainImage = map['image_url']?.toString() ?? '';

    if (parsedImages.isEmpty && mainImage.isNotEmpty) {
      parsedImages.add(mainImage);
    }

    final profileData = map['profiles'];

    final profile = profileData is Map<String, dynamic>
        ? profileData
        : <String, dynamic>{};

    return Product(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      price: double.tryParse(map['price']?.toString() ?? '0') ?? 0,
      location: map['location']?.toString() ?? '',
      imageUrl: mainImage,
      imageUrls: parsedImages,
      isFeatured: map['is_featured'] == true,
      description: map['description']?.toString() ?? '',
      sellerId: map['seller_id']?.toString() ??
          profile['id']?.toString() ??
          '',
      sellerName: profile['full_name']?.toString() ?? 'Penjual',
      sellerAvatar: profile['avatar_url']?.toString() ?? '',
      sellerRating:
          double.tryParse(profile['rating']?.toString() ?? '0') ?? 0,
      sellerLatitude: double.tryParse(
        profile['latitude']?.toString() ?? '',
      ),
      sellerLongitude: double.tryParse(
        profile['longitude']?.toString() ?? '',
      ),
    );
  }
}