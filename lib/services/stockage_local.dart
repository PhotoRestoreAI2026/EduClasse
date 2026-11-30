
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StockageLocal {
  static Future<void> enregistrer(
    String cle,
    List<Map<String, dynamic>> donnees,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final contenu = jsonEncode(donnees);
    await prefs.setString(cle, contenu);
  }

  static Future<List<Map<String, dynamic>>> lire(String cle) async {
    final prefs = await SharedPreferences.getInstance();
    final contenu = prefs.getString(cle);

    if (contenu == null || contenu.isEmpty) {
      return [];
    }

    try {
      final liste = jsonDecode(contenu) as List;
      return liste
          .map((element) => Map<String, dynamic>.from(element as Map))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> supprimer(String cle) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(cle);
  }

  static Future<void> effacerTout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
