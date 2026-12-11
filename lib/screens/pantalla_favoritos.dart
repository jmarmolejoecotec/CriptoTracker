import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../models/criptomoneda.dart';
import '../services/servicio_almacenamiento.dart';
import '../services/servicio_coingecko.dart';
import '../widgets/tarjeta_cripto.dart';
import '../widgets/vista_carga.dart';
import '../widgets/vista_error.dart';

class PantallaFavoritos extends StatefulWidget {
  final ServicioCoinGecko? servicioApi;
  final ServicioAlmacenamiento? almacenamiento;

  const PantallaFavoritos({
    super.key,
    this.servicioApi,
    this.almacenamiento,
  });

  @override
  State<PantallaFavoritos> createState() => _EstadoPantallaFavoritos();
}

class _EstadoPantallaFavoritos extends State<PantallaFavoritos> {
  Future<List<Criptomoneda>>? _futuroFavoritas;

  ServicioCoinGecko get _api =>
      widget.servicioApi ?? ServicioCoinGecko.instancia;
  ServicioAlmacenamiento get _storage =>
      widget.almacenamiento ?? ServicioAlmacenamiento.instancia;

  @override
  void initState() {
    super.initState();
    _storage.notificadorFavoritos.addListener(_alCambiarFavoritos);
    _inicializar();
  }

  @override
  void dispose() {
    _storage.notificadorFavoritos.removeListener(_alCambiarFavoritos);
    super.dispose();
  }

  Future<void> _inicializar() async {
    await _storage.cargarFavoritos();
    if (!mounted) return;
    _cargarMonedasFavoritas();
  }

  void _alCambiarFavoritos() {
    if (!mounted) return;
    _cargarMonedasFavoritas();
  }

  void _cargarMonedasFavoritas({bool forzarRecarga = false}) {
    final ids = _storage.notificadorFavoritos.value.toList();
    setState(() {
      _futuroFavoritas = ids.isEmpty
          ? Future.value(<Criptomoneda>[])
          : _api.obtenerMonedasPorIds(ids, forzarRecarga: forzarRecarga);
    });
  }

  Future<void> _refrescar() async {
    final ids = _storage.notificadorFavoritos.value.toList();
    if (ids.isEmpty) return;
    final nuevoFuturo = _api.obtenerMonedasPorIds(ids, forzarRecarga: true);
    setState(() {
      _futuroFavoritas = nuevoFuturo;
    });
    await nuevoFuturo;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Favoritas'),
        actions: [
          IconButton(
            tooltip: 'Actualizar favoritas',
            onPressed: _refrescar,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: ValueListenableBuilder<Set<String>>(
        valueListenable: _storage.notificadorFavoritos,
        builder: (context, favoritos, _) {
          if (favoritos.isEmpty) {
            return _construirEstadoVacio(context);
          }

          return FutureBuilder<List<Criptomoneda>>(
            future: _futuroFavoritas,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const VistaCarga(
                  mensaje: 'Cargando tus criptomonedas favoritas...',
                );
              }

              if (snapshot.hasError) {
                return VistaError(
                  mensaje: snapshot.error.toString(),
                  alReintentar: () =>
                      _cargarMonedasFavoritas(forzarRecarga: true),
                );
              }

              final monedas = snapshot.data ?? [];
              if (monedas.isEmpty) {
                return _construirEstadoVacio(context);
              }

              return RefreshIndicator(
                onRefresh: _refrescar,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: monedas.length,
                  itemBuilder: (context, indice) {
                    final moneda = monedas[indice];
                    return TarjetaCripto(
                      moneda: moneda,
                      esFavorita: true,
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
    );
  }

  Widget _construirEstadoVacio(BuildContext context) {
    final tema = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.star_outline_rounded,
              size: 64,
              color: tema.colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              'Aún no tienes favoritas',
              style: tema.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Marca una criptomoneda con la estrella para guardarla en este dispositivo.',
              style: tema.textTheme.bodyMedium?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => context.goNamed('mercado'),
              icon: const Icon(Icons.explore_outlined),
              label: const Text('Explorar mercado'),
            ),
          ],
        ),
      ),
    );
  }
}
