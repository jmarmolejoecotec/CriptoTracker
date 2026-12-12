import 'dart:convert';

import 'package:cripto_tracker/main.dart';
import 'package:cripto_tracker/router/rutas_app.dart';
import 'package:cripto_tracker/services/servicio_almacenamiento.dart';
import 'package:cripto_tracker/services/servicio_coingecko.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _moneda(
  String id,
  String nombre,
  int ranking,
  double cambio,
) {
  return {
    'id': id,
    'symbol': id.substring(0, 3),
    'name': nombre,
    'image': '',
    'current_price': 100.0 * ranking,
    'market_cap_rank': ranking,
    'price_change_percentage_24h': cambio,
  };
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('el menú Ordenar reordena el listado del mercado', (
    tester,
  ) async {
    final cliente = MockClient((peticion) async {
      return http.Response(
        jsonEncode([
          _moneda('bitcoin', 'Bitcoin', 1, -1.5),
          _moneda('ethereum', 'Ethereum', 2, 1.1),
          _moneda('solana', 'Solana', 5, 4.2),
        ]),
        200,
      );
    });
    final enrutador = crearEnrutadorApp(
      servicioApi: ServicioCoinGecko(cliente: cliente),
      almacenamiento: ServicioAlmacenamiento(),
    );

    await tester.pumpWidget(CriptoTrackerApp(enrutador: enrutador));
    await tester.pumpAndSettle();

    double posicion(String nombre) => tester.getTopLeft(find.text(nombre)).dy;

    // Orden inicial: por ranking.
    expect(posicion('Bitcoin'), lessThan(posicion('Ethereum')));
    expect(posicion('Ethereum'), lessThan(posicion('Solana')));

    await tester.tap(find.byIcon(Icons.sort_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Mayor caída 24h'), findsOneWidget);

    await tester.tap(find.text('Mayor subida 24h'));
    await tester.pumpAndSettle();

    expect(posicion('Solana'), lessThan(posicion('Ethereum')));
    expect(posicion('Ethereum'), lessThan(posicion('Bitcoin')));
  });
}
