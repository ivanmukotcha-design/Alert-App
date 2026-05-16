import 'package:geolocator/geolocator.dart';
import 'package:telephony/telephony.dart';
import 'dart:async';

import '../database/database_helper.dart';
import '../models/alerte.dart';
import '../models/contact.dart';
import '../models/utilisateur.dart';

class AlertService {
  static Telephony get _telephony => Telephony.instance;

  /// Envoie l'alerte et retourne true si au moins un SMS a été envoyé
  static Future<bool> envoyerAlerte() async {
    print("--- DEBUT ENVOI ALERTE ---");
    
    Position? position;
    List<String> nomsNotifies = [];
    bool auMoinsUnEnvoi = false;
    
    try {
      final contacts = await DatabaseHelper.instance.getContacts();
      final utilisateur = await DatabaseHelper.instance.getUtilisateur();

      if (utilisateur == null || contacts.isEmpty) {
        print("ERREUR: Utilisateur ou contacts manquants");
        return false;
      }

      // 1. Position GPS (Timeout court pour ne pas bloquer le SMS)
      try {
        position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.medium,
          timeLimit: const Duration(seconds: 6),
        );
      } catch (e) {
        print("GPS non récupéré: $e");
      }

      // 2. Composition du message
      String lienMaps = (position != null)
          ? 'https://maps.google.com/?q=${position.latitude},${position.longitude}'
          : 'Position non disponible';

      final String message =
          '🚨 SOS - ${utilisateur.nom.toUpperCase()} 🚨\n'
          '${utilisateur.messageAlerte}\n\n'
          '📍 Position : $lienMaps\n'
          '🕐 ${DateTime.now().toString().substring(11, 16)}';

      // 3. Envoi des SMS
      for (final contact in contacts) {
        String tel = contact.telephone.replaceAll(RegExp(r'[^\d+]'), '');
        if (tel.isEmpty) continue;

        try {
          // Utilisation obligatoire de isMultipart pour les liens Maps (>160 car.)
          await _telephony.sendSms(
            to: tel,
            message: message,
            isMultipart: true,
          );
          nomsNotifies.add(contact.nom);
          auMoinsUnEnvoi = true;
          print("SMS envoyé à ${contact.nom}");
        } catch (e) {
          print("Echec envoi vers ${contact.nom}: $e");
        }
      }

      // 4. Enregistrement Historique
      await DatabaseHelper.instance.insertAlerte(Alerte(
        horodatage: DateTime.now(),
        latitude: position?.latitude ?? 0,
        longitude: position?.longitude ?? 0,
        statut: auMoinsUnEnvoi ? 'envoyee' : 'echouee',
        contactsNotifies: nomsNotifies.join(', '),
      ));
      
      return auMoinsUnEnvoi;

    } catch (e) {
      print("ERREUR CRITIQUE: $e");
      return false;
    }
  }
}
