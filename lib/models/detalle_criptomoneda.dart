import 'criptomoneda.dart';

class DetalleCriptomoneda {
  final String id;
  final String simbolo;
  final String nombre;
  final String imagen;
  final String descripcion;
  final double precioActual;
  final double? capitalizacion;
  final int? ranking;
  final double? volumenTotal;
  final double? maximo24h;
  final double? minimo24h;
  final double? cambioPorcentaje24h;
  final double? ofertaCirculante;
  final double? maximoHistorico;

  const DetalleCriptomoneda({
    required this.id,
    required this.simbolo,
    required this.nombre,
    required this.imagen,
    required this.descripcion,
    required this.precioActual,
    this.capitalizacion,
    this.ranking,
    this.volumenTotal,
    this.maximo24h,
    this.minimo24h,
    this.cambioPorcentaje24h,
    this.ofertaCirculante,
    this.maximoHistorico,
  });

  factory DetalleCriptomoneda.fromJson(Map<String, dynamic> json) {
    final datosMercado =
        (json['market_data'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    final mapaImagen =
        (json['image'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    final mapaDescripcion =
        (json['description'] as Map<String, dynamic>?) ?? <String, dynamic>{};

    final textoEs = (mapaDescripcion['es'] as String?)?.trim() ?? '';
    final textoEn = (mapaDescripcion['en'] as String?)?.trim() ?? '';
    final descripcionCruda = textoEs.isNotEmpty ? textoEs : textoEn;

    return DetalleCriptomoneda(
      id: (json['id'] as String?) ?? '',
      simbolo: (json['symbol'] as String?) ?? '',
      nombre: (json['name'] as String?) ?? '',
      imagen: (mapaImagen['large'] as String?) ??
          (mapaImagen['small'] as String?) ??
          '',
      descripcion: _limpiarHtml(descripcionCruda),
      precioActual: _leerUsd(datosMercado['current_price']) ?? 0.0,
      capitalizacion: _leerUsd(datosMercado['market_cap']),
      ranking: (json['market_cap_rank'] as num?)?.toInt(),
      volumenTotal: _leerUsd(datosMercado['total_volume']),
      maximo24h: _leerUsd(datosMercado['high_24h']),
      minimo24h: _leerUsd(datosMercado['low_24h']),
      cambioPorcentaje24h: _aDouble(
        datosMercado['price_change_percentage_24h'],
      ),
      ofertaCirculante: _aDouble(datosMercado['circulating_supply']),
      maximoHistorico: _leerUsd(datosMercado['ath']),
    );
  }

  factory DetalleCriptomoneda.desdeCriptomoneda(Criptomoneda moneda) {
    return DetalleCriptomoneda(
      id: moneda.id,
      simbolo: moneda.simbolo,
      nombre: moneda.nombre,
      imagen: moneda.imagen,
      descripcion: '',
      precioActual: moneda.precioActual,
      capitalizacion: moneda.capitalizacion,
      ranking: moneda.ranking,
      volumenTotal: moneda.volumenTotal,
      maximo24h: moneda.maximo24h,
      minimo24h: moneda.minimo24h,
      cambioPorcentaje24h: moneda.cambioPorcentaje24h,
      ofertaCirculante: moneda.ofertaCirculante,
      maximoHistorico: moneda.maximoHistorico,
    );
  }

  bool get estaEnAlza => (cambioPorcentaje24h ?? 0) >= 0;

  static double? _leerUsd(dynamic campo) {
    if (campo is Map<String, dynamic>) {
      return _aDouble(campo['usd']);
    }
    return null;
  }

  static double? _aDouble(dynamic valor) {
    if (valor == null) return null;
    if (valor is num) return valor.toDouble();
    return double.tryParse(valor.toString());
  }

  static String _limpiarHtml(String html) {
    return html
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
