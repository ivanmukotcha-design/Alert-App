import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app_theme.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/models/utilisateur.dart';
import '../../../core/services/background_service.dart';
import '../../../core/services/alert_service.dart';
import '../../contacts/screens/contacts_screen.dart';
import '../../gesture/screens/gesture_screen.dart';
import '../../history/screens/history_screen.dart';
import '../../settings/screens/settings_screen.dart';
import '../widgets/sos_button.dart';
import '../widgets/status_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Utilisateur? _utilisateur;
  bool _surveillanceActive = false;
  int _nbContacts = 0;
  bool _gesteEnregistre = false;
  bool _alerteEnCours = false;
  int _compteARebours = 5;

  @override
  void initState() {
    super.initState();
    _chargerDonnees();
    _ecouterService();
  }

  Future<void> _chargerDonnees() async {
    final user = await DatabaseHelper.instance.getUtilisateur();
    final contacts = await DatabaseHelper.instance.getContacts();
    final geste = await DatabaseHelper.instance.getGesteProfil();
    final running = await BackgroundService.isRunning();

    if (!mounted) return;
    setState(() {
      _utilisateur = user;
      _nbContacts = contacts.length;
      _gesteEnregistre = geste?.estEnregistre ?? false;
      _surveillanceActive = running;
    });
  }

  void _ecouterService() {
    FlutterBackgroundService().on('gesteDétecté').listen((_) {
      _lancerCompteAReboursUI();
    });

    FlutterBackgroundService().on('alerteEnvoyee').listen((_) {
      if (!mounted) return;
      setState(() => _alerteEnCours = false);
      _showSnack('✅ Alerte envoyée à vos contacts !', AppTheme.success);
    });
  }

  void _lancerCompteAReboursUI() {
    if (!mounted) return;
    setState(() {
      _alerteEnCours = true;
      _compteARebours = 5;
    });
    _demarrerCompteARebours();
  }

  void _demarrerCompteARebours() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return false;
      setState(() => _compteARebours--);
      return _compteARebours > 0 && _alerteEnCours;
    });
  }

  Future<void> _declencherAlerteManuelle() async {
    if (_nbContacts == 0) {
      _showSnack('⚠️ Ajoutez d\'abord un contact de confiance !', AppTheme.warning);
      return;
    }

    // Afficher le compte à rebours
    _lancerCompteAReboursUI();

    // Attendre 5 secondes
    await Future.delayed(const Duration(seconds: 5));

    // Si l'utilisateur n'a pas annulé
    if (_alerteEnCours) {
      await AlertService.envoyerAlerte();
      if (mounted) {
        setState(() => _alerteEnCours = false);
        _showSnack('✅ Alerte SOS envoyée !', AppTheme.success);
        _chargerDonnees(); // Rafraîchir l'historique potentiellement
      }
    }
  }

  Future<void> _toggleSurveillance() async {
    if (!_gesteEnregistre) {
      _showSnack('⚠️ Enregistrez d\'abord votre geste !', AppTheme.warning);
      return;
    }
    if (_nbContacts == 0) {
      _showSnack('⚠️ Ajoutez d\'abord un contact de confiance !', AppTheme.warning);
      return;
    }

    if (_surveillanceActive) {
      await BackgroundService.stopService();
      setState(() => _surveillanceActive = false);
      _showSnack('Surveillance désactivée', AppTheme.textLight);
    } else {
      await BackgroundService.startService();
      setState(() => _surveillanceActive = true);
      _showSnack('✅ Surveillance activée !', AppTheme.success);
    }
  }

  Future<void> _annulerAlerte() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('alerteAnnulee', true);
    if (!mounted) return;
    setState(() => _alerteEnCours = false);
    _showSnack('Alerte annulée', AppTheme.textLight);
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              _buildAppBar(),
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    StatusCard(
                      surveillanceActive: _surveillanceActive,
                      nbContacts: _nbContacts,
                      gesteEnregistre: _gesteEnregistre,
                      onToggle: _toggleSurveillance,
                    ),
                    const SizedBox(height: 24),
                    SosButton(onPressed: _declencherAlerteManuelle),
                    const SizedBox(height: 28),
                    _buildMenuGrid(),
                    const SizedBox(height: 20),
                  ]),
                ),
              ),
            ],
          ),

          if (_alerteEnCours) _buildAlerteOverlay(),
        ],
      ),
    );
  }

  SliverAppBar _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 140,
      pinned: true,
      backgroundColor: AppTheme.primary,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 20, bottom: 14),
        title: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'AlertGeste',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              'Bonjour, ${_utilisateur?.nom ?? ''}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withOpacity(0.8),
              ),
            ),
          ],
        ),
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppTheme.primary, AppTheme.secondary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: const Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Icon(Icons.shield, size: 60, color: Colors.white24),
            ),
          ),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.settings_outlined, color: Colors.white),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SettingsScreen()),
          ).then((_) => _chargerDonnees()),
        ),
      ],
    );
  }

  Widget _buildMenuGrid() {
    final items = [
      _MenuItem(
        icon: Icons.contacts_outlined,
        label: 'Contacts',
        subtitle: '$_nbContacts contact(s)',
        color: AppTheme.secondary,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ContactsScreen()),
        ).then((_) => _chargerDonnees()),
      ),
      _MenuItem(
        icon: Icons.gesture,
        label: 'Mon geste',
        subtitle: _gesteEnregistre ? 'Configuré ✓' : 'Non configuré',
        color: _gesteEnregistre ? AppTheme.success : AppTheme.warning,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const GestureScreen()),
        ).then((_) => _chargerDonnees()),
      ),
      _MenuItem(
        icon: Icons.history,
        label: 'Historique',
        subtitle: 'Alertes passées',
        color: AppTheme.primary,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const HistoryScreen()),
        ),
      ),
      _MenuItem(
        icon: Icons.tune,
        label: 'Paramètres',
        subtitle: 'Configuration',
        color: Colors.grey.shade600,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SettingsScreen()),
        ).then((_) => _chargerDonnees()),
      ),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.3,
      children: items.map((item) => _buildMenuCard(item)).toList(),
    );
  }

  Widget _buildMenuCard(_MenuItem item) {
    return GestureDetector(
      onTap: item.onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: item.color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(item.icon, color: item.color, size: 22),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.label,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14)),
                Text(item.subtitle,
                    style: TextStyle(
                        fontSize: 11, color: AppTheme.textLight)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlerteOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.85),
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(32),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.warning_amber_rounded,
                  size: 64, color: AppTheme.accent),
              const SizedBox(height: 16),
              const Text(
                'ALERTE DÉTECTÉE',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.accent,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Envoi dans $_compteARebours secondes...',
                style: const TextStyle(fontSize: 16, color: AppTheme.textLight),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _annulerAlerte,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('ANNULER L\'ALERTE',
                      style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  _MenuItem({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });
}
