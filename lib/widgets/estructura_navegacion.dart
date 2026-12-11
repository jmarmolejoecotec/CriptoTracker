import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class EstructuraNavegacion extends StatelessWidget {
  final StatefulNavigationShell carcasaNavegacion;

  const EstructuraNavegacion({
    super.key,
    required this.carcasaNavegacion,
  });

  void _alSeleccionarPestana(int indice) {
    carcasaNavegacion.goBranch(
      indice,
      initialLocation: indice == carcasaNavegacion.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: carcasaNavegacion,
      bottomNavigationBar: NavigationBar(
        selectedIndex: carcasaNavegacion.currentIndex,
        onDestinationSelected: _alSeleccionarPestana,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.show_chart_rounded),
            selectedIcon: Icon(Icons.candlestick_chart_rounded),
            label: 'Mercado',
          ),
          NavigationDestination(
            icon: Icon(Icons.star_outline_rounded),
            selectedIcon: Icon(Icons.star_rounded),
            label: 'Favoritas',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_none_rounded),
            selectedIcon: Icon(Icons.notifications_active_rounded),
            label: 'Alertas',
          ),
        ],
      ),
    );
  }
}
