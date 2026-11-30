
import 'package:flutter/material.dart';
import '../services/base_de_donnees.dart';

class ClassesPage extends StatefulWidget {
  const ClassesPage({super.key});

  @override
  State<ClassesPage> createState() => _ClassesPageState();
}

class _ClassesPageState extends State<ClassesPage> {
  final _formKey = GlobalKey<FormState>();
  final _nom = TextEditingController();
  final _niveau = TextEditingController();

  List<Map<String, dynamic>> _classes = [];
  bool _chargement = true;

  @override
  void initState() {
    super.initState();
    _chargerClasses();
  }

  @override
  void dispose() {
    _nom.dispose();
    _niveau.dispose();
    super.dispose();
  }

  Future<void> _chargerClasses() async {
    final db = await BaseDeDonnees.database;
    final donnees = await db.query('classes', orderBy: 'nom ASC');

    if (!mounted) return;
    setState(() {
      _classes = donnees;
      _chargement = false;
    });
  }

  Future<void> _ajouterClasse() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final db = await BaseDeDonnees.database;

      await db.insert('classes', {
        'nom': _nom.text.trim(),
        'niveau': _niveau.text.trim(),
        'synchronise': 0,
      });

      _nom.clear();
      _niveau.clear();

      await _chargerClasses();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Classe enregistrée avec succès')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cette classe existe déjà.')),
      );
    }
  }

  Future<Map<String, int>> _effectifs(String classe) async {
    final db = await BaseDeDonnees.database;

    final eleves = await db.query(
      'eleves',
      where: 'classe = ?',
      whereArgs: [classe],
    );

    int filles = 0;
    int garcons = 0;

    for (final eleve in eleves) {
      if (eleve['sexe'] == 'Féminin') filles++;
      if (eleve['sexe'] == 'Masculin') garcons++;
    }

    return {
      'total': eleves.length,
      'filles': filles,
      'garcons': garcons,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des classes'),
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
                  children: [
                    const Text(
                      'Ajouter une classe',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _nom,
                      decoration: const InputDecoration(
                        labelText: 'Nom de la classe',
                        hintText: 'Exemple : 6e A, CM2, Terminale C',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                              ? 'Saisis le nom de la classe'
                              : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _niveau,
                      decoration: const InputDecoration(
                        labelText: 'Niveau ou cycle',
                        hintText: 'Exemple : Primaire, Collège, Lycée',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _ajouterClasse,
                        icon: const Icon(Icons.add),
                        label: const Text('Enregistrer la classe'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'Liste des classes (${_classes.length})',
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          if (_chargement)
            const Center(child: CircularProgressIndicator())
          else if (_classes.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(18),
                child: Text('Aucune classe enregistrée.'),
              ),
            )
          else
            ..._classes.map((classe) {
              return FutureBuilder<Map<String, int>>(
                future: _effectifs(classe['nom'] as String),
                builder: (context, snapshot) {
                  final effectifs = snapshot.data ??
                      {'total': 0, 'filles': 0, 'garcons': 0};

                  return Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.class_outlined),
                      ),
                      title: Text(classe['nom'] as String),
                      subtitle: Text(
                        '${classe['niveau'] ?? ''}\n'
                        'Effectif : ${effectifs['total']} élèves\n'
                        'Filles : ${effectifs['filles']} | '
                        'Garçons : ${effectifs['garcons']}',
                      ),
                      isThreeLine: true,
                    ),
                  );
                },
              );
            }),
        ],
      ),
    );
  }
}
