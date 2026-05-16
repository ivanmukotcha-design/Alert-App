import 'package:flutter/material.dart';
import '../../../app_theme.dart';

class StatusCard extends StatelessWidget {
  final bool surveillanceActive;
  final int nbContacts;
  final bool gesteEnregistre;
  final VoidCallback onToggle;

  const StatusCard({
    super.key,
    required this.surveillanceActive,
    required this.nbContacts,
    required this.gesteEnregistre,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: surveillanceActive
              ? [AppTheme.success, const Color(0xFF1E8449)]
              : [Colors.grey.shade400, Colors.grey.shade600],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (surveillanceActive ? AppTheme.success : Colors.grey)
                .withOpacity(0.4),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                surveillanceActive
                    ? Icons.sensors
                    : Icons.sensors_off_outlined,
                color: Colors.white,
                size: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      surveillanceActive
                          ? 'Surveillance ACTIVE'
                          : 'Surveillance INACTIVE',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      surveillanceActive
                          ? 'Votre geste est surveillé en permanence'
                          : 'Appuyez pour activer la protection',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.85),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: surveillanceActive,
                onChanged: (_) => onToggle(),
                activeColor: Colors.white,
                activeTrackColor: Colors.white.withOpacity(0.4),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _statItem(Icons.contacts, '$nbContacts', 'Contact(s)'),
              _statItem(
                Icons.gesture,
                gesteEnregistre ? '✓' : '✗',
                'Geste',
                color: gesteEnregistre ? Colors.white : Colors.orange.shade200,
              ),
              _statItem(Icons.sms, 'SMS', 'Protocole'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statItem(IconData icon, String value, String label,
      {Color? color}) {
    return Column(
      children: [
        Icon(icon, color: color ?? Colors.white, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color ?? Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.75),
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}
