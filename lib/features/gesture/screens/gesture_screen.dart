import 'package:flutter/material.dart';
import '../../../app_theme.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/models/geste_profil.dart';
import '../../../core/services/background_service.dart';
import '../../../core/services/gesture_service.dart';

class GestureScreen extends StatefulWidget {
  const GestureScreen({super.key});

  @override
  State<GestureScreen> createState() => _GestureScreenState();
}

class _GestureScreenState extends State<GestureScreen>
    with SingleTickerProviderStateMixin {
  final GestureService _gestureService = GestureService();
  GesteProfil? _profilActuel;

  int _etape = 0; // 0=accueil, 1=enregistrement, 2=succès
  int _essaiActuel = 0;
  static const int _nbEssais = 3;
  bool _enregistrementEnCours = false;
  double _magnitudeActuelle = 0;
  double _progression = 0;

  final List<GesteProfil> _profils = [];

  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _chargerProfil();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _shakeAnimation = Tween<double>(begin: -4, end: 4).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.easeInOut),
    );
  }

  Future<void> _chargerProfil() async {
    final profil = await DatabaseHelper.instance.getGesteProfil();
    if (!mounted) return;
    setState(() => _profilActuel = profil);
  }

  Future<void> _demarrerEssai() async {
    setState(() {
      _enregistrementEnCours = true;
      _magnitudeActuelle = 0;
      _progression = 0;
    });

    // Compte à rebours 3..2..1
    for (int i = 3; i > 0; i--) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Préparez-vous... $i'),
          duration: const Duration(milliseconds: 900),
          behavior: SnackBarBehavior.floating,
        ),
      );
      await Future.delayed(const Duration(seconds: 1));
    }

    // Enregistrer pendant 2 secondes
    final profil = await _gestureService.enregistrerGeste(
      durationMs: 2000,
      onMagnitude: (m) {
        if (!mounted) return;
        setState(() {
          _magnitudeActuelle = m;
          _progression = (_progression + 0.05).clamp(0.0, 1.0);
        });
      },
    );

    _profils.add(profil);

    if (!mounted) return;
    setState(() {
      _enregistrementEnCours = false;
      _essaiActuel++;
    });

    if (_essaiActuel >= _nbEssais) {
      await _finaliserEnregistrement();
    }
  }

  Future<void> _finaliserEnregistrement() async {
    // Calculer la moyenne des profils
    final double seuilMin =
        _profils.map((p) => p.seuilMin).reduce((a, b) => a + b) / _profils.length;
    final double seuilMax =
        _profils.map((p) => p.seuilMax).reduce((a, b) => a + b) / _profils.length;

    final profilFinal = GesteProfil(
      seuilMin: seuilMin,
      seuilMax: seuilMax,
      axeDetection: 'XYZ',
      fenetreTempsMs: 1500,
      nbRepetitions: 3,
      estEnregistre: true,
    );

    await DatabaseHelper.instance.insertGesteProfil(profilFinal);
    BackgroundService.reloadProfil();

    if (!mounted) return;
    setState(() {
      _profilActuel = profilFinal;
      _etape = 2;
    });
  }

  void _reinitialiser() {
    setState(() {
      _etape = 0;
      _essaiActuel = 0;
      _profils.clear();
    });
  }

  @override
  void dispose() {
    _gestureService.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon geste de détresse'),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    switch (_etape) {
      case 1:
        return _buildEnregistrement();
      case 2:
        return _buildSucces();
      default:
        return _buildAccueil();
    }
  }

  Widget _buildAccueil() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 20),
          AnimatedBuilder(
            animation: _shakeAnimation,
            builder: (_, child) => Transform.translate(
              offset: Offset(_shakeAnimation.value, 0),
              child: child,
            ),
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.smartphone,
                  size: 60, color: AppTheme.primary),
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'Entraînez votre geste',
            style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.primary),
          ),
          const SizedBox(height: 12),
          const Text(
            'Vous allez secouer votre téléphone 3 fois pour enregistrer votre geste de détresse. Ce geste sera celui que vous utiliserez en cas de danger.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.textLight, fontSize: 14, height: 1.6),
          ),
          const SizedBox(height: 32),
          if (_profilActuel?.estEnregistre == true) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.success.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.success.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: AppTheme.success),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Geste déjà enregistré. Vous pouvez le réentraîner.',
                      style: TextStyle(color: AppTheme.success, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
          _buildEtapeItem('1', 'Tenez votre téléphone fermement'),
          _buildEtapeItem('2', 'Secouez-le brusquement 3 fois'),
          _buildEtapeItem('3', 'Répétez l\'opération 3 fois'),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => setState(() => _etape = 1),
              icon: const Icon(Icons.play_arrow),
              label: Text(_profilActuel?.estEnregistre == true
                  ? 'Réentraîner le geste'
                  : 'Commencer l\'entraînement'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEtapeItem(String num, String texte) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: const BoxDecoration(
              color: AppTheme.primary,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(num,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13)),
            ),
          ),
          const SizedBox(width: 12),
          Text(texte,
              style: const TextStyle(fontSize: 14, color: AppTheme.textDark)),
        ],
      ),
    );
  }

  Widget _buildEnregistrement() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Essai $_essaiActuel / $_nbEssais',
            style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primary),
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: _essaiActuel / _nbEssais,
            backgroundColor: Colors.grey.shade200,
            color: AppTheme.primary,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 40),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _enregistrementEnCours
                  ? AppTheme.accent.withOpacity(0.15)
                  : AppTheme.primary.withOpacity(0.1),
              border: Border.all(
                color: _enregistrementEnCours ? AppTheme.accent : AppTheme.primary,
                width: 3,
              ),
            ),
            child: Center(
              child: Icon(
                _enregistrementEnCours ? Icons.sensors : Icons.smartphone,
                size: 60,
                color: _enregistrementEnCours ? AppTheme.accent : AppTheme.primary,
              ),
            ),
          ),
          const SizedBox(height: 24),
          if (_enregistrementEnCours) ...[
            Text(
              'Secouez maintenant !',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.accent),
            ),
            const SizedBox(height: 12),
            Text(
              'Magnitude : ${_magnitudeActuelle.toStringAsFixed(1)} m/s²',
              style: const TextStyle(color: AppTheme.textLight),
            ),
          ] else ...[
            Text(
              _essaiActuel < _nbEssais
                  ? 'Prêt pour l\'essai ${_essaiActuel + 1}'
                  : 'Enregistrement terminé',
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primary),
            ),
          ],
          const SizedBox(height: 32),
          if (!_enregistrementEnCours && _essaiActuel < _nbEssais)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _demarrerEssai,
                child: Text('Enregistrer l\'essai ${_essaiActuel + 1}'),
              ),
            ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: _reinitialiser,
            child: const Text('Annuler'),
          ),
        ],
      ),
    );
  }

  Widget _buildSucces() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: AppTheme.success.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_circle,
                size: 72, color: AppTheme.success),
          ),
          const SizedBox(height: 28),
          const Text(
            'Geste enregistré !',
            style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: AppTheme.success),
          ),
          const SizedBox(height: 12),
          const Text(
            'Votre geste de détresse a été enregistré avec succès. Il sera maintenant surveillé en permanence lorsque la surveillance est activée.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.textLight, height: 1.6),
          ),
          const SizedBox(height: 32),
          if (_profilActuel != null) ...[
            _buildProfilDetail('Seuil min', '${_profilActuel!.seuilMin.toStringAsFixed(1)} m/s²'),
            _buildProfilDetail('Seuil max', '${_profilActuel!.seuilMax.toStringAsFixed(1)} m/s²'),
            _buildProfilDetail('Fenêtre', '${_profilActuel!.fenetreTempsMs} ms'),
            _buildProfilDetail('Répétitions', '${_profilActuel!.nbRepetitions}x'),
          ],
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Retour au tableau de bord'),
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: _reinitialiser,
            child: const Text('Réentraîner le geste'),
          ),
        ],
      ),
    );
  }

  Widget _buildProfilDetail(String label, String valeur) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.textLight)),
          Text(valeur,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, color: AppTheme.primary)),
        ],
      ),
    );
  }
}
