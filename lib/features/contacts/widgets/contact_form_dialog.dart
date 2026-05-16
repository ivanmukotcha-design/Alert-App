import 'package:flutter/material.dart';
import '../../../app_theme.dart';
import '../../../core/models/contact.dart';

class ContactFormDialog extends StatefulWidget {
  final Contact? contact;

  const ContactFormDialog({super.key, this.contact});

  @override
  State<ContactFormDialog> createState() => _ContactFormDialogState();
}

class _ContactFormDialogState extends State<ContactFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nomController;
  late TextEditingController _telController;
  String _relation = 'Famille';

  final List<String> _relations = ['Famille', 'Ami(e)', 'Voisin(e)', 'Autre'];

  @override
  void initState() {
    super.initState();
    _nomController = TextEditingController(text: widget.contact?.nom ?? '');
    _telController =
        TextEditingController(text: widget.contact?.telephone ?? '');
    _relation = widget.contact?.relation ?? 'Famille';
  }

  @override
  void dispose() {
    _nomController.dispose();
    _telController.dispose();
    super.dispose();
  }

  void _sauvegarder() {
    if (!_formKey.currentState!.validate()) return;
    final contact = Contact(
      id: widget.contact?.id,
      nom: _nomController.text.trim(),
      telephone: _telController.text.trim(),
      relation: _relation,
    );
    Navigator.pop(context, contact);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        widget.contact == null ? 'Ajouter un contact' : 'Modifier le contact',
        style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold),
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nomController,
              decoration: const InputDecoration(
                labelText: 'Nom',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (v) => v!.isEmpty ? 'Champ obligatoire' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _telController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Téléphone',
                prefixIcon: Icon(Icons.phone_outlined),
                hintText: '+243...',
              ),
              validator: (v) => v!.isEmpty ? 'Champ obligatoire' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _relation,
              decoration: const InputDecoration(
                labelText: 'Relation',
                prefixIcon: Icon(Icons.people_outline),
              ),
              items: _relations
                  .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                  .toList(),
              onChanged: (v) => setState(() => _relation = v!),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          onPressed: _sauvegarder,
          child: const Text('Sauvegarder'),
        ),
      ],
    );
  }
}
