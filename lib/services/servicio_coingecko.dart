import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/criptomoneda.dart';
import '../models/detalle_criptomoneda.dart';

class ExcepcionCoinGecko implements Exception {
  final String mensaje;
  final int? codigoEstado;

  const ExcepcionCoinGecko(this.mensaje, {this.codigoEstado});

  @override
  String toString() => mensaje;
}

class ServicioCoinGecko {
  static const String _urlBase = 'https://api.coingecko.com/api/v3';
  static const Duration _tiempoEspera = Duration(seconds: 15);
  static const Duration _duracionCache = Duration(seconds: 60);

  static final ServicioCoinGecko instancia = ServicioCoinGecko();

  final http.Client _cliente;
  List<Criptomoneda>? _cacheMercado;
  DateTime? _ultimaConsulta;

  ServicioCoinGecko({http.Client? cliente})
    : _cliente = cliente ?? http.Client();

  Future<List<Criptomoneda>> obtenerMercado({
    int cantidadPorPagina = 50,
    bool forzarRecarga = false,
  }) async {
    if (!forzarRecarga && _tieneCacheValido()) {
      return _cacheMercado!;
    }

    final uri = Uri.parse(
      '$_urlBase/coins/markets'
      '?vs_currency=usd'
      '&order=market_cap_desc'
      '&per_page=$cantidadPorPagina'
      '&page=1'
      '&sparkline=false'
      '&price_change_percentage=24h',
    );

    final cuerpo = await _realizarPeticionGet(uri);
    if (cuerpo is! List) {
      throw const ExcepcionCoinGecko(
        'Formato inesperado al leer el listado del mercado.',
      );
    }

    final monedas = cuerpo
        .whereType<Map<String, dynamic>>()
        .map(Criptomoneda.fromJson)
        .toList();

    _cacheMercado = monedas;
    _ultimaConsulta = DateTime.now();
    return monedas;
  }

  Future<List<Criptomoneda>> obtenerMonedasPorIds(
    List<String> ids, {
    bool forzarRecarga = false,
  }) async {
    if (ids.isEmpty) return [];

    if (!forzarRecarga && _tieneCacheValido()) {
      final mapaPorId = {for (final moneda in _cacheMercado!) moneda.id: moneda};
      final todasEnCache = ids.every(mapaPorId.containsKey);
      if (todasEnCache) {
        return ids.map((id) => mapaPorId[id]!).toList();
      }
    }

    final idsUnidos = ids.map(Uri.encodeComponent).join(',');
    final uri = Uri.parse(
      '$_urlBase/coins/markets'
      '?vs_currency=usd'
      '&ids=$idsUnidos'
      '&order=market_cap_desc'
      '&sparkline=false'
      '&price_change_percentage=24h',
    );

    final cuerpo = await _realizarPeticionGet(uri);
    if (cuerpo is! List) {
      throw const ExcepcionCoinGecko(
        'Formato inesperado al consultar tus criptomonedas favoritas.',
      );
    }

    return cuerpo
        .whereType<Map<String, dynamic>>()
        .map(Criptomoneda.fromJson)
        .toList();
  }

  Future<DetalleCriptomoneda> obtenerDetalleMoneda(
    String id, {
    Criptomoneda? monedaRespaldo,
  }) async {
    final idSeguro = Uri.encodeComponent(id.trim().toLowerCase());
    final uri = Uri.parse(
      '$_urlBase/coins/$idSeguro'
      '?localization=false'
      '&tickers=false'
      '&community_data=false'
      '&developer_data=false',
    );

    try {
      final cuerpo = await _realizarPeticionGet(uri);
      if (cuerpo is! Map<String, dynamic>) {
        throw const ExcepcionCoinGecko(
          'No se pudo interpretar el detalle de la criptomoneda.',
        );
      }
      return DetalleCriptomoneda.fromJson(cuerpo);
    } on ExcepcionCoinGecko catch (error) {
      if (error.codigoEstado == 429 && monedaRespaldo != null) {
        return DetalleCriptomoneda.desdeCriptomoneda(monedaRespaldo);
      }
      rethrow;
    }
  }

  Criptomoneda? buscarEnCache(String id) {
    if (_cacheMercado == null) return null;
    for (final moneda in _cacheMercado!) {
      if (moneda.id == id) return moneda;
    }
    return null;
  }

  bool _tieneCacheValido() {
    if (_cacheMercado == null || _ultimaConsulta == null) return false;
    return DateTime.now().difference(_ultimaConsulta!) < _duracionCache;
  }

  Future<dynamic> _realizarPeticionGet(Uri uri) async {
    try {
      final respuesta = await _cliente
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(_tiempoEspera);

      if (respuesta.statusCode == 200) {
        return jsonDecode(respuesta.body);
      }
      if (respuesta.statusCode == 429) {
        throw const ExcepcionCoinGecko(
          'Límite temporal de peticiones de CoinGecko alcanzado. Intenta de nuevo en unos segundos.',
          codigoEstado: 429,
        );
      }
      if (respuesta.statusCode == 404) {
        throw const ExcepcionCoinGecko(
          'No se encontró la criptomoneda solicitada.',
          codigoEstado: 404,
        );
      }
      throw ExcepcionCoinGecko(
        'Error del servidor (${respuesta.statusCode}). Intenta nuevamente.',
        codigoEstado: respuesta.statusCode,
      );
    } on SocketException {
      throw const ExcepcionCoinGecko(
        'Sin conexión a internet. Verifica tu red e intenta nuevamente.',
      );
    } on http.ClientException {
      // El paquete http lanza ClientException cuando la conexión se corta a
      // mitad de la respuesta; su texto incluye la URL y detalles técnicos.
      throw const ExcepcionCoinGecko(
        'No se pudo completar la conexión con CoinGecko. Verifica tu red e intenta nuevamente.',
      );
    } on TimeoutException {
      throw const ExcepcionCoinGecko(
        'La petición tardó demasiado en responder. Reintenta en un momento.',
      );
    } on FormatException {
      throw const ExcepcionCoinGecko(
        'La respuesta recibida no tiene un formato JSON válido.',
      );
    }
  }
}
