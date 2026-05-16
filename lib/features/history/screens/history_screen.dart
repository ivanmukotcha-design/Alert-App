import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../app_theme.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/models/alerte.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Alerte> _alertes = [];

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    final alertes = await DatabaseHelper.instance.getAlertes();
    if (!mounted) return;
    setState(() => _alertes = alertes);
  }

  Future<void> _supprimerAlerte(Alerte alerte) async {
    await DatabaseHelper.instance.deleteAlerte(alerte.id!);
    _charger();
  }

  Color _statutColor(String statut) {
    switch (statut) {
      case 'envoyee':
        return AppTheme.success;
      case 'annulee':
        return AppTheme.warning;
      default:
        return AppTheme.accent;
    }
  }

  IconData _statutIcon(String statut) {
    switch (statut) {
      case 'envoyee':
        return Icons.check_circle_outline;
      case 'annulee':
        return Icons.cancel_outlined;
      default:
        return Icons.error_outline;
    }
  }

  String _statutLabel(String statut) {
    switch (statut) {
      case 'envoyee':
        return 'Envoyée';
      case 'annulee':
        return 'Annulée';
      default:
        return 'Échouée';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique des alertes'),
        actions: [
          if (_alertes.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              tooltip: 'Tout effacer',
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Effacer tout l\'historique ?'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Annuler')),
                      TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Effacer',
                              style: TextStyle(color: AppTheme.accent))),
                    ],
                  ),
                );
                if (confirm == true) {
                  for (final a in _alertes) {
                    await DatabaseHelper.instance.deleteAlerte(a.id!);
                  }
                  _charger();
                }
              },
            ),
        ],
      ),
      body: _alertes.isEmpty ? _buildEmpty() : _buildListe(),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text(
            'Aucune alerte dans l\'historique',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.textLight),
          ),
          const SizedBox(height: 8),
          const Text(
            'Vos alertes envoyées apparaîtront ici.',
            style: TextStyle(color: AppTheme.textLight),
          ),
        ],
      ),
    );
  }

  Widget _buildListe() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _alertes.length,
      itemBuilder: (_, i) => _buildAlerteCard(_alertes[i]),
    );
  }

  Widget _buildAlerteCard(Alerte alerte) {
    final color = _statutColor(alerte.statut);
    final dateFormat = DateFormat('dd/MM/yyyy à HH:mm');

    return Dismissible(
      key: Key(alerte.id.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppTheme.accent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => _supprimerAlerte(alerte),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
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
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(_statutIcon(alerte.statut), color: color, size: 20),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _statutLabel(alerte.statut),
                      style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                          fontSize: 12),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    dateFormat.format(alerte.horodatage),
                    style: const TextStyle(
                        color: AppTheme.textLight, fontSize: 12),
                  ),
                ],
              ),
              if (alerte.statut == 'envoyee') ...[
                const SizedBox(height: 10),
                const Divider(height: 1),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined,
                        size: 16, color: AppTheme.textLight),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${alerte.latitude.toStringAsFixed(5)}, '
                        '${alerte.longitude.toStringAsFixed(5)}',
                        style: const TextStyle(
                            fontSize: 12, color: AppTheme.textLight),
                      ),
                    ),
                  ],
                ),
                if (alerte.contactsNotifies.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.people_outline,
                          size: 16, color: AppTheme.textLight),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          alerte.contactsNotifies,
                          style: const TextStyle(
                              fontSize: 12, color: AppTheme.textLight),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
