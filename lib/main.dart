import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/theme/theme_controller.dart';
import 'data/database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase();
  final themeController = await ThemeController.load(database);
  runApp(DinariApp(database: database, themeController: themeController));
}
