class Criptomoneda {
  final String id;
  final String simbolo;
  final String nombre;
  final String imagen;
  final double precioActual;
  final double? capitalizacion;
  final int? ranking;
  final double? volumenTotal;
  final double? maximo24h;
  final double? minimo24h;
  final double? cambioPorcentaje24h;
  final double? ofertaCirculante;
  final double? maximoHistorico;

  const Criptomoneda({
    required this.id,
    required this.simbolo,
    required this.nombre,
    required this.imagen,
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

  factory Criptomoneda.fromJson(Map<String, dynamic> json) {
    return Criptomoneda(
      id: (json['id'] as String?) ?? '',
      simbolo: (json['symbol'] as String?) ?? '',
      nombre: (json['name'] as String?) ?? '',
      imagen: (json['image'] as String?) ?? '',
      precioActual: _aDouble(json['current_price']) ?? 0.0,
      capitalizacion: _aDouble(json['market_cap']),
      ranking: (json['market_cap_rank'] as num?)?.toInt(),
      volumenTotal: _aDouble(json['total_volume']),
      maximo24h: _aDouble(json['high_24h']),
      minimo24h: _aDouble(json['low_24h']),
      cambioPorcentaje24h: _aDouble(json['price_change_percentage_24h']),
      ofertaCirculante: _aDouble(json['circulating_supply']),
      maximoHistorico: _aDouble(json['ath']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'symbol': simbolo,
      'name': nombre,
      'image': imagen,
      'current_price': precioActual,
      'market_cap': capitalizacion,
      'market_cap_rank': ranking,
      'total_volume': volumenTotal,
      'high_24h': maximo24h,
      'low_24h': minimo24h,
      'price_change_percentage_24h': cambioPorcentaje24h,
      'circulating_supply': ofertaCirculante,
      'ath': maximoHistorico,
    };
  }

  bool get estaEnAlza => (cambioPorcentaje24h ?? 0) >= 0;

  static double? _aDouble(dynamic valor) {
    if (valor == null) return null;
    if (valor is num) return valor.toDouble();
    return double.tryParse(valor.toString());
  }
}
