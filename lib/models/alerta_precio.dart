enum CondicionAlerta {
  sube('sube', 'Sube por encima de'),
  baja('baja', 'Baja por debajo de');

  final String valor;
  final String etiqueta;

  const CondicionAlerta(this.valor, this.etiqueta);

  static CondicionAlerta desdeValor(String? texto) {
    return CondicionAlerta.values.firstWhere(
      (elemento) => elemento.valor == texto,
      orElse: () => CondicionAlerta.sube,
    );
  }
}

class AlertaPrecio {
  final String id;
  final String simboloMoneda;
  final double precioObjetivo;
  final CondicionAlerta condicion;
  final String nota;
  final DateTime fechaCreacion;

  const AlertaPrecio({
    required this.id,
    required this.simboloMoneda,
    required this.precioObjetivo,
    required this.condicion,
    required this.nota,
    required this.fechaCreacion,
  });

  factory AlertaPrecio.fromJson(Map<String, dynamic> json) {
    return AlertaPrecio(
      id: (json['id'] as String?) ?? '',
      simboloMoneda: (json['simbolo_moneda'] as String?) ?? '',
      precioObjetivo: (json['precio_objetivo'] as num?)?.toDouble() ?? 0.0,
      condicion: CondicionAlerta.desdeValor(json['condicion'] as String?),
      nota: (json['nota'] as String?) ?? '',
      fechaCreacion:
          DateTime.tryParse((json['fecha_creacion'] as String?) ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'simbolo_moneda': simboloMoneda,
      'precio_objetivo': precioObjetivo,
      'condicion': condicion.valor,
      'nota': nota,
      'fecha_creacion': fechaCreacion.toIso8601String(),
    };
  }
}
