import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/color.dart';
import '../controllers/profile_controller.dart';
import '../providers/reference_provider.dart';

class CompleteProfileScreen extends ConsumerStatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  ConsumerState<CompleteProfileScreen> createState() =>
      _CompleteProfileScreenState();
}

class _CompleteProfileScreenState
    extends ConsumerState<CompleteProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nomCtrl = TextEditingController();
  final _prenomCtrl = TextEditingController();

  String _userType = 'ETUDIANT';
  String? _etablissementId;
  String? _filiereId;
  String? _niveauId;

  // 🔹 Nom court établissement (évite overflow)
  String _shortEtablissementName(String name) {
    if (name.contains('Polytechnique')) return 'ENSPD';
    if (name.contains('Sciences Économiques')) return 'ESSEC';
    return name.length > 20 ? '${name.substring(0, 20)}…' : name;
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(profileControllerProvider);
    final etablissementsAsync = ref.watch(etablissementsProvider);

    ref.listen(profileControllerProvider, (_, next) {
      if (next is AsyncData) {
        Navigator.pushReplacementNamed(context, '/home');
      } else if (next is AsyncError) {
        _showError(next.error.toString());
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 24),

                // 🔷 LOGO
                Container(
                  height: 90,
                  width: 90,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Image.asset(
                      'assets/images/logo.png',
                      height: 55,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                const Text(
                  'Compléter votre profil',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),

                const SizedBox(height: 6),

                const Text(
                  'Ces informations sont nécessaires pour participer aux votes',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),

                const SizedBox(height: 32),

                // 🧱 CARD FORM
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        _buildInput(
                          controller: _nomCtrl,
                          label: 'Nom',
                          icon: Icons.person_outline,
                        ),

                        const SizedBox(height: 16),

                        _buildInput(
                          controller: _prenomCtrl,
                          label: 'Prénom',
                          icon: Icons.person,
                        ),

                        const SizedBox(height: 24),

                        _buildUserTypeSelector(),

                        const SizedBox(height: 20),

                        // ===== ÉTABLISSEMENT =====
                        etablissementsAsync.when(
                          data: (etabs) => _buildDropdown(
                            label: 'Établissement',
                            icon: Icons.school_outlined,
                            value: _etablissementId,
                            items: etabs
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e.id,
                                    child: Text(
                                      _shortEtablissementName(e.nom),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              setState(() {
                                _etablissementId = v;
                                _filiereId = null;
                                _niveauId = null;
                              });
                            },
                          ),
                          loading: () => const Padding(
                            padding: EdgeInsets.all(12),
                            child: CircularProgressIndicator(),
                          ),
                          error: (_, __) =>
                              _errorText('Erreur chargement établissements'),
                        ),

                        // ===== FILIÈRE =====
                        if (_userType == 'ETUDIANT' &&
                            _etablissementId != null) ...[
                          const SizedBox(height: 20),
                          ref
                              .watch(
                                  filieresProvider(_etablissementId!))
                              .when(
                                data: (filieres) => _buildDropdown(
                                  label: 'Filière',
                                  icon: Icons.category_outlined,
                                  value: _filiereId,
                                  items: filieres
                                      .map(
                                        (f) => DropdownMenuItem(
                                          value: f.id,
                                          child: Text(
                                            f.nom,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) {
                                    setState(() {
                                      _filiereId = v;
                                      _niveauId = null;
                                    });
                                  },
                                ),
                                loading: () => const Padding(
                                  padding: EdgeInsets.all(12),
                                  child: CircularProgressIndicator(),
                                ),
                                error: (_, __) =>
                                    _errorText('Erreur chargement filières'),
                              ),
                        ],

                        // ===== NIVEAU =====
                        if (_userType == 'ETUDIANT' &&
                            _filiereId != null) ...[
                          const SizedBox(height: 20),
                          ref
                              .watch(niveauxProvider(_filiereId!))
                              .when(
                                data: (niveaux) => _buildDropdown(
                                  label: 'Niveau',
                                  icon: Icons.layers_outlined,
                                  value: _niveauId,
                                  items: niveaux
                                      .map(
                                        (n) => DropdownMenuItem(
                                          value: n.id,
                                          child: Text(
                                            n.code,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) =>
                                      setState(() => _niveauId = v),
                                ),
                                loading: () => const Padding(
                                  padding: EdgeInsets.all(12),
                                  child: CircularProgressIndicator(),
                                ),
                                error: (_, __) =>
                                    _errorText('Erreur chargement niveaux'),
                              ),
                        ],

                        const SizedBox(height: 32),

                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: profileState is AsyncLoading
                                ? null
                                : _submitProfile,
                            child: profileState is AsyncLoading
                                ? const CircularProgressIndicator(
                                    color: Colors.white,
                                  )
                                : const Text(
                                    'Valider mon profil',
                                    style: TextStyle(fontSize: 16),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ===================== LOGIC =====================

  void _submitProfile() {
    if (!_formKey.currentState!.validate()) return;

    if (_etablissementId == null) {
      _showError('Veuillez sélectionner un établissement');
      return;
    }

    if (_userType == 'ETUDIANT' &&
        (_filiereId == null || _niveauId == null)) {
      _showError('Veuillez compléter filière et niveau');
      return;
    }

    ref.read(profileControllerProvider.notifier).createProfile(
          nom: _nomCtrl.text.trim(),
          prenom: _prenomCtrl.text.trim(),
          userType: _userType,
          etablissementId: _etablissementId!,
          filiereId: _userType == 'ETUDIANT' ? _filiereId : null,
          niveauId: _userType == 'ETUDIANT' ? _niveauId : null,
        );
      Navigator.pushReplacementNamed(context, '/home');
  }

  // ===================== UI HELPERS =====================

  Widget _buildInput({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextFormField(
      controller: controller,
      validator: (v) =>
          v == null || v.isEmpty ? 'Champ obligatoire' : null,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: AppColors.background,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _buildUserTypeSelector() {
    return DropdownButtonFormField<String>(
      isExpanded: true,
      value: _userType,
      decoration: const InputDecoration(
        labelText: 'Type d’utilisateur',
        prefixIcon: Icon(Icons.badge_outlined),
      ),
      items: const [
        DropdownMenuItem(value: 'ETUDIANT', child: Text('Étudiant')),
        DropdownMenuItem(
          value: 'ADMIN_ETABLISSEMENT',
          child: Text('Administrateur'),
        ),
      ],
      onChanged: (v) {
        setState(() {
          _userType = v!;
          _filiereId = null;
          _niveauId = null;
        });
      },
    );
  }

  Widget _buildDropdown({
    required String label,
    required IconData icon,
    required String? value,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      isExpanded: true, // 🔥 FIX OVERFLOW
      value: value,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: AppColors.background,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      items: items,
      onChanged: onChanged,
      validator: (v) => v == null ? 'Champ obligatoire' : null,
    );
  }

  Widget _errorText(String text) {
    return Text(
      text,
      style: const TextStyle(color: AppColors.error),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
      ),
    );
  }
}
