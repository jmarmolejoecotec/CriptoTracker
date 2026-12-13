import 'dart:convert';

import 'package:cripto_tracker/models/criptomoneda.dart';
import 'package:cripto_tracker/services/servicio_coingecko.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

final _mercado = [
  {
    'id': 'bitcoin',
    'symbol': 'btc',
    'name': 'Bitcoin',
    'image': '',
    'current_price': 92000.0,
    'market_cap_rank': 1,
    'price_change_percentage_24h': 2.5,
  },
  {
    'id': 'ethereum',
    'symbol': 'eth',
    'name': 'Ethereum',
    'image': '',
    'current_price': 3200.0,
    'market_cap_rank': 2,
    'price_change_percentage_24h': -1.2,
  },
];

Matcher _excepcion({int? codigo, String? contiene}) {
  var matcher = isA<ExcepcionCoinGecko>();
  if (codigo != null) {
    matcher = matcher.having((e) => e.codigoEstado, 'codigoEstado', codigo);
  }
  if (contiene != null) {
    matcher = matcher.having((e) => e.mensaje, 'mensaje', contains(contiene));
  }
  return throwsA(matcher);
}

void main() {
  group('ServicioCoinGecko', () {
    test(
      'obtenerMercado usa la caché y forzarRecarga vuelve a consultar',
      () async {
        var peticiones = 0;
        final servicio = ServicioCoinGecko(
          cliente: MockClient((_) async {
            peticiones++;
            return http.Response(jsonEncode(_mercado), 200);
          }),
        );

        final primera = await servicio.obtenerMercado();
        await servicio.obtenerMercado();
        expect(primera.map((m) => m.nombre), ['Bitcoin', 'Ethereum']);
        expect(
          peticiones,
          1,
          reason: 'la segunda llamada debe salir de la caché',
        );

        await servicio.obtenerMercado(forzarRecarga: true);
        expect(peticiones, 2);
      },
    );

    test('obtenerMonedasPorIds no hace peticiones si no hay ids o si están en caché', () async {
      var peticiones = 0;
      final servicio = ServicioCoinGecko(
        cliente: MockClient((_) async {
          peticiones++;
          return http.Response(jsonEncode(_mercado), 200);
        }),
      );

      expect(await servicio.obtenerMonedasPorIds([]), isEmpty);
      expect(peticiones, 0);

      await servicio.obtenerMercado();
      final favoritas = await servicio.obtenerMonedasPorIds(['ethereum']);
      expect(favoritas.single.nombre, 'Ethereum');
      expect(peticiones, 1);
    });

    test('el código 429 se convierte en una ExcepcionCoinGecko clara', () {
      final servicio = ServicioCoinGecko(
        cliente: MockClient((_) async => http.Response('', 429)),
      );

      expect(
        servicio.obtenerMercado(),
        _excepcion(codigo: 429, contiene: 'Límite temporal'),
      );
    });

    test('el código 404 indica que la criptomoneda no existe', () {
      final servicio = ServicioCoinGecko(
        cliente: MockClient((_) async => http.Response('', 404)),
      );

      expect(
        servicio.obtenerDetalleMoneda('moneda-inexistente'),
        _excepcion(codigo: 404, contiene: 'No se encontró'),
      );
    });

    test(
      'obtenerDetalleMoneda usa la moneda de respaldo ante un 429',
      () async {
        final servicio = ServicioCoinGecko(
          cliente: MockClient((_) async => http.Response('', 429)),
        );
        final respaldo = Criptomoneda.fromJson(_mercado.first);

        final detalle = await servicio.obtenerDetalleMoneda(
          'bitcoin',
          monedaRespaldo: respaldo,
        );

        expect(detalle.nombre, 'Bitcoin');
        expect(detalle.precioActual, 92000.0);
      },
    );

    test(
      'una ClientException se muestra con un mensaje claro y sin la URL',
      () {
        final servicio = ServicioCoinGecko(
          cliente: MockClient((peticion) async {
            throw http.ClientException(
              'Connection closed before full header was received',
              peticion.url,
            );
          }),
        );

        expect(
          servicio.obtenerMercado(),
          throwsA(
            isA<ExcepcionCoinGecko>()
                .having(
                  (e) => e.mensaje,
                  'mensaje',
                  contains('No se pudo completar la conexión'),
                )
                .having(
                  (e) => e.mensaje,
                  'mensaje',
                  isNot(contains('api.coingecko.com')),
                ),
          ),
        );
      },
    );
  });
}
