class Utilisateur {
  final int? id;
  final String nom;
  final String telephone;
  final String messageAlerte;
  final bool surveillanceActive;

  Utilisateur({
    this.id,
    required this.nom,
    required this.telephone,
    this.messageAlerte = "URGENCE : J'ai besoin d'aide immédiatement !",
    this.surveillanceActive = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'telephone': telephone,
      'messageAlerte': messageAlerte,
      'surveillanceActive': surveillanceActive ? 1 : 0,
    };
  }

  factory Utilisateur.fromMap(Map<String, dynamic> map) {
    return Utilisateur(
      id: map['id'],
      nom: map['nom'],
      telephone: map['telephone'],
      messageAlerte: map['messageAlerte'],
      surveillanceActive: map['surveillanceActive'] == 1,
    );
  }

  Utilisateur copyWith({
    int? id,
    String? nom,
    String? telephone,
    String? messageAlerte,
    bool? surveillanceActive,
  }) {
    return Utilisateur(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      telephone: telephone ?? this.telephone,
      messageAlerte: messageAlerte ?? this.messageAlerte,
      surveillanceActive: surveillanceActive ?? this.surveillanceActive,
    );
  }
}
