
import 'package:flutter/material.dart';
import '../services/base_de_donnees.dart';

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final _formKey = GlobalKey<FormState>();
  final _matiere = TextEditingController();
  final _note = TextEditingController();

  List<Map<String, dynamic>> _eleves = [];
  List<Map<String, dynamic>> _notes = [];

  String? _matricule;
  String _trimestre = '1er trimestre';
  String _evaluation = 'Évaluation classique';
  int _bareme = 20;
  bool _chargement = true;

  final List<String> _evaluations = [
    'Évaluation classique',
    'Composition 1',
    'Composition 2',
    'Composition 3',
    'De passage',
    'Examen blanc 1',
    'Examen blanc 2',
  ];

  @override
  void initState() {
    super.initState();
    _chargerDonnees();
  }

  @override
  void dispose() {
    _matiere.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _chargerDonnees() async {
    final eleves = await BaseDeDonnees.lireEleves();
    final db = await BaseDeDonnees.database;
    final notes = await db.query('notes', orderBy: 'id DESC');

    if (!mounted) return;
    setState(() {
      _eleves = eleves;
      _notes = notes;
      _chargement = false;
    });
  }

  Future<void> _enregistrerNote() async {
    if (!_formKey.currentState!.validate()) return;

    if (_matricule == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choisis un élève.')),
      );
      return;
    }

    final valeur = double.tryParse(_note.text.replaceAll(',', '.'));
    if (valeur == null || valeur < 0 || valeur > _bareme) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('La note doit être comprise entre 0 et $_bareme.'),
        ),
      );
      return;
    }

    await BaseDeDonnees.ajouterNote({
      'matriculeEleve': _matricule,
      'matiere': _matiere.text.trim(),
      'valeur': valeur,
      'trimestre': _trimestre,
      'bareme': _bareme,
      'evaluation': _evaluation,
      'synchronise': 0,
    });

    _matiere.clear();
    _note.clear();

    await _chargerDonnees();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Note enregistrée avec succès')),
    );
  }

  String _nomEleve(String matricule) {
    final resultat = _eleves.where(
      (eleve) => eleve['matricule'] == matricule,
    );

    if (resultat.isEmpty) return matricule;

    return '${resultat.first['nom']} ${resultat.first['prenom']}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des notes'),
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
                      'Saisir une note',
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
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _matiere,
                      decoration: const InputDecoration(
                        labelText: 'Matière',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                              ? 'Saisis la matière'
                              : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _note,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Note obtenue',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                              ? 'Saisis la note'
                              : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      value: _bareme,
                      decoration: const InputDecoration(
                        labelText: 'Barème',
                        border: OutlineInputBorder(),
                      ),
                      items: [10, 20, 30, 50].map((valeur) {
                        return DropdownMenuItem(
                          value: valeur,
                          child: Text('Sur $valeur'),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _bareme = value);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _trimestre,
                      decoration: const InputDecoration(
                        labelText: 'Trimestre',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: '1er trimestre',
                          child: Text('1er trimestre'),
                        ),
                        DropdownMenuItem(
                          value: '2e trimestre',
                          child: Text('2e trimestre'),
                        ),
                        DropdownMenuItem(
                          value: '3e trimestre',
                          child: Text('3e trimestre'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _trimestre = value);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _evaluation,
                      decoration: const InputDecoration(
                        labelText: 'Type d’évaluation',
                        border: OutlineInputBorder(),
                      ),
                      items: _evaluations.map((valeur) {
                        return DropdownMenuItem(
                          value: valeur,
                          child: Text(valeur),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _evaluation = value);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _eleves.isEmpty ? null : _enregistrerNote,
                      icon: const Icon(Icons.save),
                      label: const Text('Enregistrer la note'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'Notes enregistrées (${_notes.length})',
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          if (_chargement)
            const Center(child: CircularProgressIndicator())
          else if (_notes.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(18),
                child: Text('Aucune note enregistrée.'),
              ),
            )
          else
            ..._notes.map((note) {
              final matricule = note['matriculeEleve'] as String;

              return Card(
                child: ListTile(
                  leading: const Icon(Icons.grade),
                  title: Text(_nomEleve(matricule)),
                  subtitle: Text(
                    '${note['matiere']} • ${note['evaluation']}\n'
                    '${note['trimestre']}',
                  ),
                  isThreeLine: true,
                  trailing: Text(
                    '${note['valeur']}/${note['bareme']}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
