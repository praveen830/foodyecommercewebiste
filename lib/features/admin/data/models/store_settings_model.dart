class StoreSettingsModel {
  final String storeName;
  final String storeDescription;
  final String storeLogoUrl;
  final String contactNumber;
  final String email;
  final String whatsappNumber;

  StoreSettingsModel({
    required this.storeName,
    required this.storeDescription,
    required this.storeLogoUrl,
    required this.contactNumber,
    required this.email,
    required this.whatsappNumber,
  });

  Map<String, dynamic> toMap() {
    return {
      'storeName': storeName,
      'storeDescription': storeDescription,
      'storeLogoUrl': storeLogoUrl,
      'contactNumber': contactNumber,
      'email': email,
      'whatsappNumber': whatsappNumber,
    };
  }

  factory StoreSettingsModel.fromMap(Map<dynamic, dynamic> map) {
    return StoreSettingsModel(
      storeName: map['storeName'] ?? '',
      storeDescription: map['storeDescription'] ?? '',
      storeLogoUrl: map['storeLogoUrl'] ?? '',
      contactNumber: map['contactNumber'] ?? '',
      email: map['email'] ?? '',
      whatsappNumber: map['whatsappNumber'] ?? '',
    );
  }
}
