import 'dart:async';
import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';
import '../models/geste_profil.dart';

class GestureService {
  StreamSubscription<AccelerometerEvent>? _subscription;
  final List<double> _magnitudes = [];
  bool _isRecording = false;

  /// Enregistre les données du geste pendant [durationMs] ms
  /// et retourne le profil calculé
  Future<GesteProfil> enregistrerGeste({
    int durationMs = 2000,
    Function(double)? onMagnitude,
  }) async {
    _magnitudes.clear();
    _isRecording = true;

    final completer = Completer<GesteProfil>();

    _subscription = accelerometerEventStream(
      samplingPeriod: SensorInterval.normalInterval,
    ).listen((AccelerometerEvent event) {
      if (!_isRecording) return;

      final double magnitude =
          sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
      final double magnitudeNette = (magnitude - 9.8).abs();

      _magnitudes.add(magnitudeNette);
      onMagnitude?.call(magnitudeNette);
    });

    // Arrêter après la durée définie
    await Future.delayed(Duration(milliseconds: durationMs));

    _isRecording = false;
    _subscription?.cancel();

    // Calculer le profil
    if (_magnitudes.isEmpty) {
      completer.complete(GesteProfil.defaut());
    } else {
      _magnitudes.sort();
      final double max = _magnitudes.last;
      final double avg = _magnitudes.reduce((a, b) => a + b) / _magnitudes.length;

      final profil = GesteProfil(
        seuilMin: (avg * 0.8).clamp(5.0, 40.0),
        seuilMax: (max * 1.3).clamp(10.0, 80.0),
        axeDetection: 'XYZ',
        fenetreTempsMs: 1500,
        nbRepetitions: 3,
        estEnregistre: true,
      );

      completer.complete(profil);
    }

    return completer.future;
  }

  void annuler() {
    _isRecording = false;
    _subscription?.cancel();
  }

  void dispose() {
    _subscription?.cancel();
  }
}
