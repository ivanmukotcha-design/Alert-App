class GesteProfil {
  final int? id;
  final double seuilMin;
  final double seuilMax;
  final String axeDetection;
  final int fenetreTempsMs;
  final int nbRepetitions;
  final bool estEnregistre;

  GesteProfil({
    this.id,
    required this.seuilMin,
    required this.seuilMax,
    this.axeDetection = 'XYZ',
    this.fenetreTempsMs = 1500,
    this.nbRepetitions = 3,
    this.estEnregistre = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'seuilMin': seuilMin,
      'seuilMax': seuilMax,
      'axeDetection': axeDetection,
      'fenetreTempsMs': fenetreTempsMs,
      'nbRepetitions': nbRepetitions,
      'estEnregistre': estEnregistre ? 1 : 0,
    };
  }

  factory GesteProfil.fromMap(Map<String, dynamic> map) {
    return GesteProfil(
      id: map['id'],
      seuilMin: map['seuilMin'],
      seuilMax: map['seuilMax'],
      axeDetection: map['axeDetection'],
      fenetreTempsMs: map['fenetreTempsMs'],
      nbRepetitions: map['nbRepetitions'],
      estEnregistre: map['estEnregistre'] == 1,
    );
  }

  // Valeurs par défaut pour secousse
  factory GesteProfil.defaut() {
    return GesteProfil(
      seuilMin: 18.0,
      seuilMax: 60.0,
      axeDetection: 'XYZ',
      fenetreTempsMs: 1500,
      nbRepetitions: 3,
    );
  }
}
