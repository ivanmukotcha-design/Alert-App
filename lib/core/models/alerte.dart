class Alerte {
  final int? id;
  final DateTime horodatage;
  final double latitude;
  final double longitude;
  final String statut; // 'envoyee', 'annulee', 'echouee'
  final String contactsNotifies;

  Alerte({
    this.id,
    required this.horodatage,
    required this.latitude,
    required this.longitude,
    required this.statut,
    required this.contactsNotifies,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'horodatage': horodatage.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'statut': statut,
      'contactsNotifies': contactsNotifies,
    };
  }

  factory Alerte.fromMap(Map<String, dynamic> map) {
    return Alerte(
      id: map['id'],
      horodatage: DateTime.parse(map['horodatage']),
      latitude: map['latitude'],
      longitude: map['longitude'],
      statut: map['statut'],
      contactsNotifies: map['contactsNotifies'],
    );
  }

  String get lienMaps =>
      'https://maps.google.com/?q=$latitude,$longitude';
}
