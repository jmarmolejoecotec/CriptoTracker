import '../models/criptomoneda.dart';

/// Criterios disponibles para ordenar el listado del mercado.
enum OrdenMercado {
  ranking('Ranking'),
  mayorPrecio('Mayor precio'),
  menorPrecio('Menor precio'),
  mayorSubida('Mayor subida 24h'),
  mayorCaida('Mayor caída 24h'),
  nombre('Nombre (A-Z)');

  final String etiqueta;

  const OrdenMercado(this.etiqueta);
}

class OrdenadorMercado {
  /// Devuelve una lista nueva ordenada según [orden], sin modificar [monedas].
  ///
  /// Las monedas sin ranking o sin cambio en 24h quedan al final, y los
  /// empates se resuelven por ranking para que el resultado sea estable.
  static List<Criptomoneda> ordenar(
    List<Criptomoneda> monedas,
    OrdenMercado orden,
  ) {
    final copia = List<Criptomoneda>.of(monedas);
    copia.sort((a, b) {
      final resultado = _comparar(a, b, orden);
      if (resultado != 0 || orden == OrdenMercado.ranking) return resultado;
      return _compararNumeros(a.ranking, b.ranking);
    });
    return copia;
  }

  static int _comparar(Criptomoneda a, Criptomoneda b, OrdenMercado orden) {
    switch (orden) {
      case OrdenMercado.ranking:
        return _compararNumeros(a.ranking, b.ranking);
      case OrdenMercado.mayorPrecio:
        return _compararNumeros(
          a.precioActual,
          b.precioActual,
          descendente: true,
        );
      case OrdenMercado.menorPrecio:
        return _compararNumeros(a.precioActual, b.precioActual);
      case OrdenMercado.mayorSubida:
        return _compararNumeros(
          a.cambioPorcentaje24h,
          b.cambioPorcentaje24h,
          descendente: true,
        );
      case OrdenMercado.mayorCaida:
        return _compararNumeros(a.cambioPorcentaje24h, b.cambioPorcentaje24h);
      case OrdenMercado.nombre:
        return a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase());
    }
  }

  /// Compara dos números dejando los valores nulos siempre al final.
  static int _compararNumeros(num? a, num? b, {bool descendente = false}) {
    if (a == null && b == null) return 0;
    if (a == null) return 1;
    if (b == null) return -1;
    final resultado = a.compareTo(b);
    return descendente ? -resultado : resultado;
  }
}
