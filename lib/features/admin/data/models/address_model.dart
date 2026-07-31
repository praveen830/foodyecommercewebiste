class AddressModel {
  final double latitude;
  final double longitude;
  final String fullAddress;
  final String? buildingName;
  final String? streetName;
  final String? area;
  final String? pincode;
  final String? city;
  final String? state;

  AddressModel({
    required this.latitude,
    required this.longitude,
    required this.fullAddress,
    this.buildingName,
    this.streetName,
    this.area,
    this.pincode,
    this.city,
    this.state,
  });

  Map<String, dynamic> toMap() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'fullAddress': fullAddress,
      if (buildingName != null) 'buildingName': buildingName,
      if (streetName != null) 'streetName': streetName,
      if (area != null) 'area': area,
      if (pincode != null) 'pincode': pincode,
      if (city != null) 'city': city,
      if (state != null) 'state': state,
    };
  }

  factory AddressModel.fromMap(Map<dynamic, dynamic> map) {
    return AddressModel(
      latitude: (map['latitude'] ?? 0).toDouble(),
      longitude: (map['longitude'] ?? 0).toDouble(),
      fullAddress: map['fullAddress'] ?? '',
      buildingName: map['buildingName'],
      streetName: map['streetName'],
      area: map['area'],
      pincode: map['pincode'],
      city: map['city'],
      state: map['state'],
    );
  }
}
