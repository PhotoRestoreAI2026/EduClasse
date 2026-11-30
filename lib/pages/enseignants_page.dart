
import 'package:flutter/material.dart';
import '../services/base_de_donnees.dart';

class EnseignantsPage extends StatefulWidget {
  const EnseignantsPage({super.key});

  @override
  State<EnseignantsPage> createState() => _EnseignantsPageState();
}

class _EnseignantsPageState extends State<EnseignantsPage> {
  final _formKey = GlobalKey<FormState>();
  final _nom = TextEditingController();
  final _prenom = TextEditingController();
  final _telephone = TextEditingController();
  final _matieres = TextEditingController();
  final _classes = TextEditingController();

  List<Map<String, dynamic>> _enseignants = [];
  bool _chargement = true;

  @override
  void initState() {
    super.initState();
    _chargerEnseignants();
  }

  @override
  void dispose() {
    _nom.dispose();
    _prenom.dispose();
    _telephone.dispose();
    _matieres.dispose();
    _classes.dispose();
    super.dispose();
  }

  Future<void> _chargerEnseignants() async {
    final db = await BaseDeDonnees.database;
    final donnees = await db.query('enseignants', orderBy: 'nom ASC');

    if (!mounted) return;
    setState(() {
      _enseignants = donnees;
      _chargement = false;
    });
  }

  Future<void> _enregistrer() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final db = await BaseDeDonnees.database;

      await db.insert('enseignants', {
        'nom': _nom.text.trim(),
        'prenom': _prenom.text.trim(),
        'telephone': _telephone.text.trim(),
        'matieres': _matieres.text.trim(),
        'classes': _classes.text.trim(),
        'synchronise': 0,
      });

      _nom.clear();
      _prenom.clear();
      _telephone.clear();
      _matieres.clear();
      _classes.clear();

      await _chargerEnseignants();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enseignant enregistré avec succès')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erreur lors de l’enregistrement.')),
      );
    }
  }

  Widget _champ(
    String titre,
    TextEditingController controleur, {
    TextInputType type = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controleur,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: titre,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Ce champ est obligatoire';
          }
          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des professeurs'),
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
                      'Ajouter un enseignant',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _champ('Nom', _nom),
                    _champ('Prénom', _prenom),
                    _champ(
                      'Téléphone',
                      _telephone,
                      type: TextInputType.phone,
                    ),
                    _champ('Matières enseignées', _matieres),
                    _champ('Classes attribuées', _classes),
                    FilledButton.icon(
                      onPressed: _enregistrer,
                      icon: const Icon(Icons.save),
                      label: const Text('Enregistrer'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'Liste des enseignants (${_enseignants.length})',
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          if (_chargement)
            const Center(child: CircularProgressIndicator())
          else if (_enseignants.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(18),
                child: Text('Aucun enseignant enregistré.'),
              ),
            )
          else
            ..._enseignants.map((enseignant) {
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.school),
                  ),
                  title: Text(
                    '${enseignant['nom']} ${enseignant['prenom']}',
                  ),
                  subtitle: Text(
                    'Téléphone : ${enseignant['telephone']}\n'
                    'Matières : ${enseignant['matieres']}\n'
                    'Classes : ${enseignant['classes']}',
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
