import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../models/criptomoneda.dart';
import '../models/detalle_criptomoneda.dart';
import '../services/servicio_almacenamiento.dart';
import '../services/servicio_coingecko.dart';
import '../utils/formateadores.dart';
import '../widgets/encabezado_detalle.dart';
import '../widgets/tarjeta_metrica.dart';
import '../widgets/vista_carga.dart';
import '../widgets/vista_error.dart';

class PantallaDetalle extends StatefulWidget {
  final String idMoneda;
  final Criptomoneda? monedaInicial;
  final ServicioCoinGecko? servicioApi;
  final ServicioAlmacenamiento? almacenamiento;

  const PantallaDetalle({
    super.key,
    required this.idMoneda,
    this.monedaInicial,
    this.servicioApi,
    this.almacenamiento,
  });

  @override
  State<PantallaDetalle> createState() => _EstadoPantallaDetalle();
}

class _EstadoPantallaDetalle extends State<PantallaDetalle> {
  late Future<DetalleCriptomoneda> _futuroDetalle;

  ServicioCoinGecko get _api =>
      widget.servicioApi ?? ServicioCoinGecko.instancia;
  ServicioAlmacenamiento get _storage =>
      widget.almacenamiento ?? ServicioAlmacenamiento.instancia;

  @override
  void initState() {
    super.initState();
    _cargarDetalle();
  }

  void _cargarDetalle() {
    final respaldo =
        widget.monedaInicial ?? _api.buscarEnCache(widget.idMoneda);
    _futuroDetalle = _api.obtenerDetalleMoneda(
      widget.idMoneda,
      monedaRespaldo: respaldo,
    );
  }

  void _reintentar() {
    setState(() {
      _cargarDetalle();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.monedaInicial?.nombre ?? 'Detalle'),
        actions: [
          ValueListenableBuilder<Set<String>>(
            valueListenable: _storage.notificadorFavoritos,
            builder: (context, favoritos, _) {
              final esFavorita = favoritos.contains(widget.idMoneda);
              return IconButton(
                tooltip: esFavorita
                    ? 'Quitar de favoritos'
                    : 'Agregar a favoritos',
                onPressed: () async {
                  final agregada = await _storage.alternarFavorito(
                    widget.idMoneda,
                  );
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        agregada
                            ? 'Agregada a favoritos'
                            : 'Eliminada de favoritos',
                      ),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                icon: Icon(
                  esFavorita ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: esFavorita ? Colors.amber.shade600 : null,
                ),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<DetalleCriptomoneda>(
        future: _futuroDetalle,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const VistaCarga(
              mensaje: 'Cargando detalles de la criptomoneda...',
            );
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return VistaError(
              mensaje: snapshot.error?.toString() ??
                  'No se pudo cargar el detalle.',
              alReintentar: _reintentar,
            );
          }

          return _construirContenido(context, snapshot.data!);
        },
      ),
    );
  }

  Widget _construirContenido(
    BuildContext context,
    DetalleCriptomoneda detalle,
  ) {
    final tema = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        EncabezadoDetalle(detalle: detalle),
        const SizedBox(height: 14),
        FilledButton.tonalIcon(
          onPressed: () {
            context.goNamed(
              'alertas',
              queryParameters: {'simbolo': detalle.simbolo.toUpperCase()},
            );
          },
          icon: const Icon(Icons.notifications_active_outlined),
          label: Text('Crear alerta para ${detalle.simbolo.toUpperCase()}'),
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.75,
          children: [
            TarjetaMetrica(
              titulo: 'Máximo 24h',
              valor: Formateadores.formatearDolares(detalle.maximo24h),
              icono: Icons.arrow_upward_rounded,
            ),
            TarjetaMetrica(
              titulo: 'Mínimo 24h',
              valor: Formateadores.formatearDolares(detalle.minimo24h),
              icono: Icons.arrow_downward_rounded,
            ),
            TarjetaMetrica(
              titulo: 'Capitalización',
              valor: Formateadores.formatearCompacto(detalle.capitalizacion),
              icono: Icons.pie_chart_outline_rounded,
            ),
            TarjetaMetrica(
              titulo: 'Volumen 24h',
              valor: Formateadores.formatearCompacto(detalle.volumenTotal),
              icono: Icons.bar_chart_rounded,
            ),
            TarjetaMetrica(
              titulo: 'Circulante',
              valor: Formateadores.formatearCirculante(
                detalle.ofertaCirculante,
                detalle.simbolo,
              ),
              icono: Icons.toll_rounded,
            ),
            TarjetaMetrica(
              titulo: 'Máximo histórico',
              valor: Formateadores.formatearDolares(detalle.maximoHistorico),
              icono: Icons.emoji_events_outlined,
            ),
          ],
        ),
        if (detalle.descripcion.isNotEmpty) ...[
          const SizedBox(height: 16),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Acerca de ${detalle.nombre}',
                    style: tema.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    detalle.descripcion,
                    style: tema.textTheme.bodyMedium,
                    maxLines: 8,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
