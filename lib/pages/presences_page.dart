
import 'package:flutter/material.dart';
import '../services/base_de_donnees.dart';

class PresencesPage extends StatefulWidget {
  const PresencesPage({super.key});

  @override
  State<PresencesPage> createState() => _PresencesPageState();
}

class _PresencesPageState extends State<PresencesPage> {
  List<Map<String, dynamic>> _eleves = [];
  final Set<String> _presents = {};
  DateTime _date = DateTime.now();
  bool _chargement = true;

  @override
  void initState() {
    super.initState();
    _chargerEleves();
  }

  Future<void> _chargerEleves() async {
    final eleves = await BaseDeDonnees.lireEleves();
    if (!mounted) return;
    setState(() {
      _eleves = eleves;
      _chargement = false;
    });
  }

  String get _dateTexte =>
      '${_date.day.toString().padLeft(2, '0')}/'
      '${_date.month.toString().padLeft(2, '0')}/'
      '${_date.year}';

  Future<void> _choisirDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (date != null) {
      setState(() {
        _date = date;
        _presents.clear();
      });
    }
  }

  Future<void> _enregistrerAppel() async {
    final db = await BaseDeDonnees.database;

    await db.delete(
      'presences',
      where: 'date = ?',
      whereArgs: [_date.toIso8601String().substring(0, 10)],
    );

    for (final eleve in _eleves) {
      await BaseDeDonnees.ajouterPresence({
        'matriculeEleve': eleve['matricule'],
        'date': _date.toIso8601String().substring(0, 10),
        'present': _presents.contains(eleve['matricule']) ? 1 : 0,
        'synchronise': 0,
      });
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Appel enregistré avec succès')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final absents = _eleves.length - _presents.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des présences'),
        backgroundColor: const Color(0xFF174A83),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.calendar_month),
              title: const Text('Date de l’appel'),
              subtitle: Text(_dateTexte),
              trailing: const Icon(Icons.edit_calendar),
              onTap: _choisirDate,
            ),
          ),
          const SizedBox(height: 12),
          if (!_chargement)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _statistique('Élèves', _eleves.length),
                    _statistique('Présents', _presents.length),
                    _statistique('Absents', absents),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),
          if (_chargement)
            const Center(child: CircularProgressIndicator())
          else if (_eleves.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(18),
                child: Text('Ajoute d’abord les élèves dans le module Élèves.'),
              ),
            )
          else ...[
            const Text(
              'Coche les élèves présents',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ..._eleves.map((eleve) {
              final matricule = eleve['matricule'] as String;
              return Card(
                child: CheckboxListTile(
                  value: _presents.contains(matricule),
                  onChanged: (value) {
                    setState(() {
                      if (value == true) {
                        _presents.add(matricule);
                      } else {
                        _presents.remove(matricule);
                      }
                    });
                  },
                  title: Text('${eleve['nom']} ${eleve['prenom']}'),
                  subtitle: Text(
                    '${eleve['matricule']} • ${eleve['classe']}',
                  ),
                  secondary: const Icon(Icons.person_outline),
                ),
              );
            }),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _enregistrerAppel,
              icon: const Icon(Icons.save),
              label: const Text('Enregistrer les présences'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _statistique(String titre, int nombre) {
    return Column(
      children: [
        Text(
          '$nombre',
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(titre),
      ],
    );
  }
}
