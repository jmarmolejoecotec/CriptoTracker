import 'dart:convert';

import 'package:cripto_tracker/main.dart';
import 'package:cripto_tracker/router/rutas_app.dart';
import 'package:cripto_tracker/services/servicio_almacenamiento.dart';
import 'package:cripto_tracker/services/servicio_coingecko.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  ServicioCoinGecko crearServicioSimulado() {
    final clienteSimulado = MockClient((peticion) async {
      if (peticion.url.path.endsWith('/coins/markets')) {
        return http.Response(
          jsonEncode([
            {
              'id': 'bitcoin',
              'symbol': 'btc',
              'name': 'Bitcoin',
              'image': '',
              'current_price': 92000.0,
              'market_cap': 1800000000000.0,
              'market_cap_rank': 1,
              'total_volume': 32000000000.0,
              'high_24h': 93000.0,
              'low_24h': 90000.0,
              'price_change_percentage_24h': 2.5,
              'circulating_supply': 19700000.0,
              'ath': 108000.0,
            },
          ]),
          200,
        );
      }

      if (peticion.url.path.endsWith('/coins/bitcoin')) {
        return http.Response(
          jsonEncode({
            'id': 'bitcoin',
            'symbol': 'btc',
            'name': 'Bitcoin',
            'market_cap_rank': 1,
            'image': {'large': ''},
            'description': {'es': 'Criptomoneda pionera descentralizada.'},
            'market_data': {
              'current_price': {'usd': 92000.0},
              'market_cap': {'usd': 1800000000000.0},
              'total_volume': {'usd': 32000000000.0},
              'high_24h': {'usd': 93000.0},
              'low_24h': {'usd': 90000.0},
              'price_change_percentage_24h': 2.5,
              'circulating_supply': 19700000.0,
              'ath': {'usd': 108000.0},
            },
          }),
          200,
        );
      }

      return http.Response('No encontrado', 404);
    });

    return ServicioCoinGecko(cliente: clienteSimulado);
  }

  testWidgets('Muestra mercado, navega a /detalle/:id y valida alertas', (
    tester,
  ) async {
    final servicioApi = crearServicioSimulado();
    final almacenamiento = ServicioAlmacenamiento();
    final enrutador = crearEnrutadorApp(
      servicioApi: servicioApi,
      almacenamiento: almacenamiento,
    );

    await tester.pumpWidget(CriptoTrackerApp(enrutador: enrutador));
    await tester.pumpAndSettle();

    expect(find.text('Mercado Cripto'), findsOneWidget);
    expect(find.text('Bitcoin'), findsOneWidget);

    await tester.tap(find.text('Bitcoin'));
    await tester.pumpAndSettle();

    expect(find.text('Máximo 24h'), findsOneWidget);
    expect(find.text('Crear alerta para BTC'), findsOneWidget);

    await tester.tap(find.text('Crear alerta para BTC'));
    await tester.pumpAndSettle();

    expect(find.text('Alertas de Precio'), findsOneWidget);

    await tester.tap(find.text('Guardar alerta'));
    await tester.pumpAndSettle();
    expect(find.text('Ingresa el precio'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Precio objetivo (USD)'),
      '95000',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nota o motivo'),
      'Evaluar toma de ganancias',
    );
    await tester.tap(find.text('Guardar alerta'));
    await tester.pumpAndSettle();

    expect(find.text('Alertas guardadas (1)'), findsOneWidget);
  });
}
