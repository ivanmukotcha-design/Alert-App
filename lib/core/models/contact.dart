class Contact {
  final int? id;
  final String nom;
  final String telephone;
  final String relation;

  Contact({
    this.id,
    required this.nom,
    required this.telephone,
    this.relation = 'Famille',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'telephone': telephone,
      'relation': relation,
    };
  }

  factory Contact.fromMap(Map<String, dynamic> map) {
    return Contact(
      id: map['id'],
      nom: map['nom'],
      telephone: map['telephone'],
      relation: map['relation'],
    );
  }

  Contact copyWith({
    int? id,
    String? nom,
    String? telephone,
    String? relation,
  }) {
    return Contact(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      telephone: telephone ?? this.telephone,
      relation: relation ?? this.relation,
    );
  }
}
