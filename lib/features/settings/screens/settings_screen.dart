import 'package:flutter/material.dart';
import '../../../app_theme.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/models/utilisateur.dart';
import '../../auth/screens/register_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Utilisateur? _utilisateur;
  late TextEditingController _nomController;
  late TextEditingController _telController;
  late TextEditingController _messageController;
  bool _loading = false;
  bool _modifie = false;

  @override
  void initState() {
    super.initState();
    _nomController = TextEditingController();
    _telController = TextEditingController();
    _messageController = TextEditingController();
    _charger();
  }

  Future<void> _charger() async {
    final user = await DatabaseHelper.instance.getUtilisateur();
    if (!mounted) return;
    setState(() {
      _utilisateur = user;
      _nomController.text = user?.nom ?? '';
      _telController.text = user?.telephone ?? '';
      _messageController.text = user?.messageAlerte ?? '';
    });
  }

  Future<void> _sauvegarder() async {
    if (_utilisateur == null) return;
    setState(() => _loading = true);

    final updated = _utilisateur!.copyWith(
      nom: _nomController.text.trim(),
      telephone: _telController.text.trim(),
      messageAlerte: _messageController.text.trim(),
    );

    await DatabaseHelper.instance.updateUtilisateur(updated);

    if (!mounted) return;
    setState(() {
      _loading = false;
      _modifie = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('✅ Paramètres sauvegardés'),
        backgroundColor: AppTheme.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _reinitialiserCompte() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Réinitialiser le compte ?'),
        content: const Text(
            'Toutes vos données seront supprimées : contacts, geste, historique.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Réinitialiser',
                style: TextStyle(color: AppTheme.accent)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final db = await DatabaseHelper.instance.database;
      await db.delete('utilisateur');
      await db.delete('contact');
      await db.delete('geste_profil');
      await db.delete('alerte');

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const RegisterScreen()),
        (_) => false,
      );
    }
  }

  @override
  void dispose() {
    _nomController.dispose();
    _telController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paramètres'),
        actions: [
          if (_modifie)
            TextButton(
              onPressed: _loading ? null : _sauvegarder,
              child: const Text('Sauvegarder',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSection('Mon profil', [
              _buildTextField(
                controller: _nomController,
                label: 'Nom complet',
                icon: Icons.person_outline,
                onChanged: (_) => setState(() => _modifie = true),
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _telController,
                label: 'Numéro de téléphone',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                onChanged: (_) => setState(() => _modifie = true),
              ),
            ]),
            const SizedBox(height: 24),
            _buildSection('Message d\'alerte', [
              _buildTextField(
                controller: _messageController,
                label: 'Message envoyé aux contacts',
                icon: Icons.message_outlined,
                maxLines: 3,
                onChanged: (_) => setState(() => _modifie = true),
              ),
              const SizedBox(height: 8),
              Text(
                'Ce message sera automatiquement envoyé avec votre localisation GPS lors d\'une alerte.',
                style: TextStyle(fontSize: 12, color: AppTheme.textLight),
              ),
            ]),
            const SizedBox(height: 24),
            _buildSection('Informations', [
              _buildInfoTile(Icons.sms, 'Protocole d\'alerte', 'SMS (GSM)'),
              _buildInfoTile(Icons.location_on, 'Localisation', 'GPS'),
              _buildInfoTile(Icons.sensors, 'Détection', 'Accéléromètre'),
              _buildInfoTile(Icons.phone_android, 'Plateforme', 'Android & iOS'),
            ]),
            const SizedBox(height: 24),
            _buildSection('Compte', [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.delete_forever, color: AppTheme.accent),
                title: const Text('Réinitialiser le compte',
                    style: TextStyle(color: AppTheme.accent)),
                subtitle: const Text('Supprime toutes vos données'),
                onTap: _reinitialiserCompte,
              ),
            ]),
            const SizedBox(height: 32),
            Center(
              child: Text(
                'AlertGeste v1.0.0\nButembo, RDC',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.textLight.withOpacity(0.6)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String titre, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titre,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: AppTheme.primary,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    Function(String)? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String valeur) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppTheme.secondary),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(color: AppTheme.textLight)),
          const Spacer(),
          Text(valeur,
              style: const TextStyle(
                  fontWeight: FontWeight.w600, color: AppTheme.primary)),
        ],
      ),
    );
  }
}
