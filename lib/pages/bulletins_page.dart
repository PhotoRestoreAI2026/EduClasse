import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../services/base_de_donnees.dart';

class BulletinsPage extends StatefulWidget {
  const BulletinsPage({super.key});

  @override
  State<BulletinsPage> createState() => _BulletinsPageState();
}

class _BulletinsPageState extends State<BulletinsPage> {
  List<Map<String, dynamic>> eleves = [];
  List<Map<String, dynamic>> notes = [];
  String? matricule;
  String trimestre = '1er trimestre';
  double totalPoints = 0;
  double moyenne = 0;
  int rang = 0;
  bool chargement = false;

  @override
  void initState() {
    super.initState();
    chargerEleves();
  }

  Future<void> chargerEleves() async {
    final db = await BaseDeDonnees.database;
    final resultat = await db.query('eleves', orderBy: 'nom ASC');

    setState(() {
      eleves = resultat;
    });
  }

  Future<void> chargerBulletin() async {
    if (matricule == null) return;

    setState(() {
      chargement = true;
    });

    final db = await BaseDeDonnees.database;

    final resultat = await db.query(
      'notes',
      where: 'matriculeEleve = ? AND trimestre = ?',
      whereArgs: [matricule, trimestre],
    );

    double total = 0;

    for (final note in resultat) {
      final valeur = (note['valeur'] as num).toDouble();
      final bareme = (note['bareme'] as num).toDouble();

      if (bareme > 0) {
        total += (valeur / bareme) * 20;
      }
    }

    final nombre = resultat.length;
    final moy = nombre > 0 ? total / nombre : 0.0;

    final eleve = eleves.firstWhere(
      (e) => e['matricule'] == matricule,
    );

    final autres = await db.query(
      'eleves',
      where: 'classe = ?',
      whereArgs: [eleve['classe']],
    );

    final classeTotals = <String, double>{};

    for (final autre in autres) {
      final autresNotes = await db.query(
        'notes',
        where: 'matriculeEleve = ? AND trimestre = ?',
        whereArgs: [autre['matricule'], trimestre],
      );

      double points = 0;

      for (final n in autresNotes) {
        final valeur = (n['valeur'] as num).toDouble();
        final bareme = (n['bareme'] as num).toDouble();

        if (bareme > 0) {
          points += (valeur / bareme) * 20;
        }
      }

      classeTotals[autre['matricule'].toString()] = points;
    }

    final classement = classeTotals.values.toList()
      ..sort((a, b) => b.compareTo(a));

    final position = classement.indexOf(total) + 1;

    setState(() {
      notes = resultat;
      totalPoints = total;
      moyenne = moy;
      rang = nombre > 0 ? position : 0;
      chargement = false;
    });
  }

  String appreciation() {
    if (moyenne >= 16) return 'Très bien';
    if (moyenne >= 14) return 'Bien';
    if (moyenne >= 12) return 'Assez bien';
    if (moyenne >= 10) return 'Passable';
    return 'Insuffisant';
  }

  Future<void> telechargerBulletin() async {
    if (notes.isEmpty || matricule == null) return;

    final eleve = eleves.firstWhere(
      (e) => e['matricule'] == matricule,
    );

    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Text(
                  'BULLETIN SCOLAIRE EDUCLASSE',
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 25),
              pw.Text('Nom : ${eleve['nom']}'),
              pw.Text('Prénom : ${eleve['prenom']}'),
              pw.Text('Matricule : $matricule'),
              pw.Text('Classe : ${eleve['classe']}'),
              pw.Text('Période : $trimestre'),
              pw.SizedBox(height: 20),
              pw.TableHelper.fromTextArray(
                headers: ['Matière', 'Note', 'Barème', 'Évaluation'],
                data: notes.map((n) {
                  return [
                    n['matiere'].toString(),
                    n['valeur'].toString(),
                    '/${n['bareme']}',
                    n['evaluation'].toString(),
                  ];
                }).toList(),
              ),
              pw.SizedBox(height: 25),
              pw.Text('Total des points : ${totalPoints.toStringAsFixed(2)}'),
              pw.Text('Moyenne sur 20 : ${moyenne.toStringAsFixed(2)} / 20'),
              pw.Text('Rang : $rang'),
              pw.Text('Appréciation : ${appreciation()}'),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bulletins scolaires'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            DropdownButtonFormField<String>(
              value: matricule,
              decoration: const InputDecoration(
                labelText: 'Choisir un élève',
                border: OutlineInputBorder(),
              ),
              items: eleves.map((e) {
                return DropdownMenuItem<String>(
                  value: e['matricule'].toString(),
                  child: Text(
                    '${e['nom']} ${e['prenom']}',
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  matricule = value;
                  notes = [];
                });
              },
            ),
            const SizedBox(height: 15),
            DropdownButtonFormField<String>(
              value: trimestre,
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
                setState(() {
                  trimestre = value!;
                  notes = [];
                });
              },
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: chargement ? null : chargerBulletin,
              child: const Text('Afficher le bulletin'),
            ),
            const SizedBox(height: 20),
            if (chargement)
              const Center(child: CircularProgressIndicator()),
            if (notes.isNotEmpty) ...[
              const Text(
                'Résultats de l’élève',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              ...notes.map((n) => Card(
                    child: ListTile(
                      title: Text(n['matiere'].toString()),
                      subtitle: Text(
                        'Évaluation : ${n['evaluation']}',
                      ),
                      trailing: Text(
                        '${n['valeur']} / ${n['bareme']}',
                      ),
                    ),
                  )),
              const Divider(),
              Text(
                'Total des points : ${totalPoints.toStringAsFixed(2)}',
              ),
              Text(
                'Moyenne : ${moyenne.toStringAsFixed(2)} / 20',
              ),
              Text('Rang : $rang'),
              Text('Appréciation : ${appreciation()}'),
              const SizedBox(height: 15),
              ElevatedButton.icon(
                onPressed: telechargerBulletin,
                icon: const Icon(Icons.picture_as_pdf),
                label: const Text('Télécharger le bulletin PDF'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
