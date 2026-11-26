import 'package:material_ui/material_ui.dart';

import 'database/database_helper.dart';
import 'screens/home_screen.dart';
import 'theme/labcontrol_theme.dart';

void main() => runApp(const LabControlApp());

class LabControlApp extends StatelessWidget {
  const LabControlApp({super.key, this.database});

  final DatabaseHelper? database;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: HomeScreen.title,
      debugShowCheckedModeBanner: false,
      theme: labControlTheme,
      home: HomeScreen(database: database ?? DatabaseHelper.instance),
    );
  }
}
