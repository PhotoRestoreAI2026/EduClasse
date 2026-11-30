
import 'package:flutter/material.dart';
import '../services/base_de_donnees.dart';

class ElevesPage extends StatefulWidget {
  const ElevesPage({super.key});

  @override
  State<ElevesPage> createState() => _ElevesPageState();
}

class _ElevesPageState extends State<ElevesPage> {
  final _formKey = GlobalKey<FormState>();
  final _matricule = TextEditingController();
  final _nom = TextEditingController();
  final _prenom = TextEditingController();
  final _classe = TextEditingController();
  final _telephone = TextEditingController();

  String _sexe = 'Non renseigné';
  List<Map<String, dynamic>> _eleves = [];
  bool _chargement = true;

  @override
  void initState() {
    super.initState();
    _chargerEleves();
  }

  @override
  void dispose() {
    _matricule.dispose();
    _nom.dispose();
    _prenom.dispose();
    _classe.dispose();
    _telephone.dispose();
    super.dispose();
  }

  Future<void> _chargerEleves() async {
    final donnees = await BaseDeDonnees.lireEleves();
    if (!mounted) return;
    setState(() {
      _eleves = donnees;
      _chargement = false;
    });
  }

  Future<void> _enregistrer() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      await BaseDeDonnees.ajouterEleve({
        'matricule': _matricule.text.trim(),
        'nom': _nom.text.trim(),
        'prenom': _prenom.text.trim(),
        'classe': _classe.text.trim(),
        'telephoneParent': _telephone.text.trim(),
        'sexe': _sexe,
        'synchronise': 0,
      });

      _matricule.clear();
      _nom.clear();
      _prenom.clear();
      _classe.clear();
      _telephone.clear();

      setState(() {
        _sexe = 'Non renseigné';
      });

      await _chargerEleves();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Élève enregistré avec succès')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erreur : matricule déjà utilisé ou données invalides.'),
        ),
      );
    }
  }

  Widget _champ(
    String label,
    TextEditingController controller, {
    TextInputType type = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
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
        title: const Text('Gestion des élèves'),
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
                      'Inscription d’un élève',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _champ('Matricule', _matricule),
                    _champ('Nom', _nom),
                    _champ('Prénom', _prenom),
                    _champ('Classe', _classe),
                    _champ(
                      'Téléphone du parent',
                      _telephone,
                      type: TextInputType.phone,
                    ),
                    DropdownButtonFormField<String>(
                      value: _sexe,
                      decoration: const InputDecoration(
                        labelText: 'Sexe',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Non renseigné',
                          child: Text('Non renseigné'),
                        ),
                        DropdownMenuItem(
                          value: 'Masculin',
                          child: Text('Masculin'),
                        ),
                        DropdownMenuItem(
                          value: 'Féminin',
                          child: Text('Féminin'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _sexe = value);
                        }
                      },
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: _enregistrer,
                      icon: const Icon(Icons.save),
                      label: const Text('Enregistrer l’élève'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'Liste des élèves (${_eleves.length})',
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          if (_chargement)
            const Center(child: CircularProgressIndicator())
          else if (_eleves.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text('Aucun élève enregistré pour le moment.'),
              ),
            )
          else
            ..._eleves.map(
              (eleve) => Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.person),
                  ),
                  title: Text(
                    '${eleve['nom']} ${eleve['prenom']}',
                  ),
                  subtitle: Text(
                    'Matricule : ${eleve['matricule']}\n'
                    'Classe : ${eleve['classe']}',
                  ),
                  isThreeLine: true,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
