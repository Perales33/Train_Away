import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Clase para manejar el tema de la aplicación y aplicar persistencia con shared preferences.
// Carga y guarda la preferencia de tema claro u oscuro.
class ThemeViewModel extends ChangeNotifier {
  // Clave para almacenar el estado del tema en shared preferences.
  static const String _themeKey = 'modo_oscuro';

  // Instancia de SharedPreferences para acceder a los datos persistentes.
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  ThemeMode _themeMode = ThemeMode.light;

  // Getter para obtener el modo de tema actual.
  ThemeMode get themeMode => _themeMode;

  // Método que permite cargar el tema desde shared_preferences al iniciar la aplicación.
  Future<void> loadTheme() async {
    final isDark = await _preferences.getBool(_themeKey) ?? false;
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  // Método para actualizar el tema y guardar su estado.
  Future<void> toggleTheme() async{
    _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    await _preferences.setBool(_themeKey, _themeMode == ThemeMode.dark);
    notifyListeners();
  }
}
