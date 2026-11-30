
import 'package:flutter/material.dart';
import 'pages/classes_page.dart';
import 'pages/eleves_page.dart';
import 'pages/presences_page.dart';
import 'pages/absences_page.dart';
import 'pages/notes_page.dart';
import 'pages/enseignants_page.dart';
import 'pages/annonces_page.dart';
import 'pages/appel_parents_page.dart';
import 'pages/bulletins_page.dart';
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const EduClasseApp());
}

class EduClasseApp extends StatelessWidget {
  const EduClasseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EduClasse',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF174A83),
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F6FA),
      ),
      home: const AccueilPage(),
    );
  }
}

class AccueilPage extends StatelessWidget {
  const AccueilPage({super.key});

  static const modules = [
    ('Élèves', Icons.people_alt_outlined),
    ('Présences', Icons.fact_check_outlined),
    ('Absences', Icons.event_busy_outlined),
    ('Notes', Icons.grade_outlined),
    ('Bulletins', Icons.description_outlined),
    ('Classes', Icons.class_outlined),
    ('Enseignants', Icons.school_outlined),
    ('Annonces', Icons.campaign_outlined),
    ('Appel des parents', Icons.call_outlined),
    ('Gestion des administrateurs', Icons.admin_panel_settings_outlined),
  ];

  void ouvrirModule(BuildContext context, String nom) {
    if (nom == 'Élèves') {
     if (nom == 'Classes') {
     if (nom == 'Présences') {
     if (nom == 'Absences') {
  if (nom == 'Notes') {
  if (nom == 'Bulletins') {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const BulletinsPage(),
    ),
  );
  return;
  }
    if (nom == 'Enseignants') {
  if (nom == 'Annonces') {
  if (nom == 'Appel des parents') {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const AppelParentsPage(),
    ),
  );
  return;
  }
    Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const AnnoncesPage(),
    ),
  );
  return;
  }
    Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const EnseignantsPage(),
    ),
  );
  return;
  }
    Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const NotesPage(),
    ),
  );
  return;
  }
       Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const AbsencesPage(),
    ),
  );
  return;
  }
      Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const PresencesPage(),
    ),
  );
  return;
  }
       Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const ClassesPage(),
    ),
  );
  return;
     }
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const ElevesPage(),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$nom : module en préparation')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF174A83),
        foregroundColor: Colors.white,
        title: const Text(
          'EduClasse',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.account_circle_outlined, size: 29),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF174A83),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bienvenue sur EduClasse',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'La gestion scolaire simple et moderne.',
                  style: TextStyle(color: Colors.white70),
                ),
                SizedBox(height: 15),
                Row(
                  children: [
                    Icon(Icons.cloud_done, color: Colors.white),
                    SizedBox(width: 8),
                    Text(
                      'Fonctionnement en ligne et hors ligne',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Modules de gestion',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: modules.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.25,
            ),
            itemBuilder: (context, index) {
              final module = modules[index];
              return Card(
                elevation: 1,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(15),
                  onTap: () => ouvrirModule(context, module.$1),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          module.$2,
                          size: 32,
                          color: const Color(0xFF174A83),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          module.$1,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
