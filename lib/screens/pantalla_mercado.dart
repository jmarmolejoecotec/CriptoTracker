import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../models/criptomoneda.dart';
import '../services/servicio_almacenamiento.dart';
import '../services/servicio_coingecko.dart';
import '../utils/ordenador_mercado.dart';
import '../widgets/tarjeta_cripto.dart';
import '../widgets/vista_carga.dart';
import '../widgets/vista_error.dart';

enum _FiltroTendencia { todas, enAlza, enBaja }

class PantallaMercado extends StatefulWidget {
  final ServicioCoinGecko? servicioApi;
  final ServicioAlmacenamiento? almacenamiento;

  const PantallaMercado({
    super.key,
    this.servicioApi,
    this.almacenamiento,
  });

  @override
  State<PantallaMercado> createState() => _EstadoPantallaMercado();
}

class _EstadoPantallaMercado extends State<PantallaMercado> {
  final TextEditingController _controladorBusqueda = TextEditingController();
  late Future<List<Criptomoneda>> _futuroMonedas;
  String _consulta = '';
  _FiltroTendencia _filtroActual = _FiltroTendencia.todas;
  OrdenMercado _ordenActual = OrdenMercado.ranking;

  ServicioCoinGecko get _api =>
      widget.servicioApi ?? ServicioCoinGecko.instancia;
  ServicioAlmacenamiento get _storage =>
      widget.almacenamiento ?? ServicioAlmacenamiento.instancia;

  @override
  void initState() {
    super.initState();
    _storage.cargarFavoritos();
    _futuroMonedas = _api.obtenerMercado();
  }

  @override
  void dispose() {
    _controladorBusqueda.dispose();
    super.dispose();
  }

  Future<void> _recargarMercado() async {
    final nuevoFuturo = _api.obtenerMercado(forzarRecarga: true);
    setState(() {
      _futuroMonedas = nuevoFuturo;
    });
    await nuevoFuturo;
  }

  List<Criptomoneda> _filtrarMonedas(List<Criptomoneda> monedas) {
    final texto = _consulta.trim().toLowerCase();
    final filtradas = monedas.where((moneda) {
      final coincideTexto = texto.isEmpty ||
          moneda.nombre.toLowerCase().contains(texto) ||
          moneda.simbolo.toLowerCase().contains(texto);

      final coincideTendencia = switch (_filtroActual) {
        _FiltroTendencia.todas => true,
        _FiltroTendencia.enAlza => moneda.estaEnAlza,
        _FiltroTendencia.enBaja => !moneda.estaEnAlza,
      };

      return coincideTexto && coincideTendencia;
    }).toList();

    return OrdenadorMercado.ordenar(filtradas, _ordenActual);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mercado Cripto'),
        actions: [
          PopupMenuButton<OrdenMercado>(
            tooltip: 'Ordenar: ${_ordenActual.etiqueta}',
            icon: const Icon(Icons.sort_rounded),
            onSelected: (orden) => setState(() => _ordenActual = orden),
            itemBuilder: (context) => [
              for (final orden in OrdenMercado.values)
                CheckedPopupMenuItem<OrdenMercado>(
                  value: orden,
                  checked: orden == _ordenActual,
                  child: Text(orden.etiqueta),
                ),
            ],
          ),
          IconButton(
            tooltip: 'Actualizar precios',
            onPressed: _recargarMercado,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _controladorBusqueda,
              onChanged: (valor) => setState(() => _consulta = valor),
              decoration: InputDecoration(
                hintText: 'Buscar por nombre o símbolo (ej. BTC)...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _consulta.isNotEmpty
                    ? IconButton(
                        tooltip: 'Limpiar búsqueda',
                        onPressed: () {
                          _controladorBusqueda.clear();
                          setState(() => _consulta = '');
                        },
                        icon: const Icon(Icons.close_rounded),
                      )
                    : null,
              ),
            ),
          ),
          _construirChipsFiltro(),
          Expanded(
            child: FutureBuilder<List<Criptomoneda>>(
              future: _futuroMonedas,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const VistaCarga(
                    mensaje: 'Consultando mercado en CoinGecko...',
                  );
                }

                if (snapshot.hasError) {
                  return VistaError(
                    mensaje: snapshot.error.toString(),
                    alReintentar: _recargarMercado,
                  );
                }

                final filtradas = _filtrarMonedas(snapshot.data ?? []);
                if (filtradas.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'No se encontraron criptomonedas con ese filtro.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                return ValueListenableBuilder<Set<String>>(
                  valueListenable: _storage.notificadorFavoritos,
                  builder: (context, favoritos, _) {
                    return RefreshIndicator(
                      onRefresh: _recargarMercado,
                      child: ListView.builder(
                        padding: const EdgeInsets.only(top: 4, bottom: 16),
                        itemCount: filtradas.length,
                        itemBuilder: (context, indice) {
                          final moneda = filtradas[indice];
                          return TarjetaCripto(
                            moneda: moneda,
                            esFavorita: favoritos.contains(moneda.id),
                            alPresionar: () {
                              context.pushNamed(
                                'detalle-moneda',
                                pathParameters: {'id': moneda.id},
                                extra: moneda,
                              );
                            },
                            alAlternarFavorito: () =>
                                _storage.alternarFavorito(moneda.id),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirChipsFiltro() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        children: [
          ChoiceChip(
            label: const Text('Todas'),
            selected: _filtroActual == _FiltroTendencia.todas,
            onSelected: (_) =>
                setState(() => _filtroActual = _FiltroTendencia.todas),
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text('En alza'),
            selected: _filtroActual == _FiltroTendencia.enAlza,
            onSelected: (_) =>
                setState(() => _filtroActual = _FiltroTendencia.enAlza),
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text('En baja'),
            selected: _filtroActual == _FiltroTendencia.enBaja,
            onSelected: (_) =>
                setState(() => _filtroActual = _FiltroTendencia.enBaja),
          ),
        ],
      ),
    );
  }
}
