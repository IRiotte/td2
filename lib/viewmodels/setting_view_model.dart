import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SettingViewModel extends ChangeNotifier {
  bool isDark = false;
  String currentPseudo = '';

  SettingViewModel() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    isDark = prefs.getBool('isDark') ?? false;
    currentPseudo = prefs.getString('pseudo') ?? '';
    notifyListeners();
  }

  Future<void> toggleTheme(bool value) async {
    isDark = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDark', isDark);
    notifyListeners();
  }

  Future<bool> setPseudo(String newPseudo) async {
    if (newPseudo.trim().isEmpty) return false;
    final pseudo = newPseudo.trim();
    final supabase = Supabase.instance.client;

    try {
      final response = await supabase.from('users').select().eq('username', pseudo);

      if (response.isEmpty) {
        await supabase.from('users').insert({'username': pseudo});
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('pseudo', pseudo);
      currentPseudo = pseudo;
      notifyListeners();

      return true;

    } catch (e) {
      print("Erreur pseudo : $e");
      return false;
    }
  }
}