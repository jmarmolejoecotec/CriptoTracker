import 'package:cripto_tracker/models/alerta_precio.dart';
import 'package:cripto_tracker/models/criptomoneda.dart';
import 'package:cripto_tracker/models/detalle_criptomoneda.dart';
import 'package:cripto_tracker/utils/formateadores.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Modelos y formateadores', () {
    test('Criptomoneda deserializa y serializa JSON correctamente', () {
      final json = {
        'id': 'bitcoin',
        'symbol': 'btc',
        'name': 'Bitcoin',
        'image': 'https://ejemplo.com/btc.png',
        'current_price': 92450.5,
        'market_cap': 1820000000000,
        'market_cap_rank': 1,
        'total_volume': 35000000000,
        'high_24h': 93500,
        'low_24h': 90100,
        'price_change_percentage_24h': 2.34,
        'circulating_supply': 19700000,
        'ath': 108000,
      };

      final moneda = Criptomoneda.fromJson(json);

      expect(moneda.id, 'bitcoin');
      expect(moneda.simbolo, 'btc');
      expect(moneda.precioActual, 92450.5);
      expect(moneda.ranking, 1);
      expect(moneda.estaEnAlza, isTrue);

      final mapa = moneda.toJson();
      expect(mapa['id'], 'bitcoin');
      expect(mapa['current_price'], 92450.5);
    });

    test('DetalleCriptomoneda limpia etiquetas HTML de la descripcion', () {
      final json = {
        'id': 'ethereum',
        'symbol': 'eth',
        'name': 'Ethereum',
        'market_cap_rank': 2,
        'image': {'large': 'https://ejemplo.com/eth.png'},
        'description': {
          'es': '<p>Ethereum es una <b>plataforma</b> descentralizada.</p>',
        },
        'market_data': {
          'current_price': {'usd': 3200.75},
          'price_change_percentage_24h': -1.25,
        },
      };

      final detalle = DetalleCriptomoneda.fromJson(json);

      expect(detalle.nombre, 'Ethereum');
      expect(detalle.precioActual, 3200.75);
      expect(detalle.estaEnAlza, isFalse);
      expect(
        detalle.descripcion,
        'Ethereum es una plataforma descentralizada.',
      );
    });

    test('AlertaPrecio conserva datos al convertir a JSON y volver', () {
      final original = AlertaPrecio(
        id: 'alerta-1',
        simboloMoneda: 'SOL',
        precioObjetivo: 210.5,
        condicion: CondicionAlerta.baja,
        nota: 'Revisar zona de compra',
        fechaCreacion: DateTime.utc(2026, 12, 10),
      );

      final restaurada = AlertaPrecio.fromJson(original.toJson());

      expect(restaurada.id, original.id);
      expect(restaurada.simboloMoneda, 'SOL');
      expect(restaurada.precioObjetivo, 210.5);
      expect(restaurada.condicion, CondicionAlerta.baja);
      expect(restaurada.nota, original.nota);
    });

    test('Formateadores formatea dolares, compactos y porcentajes', () {
      expect(Formateadores.formatearDolares(92450.5), '\$92,450.50');
      expect(Formateadores.formatearDolares(0.0045), '\$0.004500');
      expect(Formateadores.formatearCompacto(1850000000000), '\$1.85 T');
      expect(Formateadores.formatearPorcentaje(3.456), '+3.46%');
      expect(Formateadores.formatearPorcentaje(-0.5), '-0.50%');
    });
  });
}
