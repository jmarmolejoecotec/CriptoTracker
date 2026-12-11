import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../models/criptomoneda.dart';
import '../screens/pantalla_alertas.dart';
import '../screens/pantalla_detalle.dart';
import '../screens/pantalla_favoritos.dart';
import '../screens/pantalla_mercado.dart';
import '../services/servicio_almacenamiento.dart';
import '../services/servicio_coingecko.dart';
import '../widgets/estructura_navegacion.dart';

GoRouter crearEnrutadorApp({
  ServicioCoinGecko? servicioApi,
  ServicioAlmacenamiento? almacenamiento,
}) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return EstructuraNavegacion(carcasaNavegacion: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                name: 'mercado',
                builder: (context, state) => PantallaMercado(
                  servicioApi: servicioApi,
                  almacenamiento: almacenamiento,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/favoritos',
                name: 'favoritos',
                builder: (context, state) => PantallaFavoritos(
                  servicioApi: servicioApi,
                  almacenamiento: almacenamiento,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/alertas',
                name: 'alertas',
                builder: (context, state) {
                  final simbolo = state.uri.queryParameters['simbolo'];
                  return PantallaAlertas(
                    simboloInicial: simbolo,
                    almacenamiento: almacenamiento,
                  );
                },
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/detalle/:id',
        name: 'detalle-moneda',
        builder: (context, state) {
          final idMoneda = state.pathParameters['id'] ?? '';
          final monedaExtra = state.extra is Criptomoneda
              ? state.extra as Criptomoneda
              : null;
          return PantallaDetalle(
            idMoneda: idMoneda,
            monedaInicial: monedaExtra,
            servicioApi: servicioApi,
            almacenamiento: almacenamiento,
          );
        },
      ),
    ],
    errorBuilder: (context, state) {
      return Scaffold(
        appBar: AppBar(title: const Text('Ruta no encontrada')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.explore_off_rounded, size: 56),
                const SizedBox(height: 12),
                Text(
                  'La ruta "${state.uri}" no existe en la aplicación.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () => context.goNamed('mercado'),
                  child: const Text('Volver al mercado'),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
