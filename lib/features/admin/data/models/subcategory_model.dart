class SubCategoryModel {
  final String id;
  final String parentCategoryId;
  final String name;
  final String imageUrl;
  final int createdAt;

  SubCategoryModel({
    required this.id,
    required this.parentCategoryId,
    required this.name,
    required this.imageUrl,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'parentCategoryId': parentCategoryId,
      'name': name,
      'imageUrl': imageUrl,
      'createdAt': createdAt,
    };
  }

  factory SubCategoryModel.fromMap(Map<dynamic, dynamic> map, String id) {
    return SubCategoryModel(
      id: id,
      parentCategoryId: map['parentCategoryId'] ?? '',
      name: map['name'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      createdAt: map['createdAt'] ?? 0,
    );
  }
}
