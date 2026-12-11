import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/alerta_precio.dart';

class ServicioAlmacenamiento {
  static const String _claveFavoritos = 'ids_criptos_favoritas';
  static const String _claveAlertas = 'alertas_precio_cripto';

  static final ServicioAlmacenamiento instancia = ServicioAlmacenamiento();

  final ValueNotifier<Set<String>> notificadorFavoritos =
      ValueNotifier<Set<String>>(<String>{});

  Future<Set<String>> cargarFavoritos() async {
    final preferencias = await SharedPreferences.getInstance();
    final listaGuardada = preferencias.getStringList(_claveFavoritos) ?? <String>[];
    final conjunto = listaGuardada.toSet();
    notificadorFavoritos.value = conjunto;
    return conjunto;
  }

  Future<bool> alternarFavorito(String idMoneda) async {
    final preferencias = await SharedPreferences.getInstance();
    final actuales = Set<String>.from(notificadorFavoritos.value);
    final bool ahoraEsFavorita;

    if (actuales.contains(idMoneda)) {
      actuales.remove(idMoneda);
      ahoraEsFavorita = false;
    } else {
      actuales.add(idMoneda);
      ahoraEsFavorita = true;
    }

    await preferencias.setStringList(_claveFavoritos, actuales.toList());
    notificadorFavoritos.value = actuales;
    return ahoraEsFavorita;
  }

  bool esFavorita(String idMoneda) =>
      notificadorFavoritos.value.contains(idMoneda);

  Future<List<AlertaPrecio>> cargarAlertas() async {
    final preferencias = await SharedPreferences.getInstance();
    final textoJson = preferencias.getString(_claveAlertas);
    if (textoJson == null || textoJson.isEmpty) return [];

    try {
      final decodificado = jsonDecode(textoJson);
      if (decodificado is! List) return [];
      return decodificado
          .whereType<Map<String, dynamic>>()
          .map(AlertaPrecio.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> guardarAlertas(List<AlertaPrecio> alertas) async {
    final preferencias = await SharedPreferences.getInstance();
    final textoCodificado = jsonEncode(
      alertas.map((alerta) => alerta.toJson()).toList(),
    );
    await preferencias.setString(_claveAlertas, textoCodificado);
  }

  Future<List<AlertaPrecio>> agregarAlerta(AlertaPrecio alerta) async {
    final alertas = await cargarAlertas();
    final actualizadas = [alerta, ...alertas];
    await guardarAlertas(actualizadas);
    return actualizadas;
  }

  Future<List<AlertaPrecio>> eliminarAlerta(String idAlerta) async {
    final alertas = await cargarAlertas();
    final actualizadas = alertas
        .where((alerta) => alerta.id != idAlerta)
        .toList();
    await guardarAlertas(actualizadas);
    return actualizadas;
  }
}
