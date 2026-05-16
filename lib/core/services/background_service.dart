import 'dart:async';
import 'dart:math';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/database_helper.dart';
import '../models/geste_profil.dart';
import 'alert_service.dart';

class BackgroundService {
  static const String channelId = 'alert_geste_channel';
  static const String channelName = 'AlertGeste Service';

  static Future<void> initialize() async {
    final service = FlutterBackgroundService();

    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      channelId,
      channelName,
      description: 'Surveillance des gestes d\'urgence',
      importance: Importance.low,
    );

    final FlutterLocalNotificationsPlugin notifications =
        FlutterLocalNotificationsPlugin();

    await notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: _onStart,
        autoStart: false,
        isForegroundMode: true,
        notificationChannelId: channelId,
        initialNotificationTitle: 'AlertGeste Activé',
        initialNotificationContent: 'Protection active en arrière-plan',
        foregroundServiceNotificationId: 888,
      ),
      iosConfiguration: IosConfiguration(
        autoStart: false,
        onForeground: _onStart,
        onBackground: _onBackground,
      ),
    );
  }

  @pragma('vm:entry-point')
  static Future<bool> _onBackground(ServiceInstance service) async {
    return true;
  }

  @pragma('vm:entry-point')
  static void _onStart(ServiceInstance service) async {
    GesteProfil? profil;
    List<DateTime> detections = [];
    bool alerteEnCours = false;

    print("SERVICE: Démarrage de l'isolat");

    try {
      profil = await DatabaseHelper.instance.getGesteProfil();
    } catch (e) {
      print("SERVICE: Erreur base de données: $e");
    }

    service.on('stopService').listen((event) {
      service.stopSelf();
    });

    service.on('reloadProfil').listen((event) async {
      profil = await DatabaseHelper.instance.getGesteProfil();
      print("SERVICE: Profil synchronisé");
    });

    accelerometerEventStream(samplingPeriod: SensorInterval.normalInterval)
        .listen((AccelerometerEvent event) async {
      if (alerteEnCours || profil == null || !profil!.estEnregistre) return;

      final double magnitude =
          sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
      final double magnitudeNette = (magnitude - 9.8).abs();

      if (magnitudeNette >= profil!.seuilMin) {
        final now = DateTime.now();
        detections.add(now);
        detections.removeWhere((d) =>
            now.difference(d).inMilliseconds > profil!.fenetreTempsMs);

        if (detections.length >= profil!.nbRepetitions) {
          alerteEnCours = true;
          detections.clear();
          print("SERVICE: Geste détecté !");
          service.invoke('gesteDétecté');

          await Future.delayed(const Duration(seconds: 5));

          final prefs = await SharedPreferences.getInstance();
          final annulee = prefs.getBool('alerteAnnulee') ?? false;

          if (!annulee) {
            print("SERVICE: Lancement AlertService.envoyerAlerte()");
            await AlertService.envoyerAlerte();
            service.invoke('alerteEnvoyee');
          } else {
            print("SERVICE: Alerte annulée par l'utilisateur");
            await prefs.setBool('alerteAnnulee', false);
          }
          alerteEnCours = false;
        }
      }
    });
  }

  static Future<void> startService() async {
    final service = FlutterBackgroundService();
    await service.startService();
  }

  static Future<void> stopService() async {
    final service = FlutterBackgroundService();
    service.invoke('stopService');
  }

  static Future<bool> isRunning() async {
    final service = FlutterBackgroundService();
    return await service.isRunning();
  }

  static void reloadProfil() {
    final service = FlutterBackgroundService();
    service.invoke('reloadProfil');
  }
}
