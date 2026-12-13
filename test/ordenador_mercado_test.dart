import 'package:cripto_tracker/models/criptomoneda.dart';
import 'package:cripto_tracker/utils/ordenador_mercado.dart';
import 'package:flutter_test/flutter_test.dart';

Criptomoneda _moneda(
  String nombre, {
  required double precio,
  int? ranking,
  double? cambio,
}) {
  return Criptomoneda(
    id: nombre.toLowerCase(),
    simbolo: nombre.substring(0, 3).toLowerCase(),
    nombre: nombre,
    imagen: '',
    precioActual: precio,
    ranking: ranking,
    cambioPorcentaje24h: cambio,
  );
}

List<String> _nombres(List<Criptomoneda> monedas) =>
    monedas.map((moneda) => moneda.nombre).toList();

void main() {
  final monedas = [
    _moneda('Solana', precio: 210, ranking: 5, cambio: 4.2),
    _moneda('Bitcoin', precio: 92000, ranking: 1, cambio: -1.5),
    _moneda('Cardano', precio: 0.65, ranking: 9, cambio: null),
    _moneda('Ethereum', precio: 3200, ranking: 2, cambio: 1.1),
    _moneda('Pepe', precio: 0.00001, ranking: null, cambio: -8.3),
  ];

  group('OrdenadorMercado', () {
    test('ranking ordena de menor a mayor y deja sin ranking al final', () {
      expect(
        _nombres(OrdenadorMercado.ordenar(monedas, OrdenMercado.ranking)),
        ['Bitcoin', 'Ethereum', 'Solana', 'Cardano', 'Pepe'],
      );
    });

    test('mayor y menor precio ordenan por precio actual', () {
      expect(
        _nombres(OrdenadorMercado.ordenar(monedas, OrdenMercado.mayorPrecio)),
        ['Bitcoin', 'Ethereum', 'Solana', 'Cardano', 'Pepe'],
      );
      expect(
        _nombres(OrdenadorMercado.ordenar(monedas, OrdenMercado.menorPrecio)),
        ['Pepe', 'Cardano', 'Solana', 'Ethereum', 'Bitcoin'],
      );
    });

    test('mayor subida y mayor caída dejan sin dato de 24h al final', () {
      expect(
        _nombres(OrdenadorMercado.ordenar(monedas, OrdenMercado.mayorSubida)),
        ['Solana', 'Ethereum', 'Bitcoin', 'Pepe', 'Cardano'],
      );
      expect(
        _nombres(OrdenadorMercado.ordenar(monedas, OrdenMercado.mayorCaida)),
        ['Pepe', 'Bitcoin', 'Ethereum', 'Solana', 'Cardano'],
      );
    });

    test('nombre ordena alfabéticamente sin distinguir mayúsculas', () {
      final conMinuscula = [...monedas, _moneda('aave', precio: 300)];
      expect(
        _nombres(OrdenadorMercado.ordenar(conMinuscula, OrdenMercado.nombre)),
        ['aave', 'Bitcoin', 'Cardano', 'Ethereum', 'Pepe', 'Solana'],
      );
    });

    test('los empates se resuelven por ranking', () {
      final empatadas = [
        _moneda('Tether', precio: 1, ranking: 3, cambio: 0),
        _moneda('USD Coin', precio: 1, ranking: 6, cambio: 0),
        _moneda('Dai', precio: 1, ranking: 4, cambio: 0),
      ];
      expect(
        _nombres(OrdenadorMercado.ordenar(empatadas, OrdenMercado.mayorPrecio)),
        ['Tether', 'Dai', 'USD Coin'],
      );
    });

    test('no modifica la lista original', () {
      final original = _nombres(monedas);
      OrdenadorMercado.ordenar(monedas, OrdenMercado.nombre);
      expect(_nombres(monedas), original);
    });
  });
}
