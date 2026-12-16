class Product {
  final int id;
  final String title;
  final String description;
  final String thumbnail;
  final List<String> images;
  final double price;
  final double discountPercentage;
  final double rating;
  final String category;

  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.thumbnail,
    required this.images,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    this.category = 'Khác',
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      thumbnail: json['thumbnail'] ?? '',
      images: List<String>.from(json['images'] ?? []),
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      discountPercentage: (json['discountPercentage'] as num?)?.toDouble() ?? 0.0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      category: json['category'] ?? 'Khác',
    );
  }

  // giá sau giảm (usd)
  double get finalPrice => price * (1 - discountPercentage / 100);

  // đổi sang tiền vnd
  int get priceVnd => (finalPrice * 25000).round();
  int get originalPriceVnd => (price * 25000).round();

  String get formattedPrice => formatVnd(priceVnd);
  String get formattedOriginalPrice => formatVnd(originalPriceVnd);

  String get categoryLabel {
    switch (category.toLowerCase()) {
      case 'beauty':
        return 'Làm đẹp';
      case 'fragrances':
        return 'Nước hoa';
      case 'furniture':
        return 'Nội thất';
      case 'groceries':
        return 'Thực phẩm';
      default:
        return 'Khác';
    }
  }

  static String formatVnd(int amount) {
    final str = amount.toString();
    final buffer = StringBuffer();
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      buffer.write(str[i]);
      count++;
      if (count % 3 == 0 && i > 0) {
        buffer.write('.');
      }
    }
    return '${buffer.toString().split('').reversed.join('')} đ';
  }
}
