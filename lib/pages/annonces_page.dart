
import 'package:flutter/material.dart';
import '../services/base_de_donnees.dart';

class AnnoncesPage extends StatefulWidget {
  const AnnoncesPage({super.key});

  @override
  State<AnnoncesPage> createState() => _AnnoncesPageState();
}

class _AnnoncesPageState extends State<AnnoncesPage> {
  final _formKey = GlobalKey<FormState>();
  final _titre = TextEditingController();
  final _message = TextEditingController();

  List<Map<String, dynamic>> _annonces = [];
  bool _chargement = true;

  @override
  void initState() {
    super.initState();
    _chargerAnnonces();
  }

  @override
  void dispose() {
    _titre.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _chargerAnnonces() async {
    final db = await BaseDeDonnees.database;
    final donnees = await db.query('annonces', orderBy: 'id DESC');

    if (!mounted) return;
    setState(() {
      _annonces = donnees;
      _chargement = false;
    });
  }

  Future<void> _enregistrer() async {
    if (!_formKey.currentState!.validate()) return;

    final db = await BaseDeDonnees.database;

    await db.insert('annonces', {
      'titre': _titre.text.trim(),
      'message': _message.text.trim(),
      'date': DateTime.now().toIso8601String(),
      'synchronise': 0,
    });

    _titre.clear();
    _message.clear();

    await _chargerAnnonces();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Annonce publiée avec succès')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des annonces'),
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
                      'Publier une annonce',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _titre,
                      decoration: const InputDecoration(
                        labelText: 'Titre de l’annonce',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                              ? 'Saisis un titre'
                              : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _message,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        labelText: 'Contenu de l’annonce',
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                              ? 'Saisis le contenu'
                              : null,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _enregistrer,
                      icon: const Icon(Icons.send),
                      label: const Text('Publier'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'Annonces publiées (${_annonces.length})',
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          if (_chargement)
            const Center(child: CircularProgressIndicator())
          else if (_annonces.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(18),
                child: Text('Aucune annonce publiée.'),
              ),
            )
          else
            ..._annonces.map((annonce) {
              final date = DateTime.tryParse(
                annonce['date'] as String? ?? '',
              );

              final dateTexte = date == null
                  ? ''
                  : '${date.day.toString().padLeft(2, '0')}/'
                    '${date.month.toString().padLeft(2, '0')}/'
                    '${date.year}';

              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.campaign),
                  ),
                  title: Text(annonce['titre'] as String),
                  subtitle: Text(
                    '${annonce['message']}\n$dateTexte',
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
