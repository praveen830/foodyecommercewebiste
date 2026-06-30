class HeroImageModel {
  final String id;
  final String imageUrl;
  final int orderIndex;
  final int createdAt;

  HeroImageModel({
    required this.id,
    required this.imageUrl,
    required this.orderIndex,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'imageUrl': imageUrl,
      'orderIndex': orderIndex,
      'createdAt': createdAt,
    };
  }

  factory HeroImageModel.fromMap(Map<dynamic, dynamic> map, String id) {
    return HeroImageModel(
      id: id,
      imageUrl: map['imageUrl'] ?? '',
      orderIndex: map['orderIndex'] ?? 0,
      createdAt: map['createdAt'] ?? 0,
    );
  }
}
