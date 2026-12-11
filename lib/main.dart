import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'router/rutas_app.dart';
import 'theme/tema_app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(CriptoTrackerApp());
}

class CriptoTrackerApp extends StatelessWidget {
  final GoRouter enrutador;

  CriptoTrackerApp({
    super.key,
    GoRouter? enrutador,
  }) : enrutador = enrutador ?? crearEnrutadorApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Cripto Tracker',
      debugShowCheckedModeBanner: false,
      theme: TemaApp.temaClaro,
      darkTheme: TemaApp.temaOscuro,
      themeMode: ThemeMode.system,
      routerConfig: enrutador,
    );
  }
}
