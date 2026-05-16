# AlertGeste 🛡️
### Application mobile d'alerte d'urgence discrète par gestes personnalisés
**Projet TFC — Butembo, RDC**

---

## 📋 Description

AlertGeste est une application Flutter qui permet aux habitants de Butembo d'envoyer
discrètement une alerte SMS avec leur localisation GPS à leurs contacts de confiance,
en cas d'intrusion nocturne ou d'agression, via un simple geste personnalisé.

---

## 🗂️ Structure du projet

```
lib/
├── main.dart
├── app_theme.dart
├── core/
│   ├── database/
│   │   └── database_helper.dart
│   ├── models/
│   │   ├── utilisateur.dart
│   │   ├── contact.dart
│   │   ├── geste_profil.dart
│   │   └── alerte.dart
│   └── services/
│       ├── background_service.dart
│       ├── alert_service.dart
│       └── gesture_service.dart
└── features/
    ├── auth/screens/
    │   ├── splash_screen.dart
    │   └── register_screen.dart
    ├── dashboard/
    │   ├── screens/dashboard_screen.dart
    │   └── widgets/
    │       ├── status_card.dart
    │       └── sos_button.dart
    ├── contacts/
    │   ├── screens/contacts_screen.dart
    │   └── widgets/contact_form_dialog.dart
    ├── gesture/screens/gesture_screen.dart
    ├── history/screens/history_screen.dart
    └── settings/screens/settings_screen.dart
```

---

## 🚀 Installation et exécution

### Prérequis
- Flutter SDK >= 3.0.0
- Android Studio ou VS Code
- Un appareil Android physique (recommandé pour tester les capteurs et SMS)

### Étapes

```bash
# 1. Cloner ou décompresser le projet
cd alert_app

# 2. Installer les dépendances
flutter pub get

# 3. Lancer sur un appareil connecté
flutter run
```

### ⚠️ Important — Appareil physique recommandé
Les fonctionnalités suivantes nécessitent un appareil réel :
- Accéléromètre (détection des gestes)
- Envoi de SMS
- GPS

---

## 📱 Fonctionnalités

| Fonctionnalité | Description |
|---|---|
| Inscription | Création du profil utilisateur avec message personnalisé |
| Contacts | Gestion des contacts de confiance (famille, voisins) |
| Geste | Entraînement en 3 essais du geste de détresse |
| Surveillance | Service en arrière-plan, même écran éteint |
| Alerte | SMS automatique + GPS + compte à rebours d'annulation |
| Historique | Journal de toutes les alertes envoyées |
| Paramètres | Modification du profil et du message d'alerte |

---

## 🔧 Packages utilisés

| Package | Rôle |
|---|---|
| sensors_plus | Accéléromètre / Gyroscope |
| geolocator | Coordonnées GPS |
| telephony | Envoi de SMS |
| sqflite | Base de données locale |
| flutter_background_service | Surveillance en arrière-plan |
| flutter_local_notifications | Notification de surveillance |
| google_fonts | Police Poppins |
| shared_preferences | Préférences utilisateur |
| permission_handler | Gestion des permissions |
| intl | Formatage des dates |

---

## 🔐 Permissions Android requises

- `SEND_SMS` — Envoi des alertes SMS
- `ACCESS_FINE_LOCATION` — GPS précis
- `FOREGROUND_SERVICE` — Surveillance en arrière-plan
- `RECEIVE_BOOT_COMPLETED` — Redémarrage automatique du service
- `WAKE_LOCK` — Maintien du service actif

---

## 👨‍💻 Développé avec Flutter & Dart
**Auteur :** Yvan  
**Contexte :** Travail de Fin de Cycle (TFC)  
**Ville :** Butembo, Nord-Kivu, RDC  
