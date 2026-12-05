import 'package:material_ui/material_ui.dart';

import 'data/equipment_repository.dart';
import 'data/rest_equipment_repository.dart';
import 'database/database_helper.dart';
import 'screens/home_screen.dart';
import 'theme/labcontrol_theme.dart';

void main() {
  const api = String.fromEnvironment(
    'LABCONTROL_API_URL',
    defaultValue: 'http://localhost:8080/',
  );
  runApp(
    LabControlApp(
      database: api.isEmpty
          ? DatabaseHelper.instance
          : RestEquipmentRepository(Uri.parse(api)),
    ),
  );
}

class LabControlApp extends StatelessWidget {
  const LabControlApp({super.key, this.database});

  final EquipmentRepository? database;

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
