
import 'package:flutter/material.dart';
import '../services/base_de_donnees.dart';

class AppelParentsPage extends StatefulWidget {
  const AppelParentsPage({super.key});

  @override
  State<AppelParentsPage> createState() => _AppelParentsPageState();
}

class _AppelParentsPageState extends State<AppelParentsPage> {
  final _formKey = GlobalKey<FormState>();
  final _motif = TextEditingController();
  final _compteRendu = TextEditingController();

  List<Map<String, dynamic>> _eleves = [];
  List<Map<String, dynamic>> _appels = [];
  String? _matricule;
  bool _chargement = true;

  @override
  void initState() {
    super.initState();
    _chargerDonnees();
  }

  @override
  void dispose() {
    _motif.dispose();
    _compteRendu.dispose();
    super.dispose();
  }

  Future<void> _chargerDonnees() async {
    final eleves = await BaseDeDonnees.lireEleves();
    final db = await BaseDeDonnees.database;
    final appels = await db.query('appels_parents', orderBy: 'id DESC');

    if (!mounted) return;
    setState(() {
      _eleves = eleves;
      _appels = appels;
      _chargement = false;
    });
  }

  Future<void> _enregistrer() async {
    if (!_formKey.currentState!.validate()) return;

    if (_matricule == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choisis un élève.')),
      );
      return;
    }

    final eleve = _eleves.firstWhere(
      (e) => e['matricule'] == _matricule,
    );

    final db = await BaseDeDonnees.database;

    await db.insert('appels_parents', {
      'matriculeEleve': _matricule,
      'telephone': eleve['telephoneParent'] ?? '',
      'motif': _motif.text.trim(),
      'compteRendu': _compteRendu.text.trim(),
      'date': DateTime.now().toIso8601String(),
      'synchronise': 0,
    });

    _motif.clear();
    _compteRendu.clear();

    await _chargerDonnees();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Appel enregistré avec succès')),
    );
  }

  String _nomEleve(String matricule) {
    final resultat = _eleves.where(
      (e) => e['matricule'] == matricule,
    );

    if (resultat.isEmpty) return matricule;

    return '${resultat.first['nom']} ${resultat.first['prenom']}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Appel des parents'),
        backgroundColor: const Color(0xFF174A83),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Enregistrer un appel',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _matricule,
                      decoration: const InputDecoration(
                        labelText: 'Élève',
                        border: OutlineInputBorder(),
                      ),
                      items: _eleves.map((eleve) {
                        final matricule = eleve['matricule'] as String;
                        return DropdownMenuItem(
                          value: matricule,
                          child: Text(
                            '${eleve['nom']} ${eleve['prenom']}',
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() => _matricule = value);
                      },
                    ),
                    if (_matricule != null) ...[
                      const SizedBox(height: 10),
                      Builder(
                        builder: (context) {
                          final eleve = _eleves.firstWhere(
                            (e) => e['matricule'] == _matricule,
                          );
                          return Text(
                            'Téléphone du parent : '
                            '${eleve['telephoneParent'] ?? 'Non renseigné'}',
                          );
                        },
                      ),
                    ],
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _motif,
                      decoration: const InputDecoration(
                        labelText: 'Motif de l’appel',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                              ? 'Saisis le motif'
                              : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _compteRendu,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Compte rendu de la conversation',
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _eleves.isEmpty ? null : _enregistrer,
                      icon: const Icon(Icons.call),
                      label: const Text('Enregistrer l’appel'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'Historique des appels (${_appels.length})',
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          if (_chargement)
            const Center(child: CircularProgressIndicator())
          else if (_appels.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(18),
                child: Text('Aucun appel enregistré.'),
              ),
            )
          else
            ..._appels.map((appel) {
              final date = DateTime.tryParse(
                appel['date'] as String? ?? '',
              );

              final dateTexte = date == null
                  ? ''
                  : '${date.day.toString().padLeft(2, '0')}/'
                    '${date.month.toString().padLeft(2, '0')}/'
                    '${date.year}';

              final matricule = appel['matriculeEleve'] as String;

              return Card(
                child: ListTile(
                  leading: const Icon(Icons.call_outlined),
                  title: Text(_nomEleve(matricule)),
                  subtitle: Text(
                    'Téléphone : ${appel['telephone']}\n'
                    'Motif : ${appel['motif']}\n'
                    'Date : $dateTexte\n'
                    'Compte rendu : ${appel['compteRendu']}',
                  ),
                  isThreeLine: true,
                ),
              );
            }),
        ],
      ),
    );
  }
}
