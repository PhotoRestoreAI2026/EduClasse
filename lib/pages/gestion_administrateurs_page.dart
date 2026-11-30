
import 'package:flutter/material.dart';
import '../services/base_de_donnees.dart';

class GestionAdministrateursPage extends StatefulWidget {
  const GestionAdministrateursPage({super.key});

  @override
  State<GestionAdministrateursPage> createState() =>
      _GestionAdministrateursPageState();
}

class _GestionAdministrateursPageState
    extends State<GestionAdministrateursPage> {
  List<Map<String, dynamic>> administrateurs = [];
  bool chargement = true;

  @override
  void initState() {
    super.initState();
    chargerAdministrateurs();
  }

  Future<void> chargerAdministrateurs() async {
    final db = await BaseDeDonnees.database;
    final resultat = await db.query(
      'administrateurs',
      orderBy: 'nom ASC',
    );

    if (!mounted) return;
    setState(() {
      administrateurs = resultat;
      chargement = false;
    });
  }

  Future<void> ouvrirFormulaire([
    Map<String, dynamic>? administrateur,
  ]) async {
    final nomController =
        TextEditingController(text: administrateur?['nom'] ?? '');
    final prenomController =
        TextEditingController(text: administrateur?['prenom'] ?? '');
    final telephoneController =
        TextEditingController(text: administrateur?['telephone'] ?? '');
    final emailController =
        TextEditingController(text: administrateur?['email'] ?? '');

    String role = administrateur?['role'] ?? 'Éducateur';

    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, actualiser) => AlertDialog(
          title: Text(
            administrateur == null
                ? 'Ajouter un administrateur'
                : 'Modifier un administrateur',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nomController,
                  decoration: const InputDecoration(labelText: 'Nom'),
                ),
                TextField(
                  controller: prenomController,
                  decoration: const InputDecoration(labelText: 'Prénom'),
                ),
                TextField(
                  controller: telephoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Téléphone'),
                ),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: role,
                  decoration: const InputDecoration(labelText: 'Rôle'),
                  items: const [
                    DropdownMenuItem(
                      value: 'Directeur',
                      child: Text('Directeur'),
                    ),
                    DropdownMenuItem(
                      value: 'Proviseur',
                      child: Text('Proviseur'),
                    ),
                    DropdownMenuItem(
                      value: 'Éducateur',
                      child: Text('Éducateur'),
                    ),
                    DropdownMenuItem(
                      value: 'Enseignant',
                      child: Text('Enseignant'),
                    ),
                  ],
                  onChanged: (valeur) {
                    if (valeur != null) {
                      actualiser(() => role = valeur);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nomController.text.trim().isEmpty ||
                    prenomController.text.trim().isEmpty) {
                  return;
                }

                final db = await BaseDeDonnees.database;
                final donnees = {
                  'nom': nomController.text.trim(),
                  'prenom': prenomController.text.trim(),
                  'telephone': telephoneController.text.trim(),
                  'email': emailController.text.trim(),
                  'role': role,
                  'actif': administrateur?['actif'] ?? 1,
                };

                if (administrateur == null) {
                  await db.insert('administrateurs', donnees);
                } else {
                  await db.update(
                    'administrateurs',
                    donnees,
                    where: 'id = ?',
                    whereArgs: [administrateur['id']],
                  );
                }

                if (!mounted) return;
                Navigator.pop(dialogContext);
                chargerAdministrateurs();
              },
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );

    nomController.dispose();
    prenomController.dispose();
    telephoneController.dispose();
    emailController.dispose();
  }

  Future<void> changerStatut(Map<String, dynamic> admin) async {
    final db = await BaseDeDonnees.database;
    await db.update(
      'administrateurs',
      {'actif': admin['actif'] == 1 ? 0 : 1},
      where: 'id = ?',
      whereArgs: [admin['id']],
    );
    chargerAdministrateurs();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des administrateurs'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => ouvrirFormulaire(),
        icon: const Icon(Icons.person_add),
        label: const Text('Ajouter'),
      ),
      body: chargement
          ? const Center(child: CircularProgressIndicator())
          : administrateurs.isEmpty
              ? const Center(
                  child: Text('Aucun administrateur enregistré'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: administrateurs.length,
                  itemBuilder: (context, index) {
                    final admin = administrateurs[index];
                    final actif = admin['actif'] == 1;

                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text(
                            admin['prenom'].toString().isNotEmpty
                                ? admin['prenom'][0].toUpperCase()
                                : '?',
                          ),
                        ),
                        title: Text(
                          '${admin['prenom']} ${admin['nom']}',
                        ),
                        subtitle: Text(
                          '${admin['role']}\n'
                          '${admin['telephone']}\n'
                          '${actif ? 'Actif' : 'Désactivé'}',
                        ),
                        isThreeLine: true,
                        trailing: PopupMenuButton<String>(
                          onSelected: (choix) {
                            if (choix == 'modifier') {
                              ouvrirFormulaire(admin);
                            } else if (choix == 'statut') {
                              changerStatut(admin);
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'modifier',
                              child: Text('Modifier'),
                            ),
                            PopupMenuItem(
                              value: 'statut',
                              child: Text(
                                actif ? 'Désactiver' : 'Réactiver',
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
