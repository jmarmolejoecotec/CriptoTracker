import 'package:material_ui/material_ui.dart';

import '../models/detalle_criptomoneda.dart';
import '../utils/formateadores.dart';
import 'insignia_cambio.dart';

class EncabezadoDetalle extends StatelessWidget {
  final DetalleCriptomoneda detalle;

  const EncabezadoDetalle({
    super.key,
    required this.detalle,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (detalle.imagen.isNotEmpty)
                  ClipOval(
                    child: Image.network(
                      detalle.imagen,
                      width: 48,
                      height: 48,
                      errorBuilder: (_, _, _) => const CircleAvatar(
                        child: Icon(Icons.currency_bitcoin),
                      ),
                    ),
                  ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        detalle.nombre,
                        style: tema.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${detalle.simbolo.toUpperCase()}'
                        '${detalle.ranking != null ? ' • Ranking #${detalle.ranking}' : ''}',
                        style: tema.textTheme.bodyMedium?.copyWith(
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  Formateadores.formatearDolares(detalle.precioActual),
                  style: tema.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                InsigniaCambio(porcentaje: detalle.cambioPorcentaje24h),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
