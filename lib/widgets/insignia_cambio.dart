import 'package:material_ui/material_ui.dart';

import '../theme/tema_app.dart';
import '../utils/formateadores.dart';

class InsigniaCambio extends StatelessWidget {
  final double? porcentaje;

  const InsigniaCambio({
    super.key,
    required this.porcentaje,
  });

  @override
  Widget build(BuildContext context) {
    final valor = porcentaje ?? 0;
    final esPositivo = valor >= 0;
    final color = esPositivo ? TemaApp.colorPositivo : TemaApp.colorNegativo;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            esPositivo ? Icons.trending_up_rounded : Icons.trending_down_rounded,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            Formateadores.formatearPorcentaje(porcentaje),
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
