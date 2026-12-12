import 'package:cripto_tracker/models/alerta_precio.dart';
import 'package:cripto_tracker/services/servicio_almacenamiento.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

AlertaPrecio _alerta(String id, String simbolo) {
  return AlertaPrecio(
    id: id,
    simboloMoneda: simbolo,
    precioObjetivo: 100,
    condicion: CondicionAlerta.sube,
    nota: 'Alerta de prueba',
    fechaCreacion: DateTime.utc(2026, 12, 12),
  );
}

void main() {
  group('ServicioAlmacenamiento', () {
    test('alternarFavorito agrega y quita una moneda y lo guarda', () async {
      SharedPreferences.setMockInitialValues({});
      final almacenamiento = ServicioAlmacenamiento();

      expect(await almacenamiento.alternarFavorito('bitcoin'), isTrue);
      expect(almacenamiento.esFavorita('bitcoin'), isTrue);
      final preferencias = await SharedPreferences.getInstance();
      expect(preferencias.getStringList('ids_criptos_favoritas'), ['bitcoin']);

      expect(await almacenamiento.alternarFavorito('bitcoin'), isFalse);
      expect(almacenamiento.notificadorFavoritos.value, isEmpty);
      expect(preferencias.getStringList('ids_criptos_favoritas'), isEmpty);
    });

    test('cargarFavoritos recupera lo guardado al reabrir la app', () async {
      SharedPreferences.setMockInitialValues({
        'ids_criptos_favoritas': ['solana', 'ethereum'],
      });
      final almacenamiento = ServicioAlmacenamiento();

      final favoritos = await almacenamiento.cargarFavoritos();

      expect(favoritos, {'solana', 'ethereum'});
      expect(almacenamiento.esFavorita('solana'), isTrue);
    });

    test(
      'agregarAlerta guarda la más reciente primero y eliminarAlerta la quita',
      () async {
        SharedPreferences.setMockInitialValues({});
        final almacenamiento = ServicioAlmacenamiento();

        await almacenamiento.agregarAlerta(_alerta('1', 'BTC'));
        final conDos = await almacenamiento.agregarAlerta(_alerta('2', 'ETH'));
        expect(conDos.map((a) => a.simboloMoneda), ['ETH', 'BTC']);

        final restantes = await almacenamiento.eliminarAlerta('2');
        expect(restantes.map((a) => a.simboloMoneda), ['BTC']);
        expect((await almacenamiento.cargarAlertas()).single.id, '1');
      },
    );

    test(
      'cargarAlertas devuelve una lista vacía si el JSON guardado está dañado',
      () async {
        SharedPreferences.setMockInitialValues({
          'alertas_precio_cripto': '{esto no es json',
        });

        expect(await ServicioAlmacenamiento().cargarAlertas(), isEmpty);
      },
    );
  });
}
