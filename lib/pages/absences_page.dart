
import 'package:flutter/material.dart';
import '../services/base_de_donnees.dart';

class AbsencesPage extends StatefulWidget {
  const AbsencesPage({super.key});

  @override
  State<AbsencesPage> createState() => _AbsencesPageState();
}

class _AbsencesPageState extends State<AbsencesPage> {
  List<Map<String, dynamic>> _eleves = [];
  List<Map<String, dynamic>> _absences = [];
  String? _matricule;
  final _motif = TextEditingController();
  DateTime _date = DateTime.now();
  bool _justifiee = false;
  bool _chargement = true;

  @override
  void initState() {
    super.initState();
    _chargerDonnees();
  }

  @override
  void dispose() {
    _motif.dispose();
    super.dispose();
  }

  Future<void> _chargerDonnees() async {
    final db = await BaseDeDonnees.database;
    final eleves = await BaseDeDonnees.lireEleves();
    final absences = await db.query('absences', orderBy: 'date DESC');

    if (!mounted) return;
    setState(() {
      _eleves = eleves;
      _absences = absences;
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
      setState(() => _date = date);
    }
  }

  Future<void> _enregistrerAbsence() async {
    if (_matricule == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choisis un élève.')),
      );
      return;
    }

    await BaseDeDonnees.ajouterAbsence({
      'matriculeEleve': _matricule,
      'date': _date.toIso8601String().substring(0, 10),
      'motif': _motif.text.trim(),
      'justifiee': _justifiee ? 1 : 0,
      'synchronise': 0,
    });

    _motif.clear();
    setState(() {
      _matricule = null;
      _justifiee = false;
    });

    await _chargerDonnees();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Absence enregistrée avec succès')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final noms = {
      for (final eleve in _eleves)
        eleve['matricule'] as String:
            '${eleve['nom']} ${eleve['prenom']} (${eleve['classe']})'
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des absences'),
        backgroundColor: const Color(0xFF174A83),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Enregistrer une absence',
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
                        child: Text(noms[matricule]!),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _matricule = value);
                    },
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Date de l’absence'),
                    subtitle: Text(_dateTexte),
                    trailing: const Icon(Icons.calendar_month),
                    onTap: _choisirDate,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _motif,
                    decoration: const InputDecoration(
                      labelText: 'Motif de l’absence',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Absence justifiée'),
                    value: _justifiee,
                    onChanged: (value) {
                      setState(() => _justifiee = value);
                    },
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: _eleves.isEmpty
                        ? null
                        : _enregistrerAbsence,
                    icon: const Icon(Icons.save),
                    label: const Text('Enregistrer l’absence'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'Historique des absences (${_absences.length})',
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          if (_chargement)
            const Center(child: CircularProgressIndicator())
          else if (_absences.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(18),
                child: Text('Aucune absence enregistrée.'),
              ),
            )
          else
            ..._absences.map((absence) {
              final matricule = absence['matriculeEleve'] as String;
              final eleve = _eleves.where(
                (e) => e['matricule'] == matricule,
              );

              final nom = eleve.isEmpty
                  ? matricule
                  : '${eleve.first['nom']} ${eleve.first['prenom']}';

              return Card(
                child: ListTile(
                  leading: const Icon(Icons.event_busy),
                  title: Text(nom),
                  subtitle: Text(
                    'Date : ${absence['date']}\n'
                    'Motif : ${absence['motif'] ?? 'Non précisé'}',
                  ),
                  isThreeLine: true,
                  trailing: Text(
                    absence['justifiee'] == 1
                        ? 'Justifiée'
                        : 'Non justifiée',
                    style: TextStyle(
                      color: absence['justifiee'] == 1
                          ? Colors.green
                          : Colors.red,
                      fontSize: 11,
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
