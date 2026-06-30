class AddressModel {
  final double latitude;
  final double longitude;
  final String fullAddress;

  AddressModel({
    required this.latitude,
    required this.longitude,
    required this.fullAddress,
  });

  Map<String, dynamic> toMap() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'fullAddress': fullAddress,
    };
  }

  factory AddressModel.fromMap(Map<dynamic, dynamic> map) {
    return AddressModel(
      latitude: (map['latitude'] ?? 0).toDouble(),
      longitude: (map['longitude'] ?? 0).toDouble(),
      fullAddress: map['fullAddress'] ?? '',
    );
  }
}
