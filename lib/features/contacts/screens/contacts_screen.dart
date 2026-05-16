import 'package:flutter/material.dart';
import '../../../app_theme.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/models/contact.dart';
import '../widgets/contact_form_dialog.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  List<Contact> _contacts = [];

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    final contacts = await DatabaseHelper.instance.getContacts();
    if (!mounted) return;
    setState(() => _contacts = contacts);
  }

  Future<void> _ajouterContact() async {
    final result = await showDialog<Contact>(
      context: context,
      builder: (_) => const ContactFormDialog(),
    );
    if (result != null) {
      await DatabaseHelper.instance.insertContact(result);
      _charger();
    }
  }

  Future<void> _modifierContact(Contact contact) async {
    final result = await showDialog<Contact>(
      context: context,
      builder: (_) => ContactFormDialog(contact: contact),
    );
    if (result != null) {
      await DatabaseHelper.instance.updateContact(result);
      _charger();
    }
  }

  Future<void> _supprimerContact(Contact contact) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Supprimer ce contact ?'),
        content: Text('${contact.nom} sera retiré de vos contacts de confiance.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer',
                style: TextStyle(color: AppTheme.accent)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await DatabaseHelper.instance.deleteContact(contact.id!);
      _charger();
    }
  }

  Color _relationColor(String relation) {
    switch (relation) {
      case 'Famille':
        return AppTheme.secondary;
      case 'Ami(e)':
        return AppTheme.success;
      case 'Voisin(e)':
        return AppTheme.warning;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contacts de confiance'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _ajouterContact,
          ),
        ],
      ),
      body: _contacts.isEmpty
          ? _buildEmpty()
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _contacts.length,
              itemBuilder: (_, i) => _buildContactCard(_contacts[i]),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _ajouterContact,
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.person_add, color: Colors.white),
        label: const Text('Ajouter', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text(
            'Aucun contact de confiance',
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textLight),
          ),
          const SizedBox(height: 8),
          const Text(
            'Ajoutez des proches qui recevront\nvos alertes en cas de danger.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.textLight),
          ),
        ],
      ),
    );
  }

  Widget _buildContactCard(Contact contact) {
    final color = _relationColor(contact.relation);
    return Container(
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
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.15),
          child: Text(
            contact.nom[0].toUpperCase(),
            style: TextStyle(
                color: color, fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ),
        title: Text(
          contact.nom,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Text(contact.telephone,
                style: const TextStyle(color: AppTheme.textLight)),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                contact.relation,
                style: TextStyle(
                    color: color, fontSize: 11, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'modifier') _modifierContact(contact);
            if (value == 'supprimer') _supprimerContact(contact);
          },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'modifier', child: Text('Modifier')),
            const PopupMenuItem(
              value: 'supprimer',
              child: Text('Supprimer', style: TextStyle(color: AppTheme.accent)),
            ),
          ],
        ),
      ),
    );
  }
}
