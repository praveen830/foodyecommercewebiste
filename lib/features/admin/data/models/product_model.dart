class ProductModel {
  final String id;
  final String categoryId;
  final String subCategoryId;
  final String name;
  final List<String> imageUrls;
  final String description;
  final double price;
  final double discountPrice;
  final int stockQuantity;
  final String brand;
  final String sku;
  final bool isAvailable;
  final bool isFeatured;
  final bool isTrending;
  final int createdAt;

  ProductModel({
    required this.id,
    required this.categoryId,
    required this.subCategoryId,
    required this.name,
    required this.imageUrls,
    required this.description,
    required this.price,
    required this.discountPrice,
    required this.stockQuantity,
    required this.brand,
    required this.sku,
    required this.isAvailable,
    required this.isFeatured,
    required this.isTrending,
    required this.createdAt,
  });

  factory ProductModel.empty() {
    return ProductModel(
      id: '',
      name: '',
      description: '',
      price: 0,
      discountPrice: 0,
      imageUrls: [],
      categoryId: '',
      subCategoryId: '',
      brand: '',
      sku: '',
      stockQuantity: 0,
      isAvailable: false,
      isFeatured: false,
      isTrending: false,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'categoryId': categoryId,
      'subCategoryId': subCategoryId,
      'name': name,
      'imageUrls': imageUrls,
      'description': description,
      'price': price,
      'discountPrice': discountPrice,
      'stockQuantity': stockQuantity,
      'brand': brand,
      'sku': sku,
      'isAvailable': isAvailable,
      'isFeatured': isFeatured,
      'isTrending': isTrending,
      'createdAt': createdAt,
    };
  }

  factory ProductModel.fromMap(Map<dynamic, dynamic> map, String id) {
    return ProductModel(
      id: id,
      categoryId: map['categoryId'] ?? '',
      subCategoryId: map['subCategoryId'] ?? '',
      name: map['name'] ?? '',
      imageUrls: List<String>.from(map['imageUrls'] ?? []),
      description: map['description'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      discountPrice: (map['discountPrice'] ?? 0).toDouble(),
      stockQuantity: map['stockQuantity'] ?? 0,
      brand: map['brand'] ?? '',
      sku: map['sku'] ?? '',
      isAvailable: map['isAvailable'] ?? true,
      isFeatured: map['isFeatured'] ?? false,
      isTrending: map['isTrending'] ?? false,
      createdAt: map['createdAt'] ?? 0,
    );
  }
}
