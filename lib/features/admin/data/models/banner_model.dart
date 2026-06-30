class BannerModel {
  final String id;
  final String imageUrl;
  final bool isEnabled;
  final int createdAt;

  BannerModel({
    required this.id,
    required this.imageUrl,
    required this.isEnabled,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'imageUrl': imageUrl,
      'isEnabled': isEnabled,
      'createdAt': createdAt,
    };
  }

  factory BannerModel.fromMap(Map<dynamic, dynamic> map, String id) {
    return BannerModel(
      id: id,
      imageUrl: map['imageUrl'] ?? '',
      isEnabled: map['isEnabled'] ?? true,
      createdAt: map['createdAt'] ?? 0,
    );
  }
}
