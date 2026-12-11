import 'package:material_ui/material_ui.dart';

import '../models/criptomoneda.dart';
import '../utils/formateadores.dart';
import 'insignia_cambio.dart';

class TarjetaCripto extends StatelessWidget {
  final Criptomoneda moneda;
  final bool esFavorita;
  final VoidCallback alPresionar;
  final VoidCallback alAlternarFavorito;

  const TarjetaCripto({
    super.key,
    required this.moneda,
    required this.esFavorita,
    required this.alPresionar,
    required this.alAlternarFavorito,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: alPresionar,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              _construirIconoMoneda(tema),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (moneda.ranking != null)
                          Container(
                            margin: const EdgeInsets.only(right: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: tema.colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '#${moneda.ranking}',
                              style: tema.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        Expanded(
                          child: Text(
                            moneda.nombre,
                            style: tema.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      moneda.simbolo.toUpperCase(),
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    Formateadores.formatearDolares(moneda.precioActual),
                    style: tema.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  InsigniaCambio(porcentaje: moneda.cambioPorcentaje24h),
                ],
              ),
              const SizedBox(width: 4),
              IconButton(
                tooltip: esFavorita
                    ? 'Quitar de favoritos'
                    : 'Agregar a favoritos',
                onPressed: alAlternarFavorito,
                icon: Icon(
                  esFavorita ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: esFavorita
                      ? Colors.amber.shade600
                      : tema.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirIconoMoneda(ThemeData tema) {
    if (moneda.imagen.isEmpty) {
      return CircleAvatar(
        radius: 20,
        backgroundColor: tema.colorScheme.primaryContainer,
        child: Text(
          moneda.simbolo.isNotEmpty ? moneda.simbolo[0].toUpperCase() : '?',
        ),
      );
    }

    return ClipOval(
      child: Image.network(
        moneda.imagen,
        width: 40,
        height: 40,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => CircleAvatar(
          radius: 20,
          backgroundColor: tema.colorScheme.primaryContainer,
          child: Text(
            moneda.simbolo.isNotEmpty ? moneda.simbolo[0].toUpperCase() : '?',
          ),
        ),
      ),
    );
  }
}
