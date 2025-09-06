class Shop {
  final String id;
  final String name;
  final String location;
  final List<String> medicines;
  final double latitude;
  final double longitude;

  Shop({
    required this.id,
    required this.name,
    required this.location,
    required this.medicines,
    required this.latitude,
    required this.longitude,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'medicines': medicines,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
