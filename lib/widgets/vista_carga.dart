import 'package:material_ui/material_ui.dart';

class VistaCarga extends StatelessWidget {
  final String mensaje;

  const VistaCarga({
    super.key,
    this.mensaje = 'Cargando cotizaciones...',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              mensaje,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
