import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/local_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await LocalDatabase.instance.database;

  runApp(const YadoApp());
}
