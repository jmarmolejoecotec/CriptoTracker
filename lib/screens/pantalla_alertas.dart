import 'package:material_ui/material_ui.dart';

import '../models/alerta_precio.dart';
import '../services/servicio_almacenamiento.dart';
import '../theme/tema_app.dart';
import '../utils/formateadores.dart';
import '../widgets/formulario_alerta.dart';
import '../widgets/vista_carga.dart';

class PantallaAlertas extends StatefulWidget {
  final String? simboloInicial;
  final ServicioAlmacenamiento? almacenamiento;

  const PantallaAlertas({
    super.key,
    this.simboloInicial,
    this.almacenamiento,
  });

  @override
  State<PantallaAlertas> createState() => _EstadoPantallaAlertas();
}

class _EstadoPantallaAlertas extends State<PantallaAlertas> {
  List<AlertaPrecio> _alertas = [];
  bool _cargando = true;

  ServicioAlmacenamiento get _storage =>
      widget.almacenamiento ?? ServicioAlmacenamiento.instancia;

  @override
  void initState() {
    super.initState();
    _cargarAlertas();
  }

  Future<void> _cargarAlertas() async {
    final guardadas = await _storage.cargarAlertas();
    if (!mounted) return;
    setState(() {
      _alertas = guardadas;
      _cargando = false;
    });
  }

  Future<void> _guardarAlerta(AlertaPrecio alerta) async {
    final actualizadas = await _storage.agregarAlerta(alerta);
    if (!mounted) return;
    setState(() => _alertas = actualizadas);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Alerta creada para ${alerta.simboloMoneda}'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _eliminarAlerta(String idAlerta) async {
    final actualizadas = await _storage.eliminarAlerta(idAlerta);
    if (!mounted) return;
    setState(() => _alertas = actualizadas);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Alertas de Precio'),
      ),
      body: _cargando
          ? const VistaCarga(mensaje: 'Cargando tus alertas guardadas...')
          : ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                FormularioAlerta(
                  simboloInicial: widget.simboloInicial,
                  alGuardar: _guardarAlerta,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: Text(
                    'Alertas guardadas (${_alertas.length})',
                    style: tema.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (_alertas.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'Todavía no registras alertas. Completa el formulario superior para guardar tu primer objetivo.',
                      style: tema.textTheme.bodyMedium?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _alertas.length,
                    itemBuilder: (context, indice) {
                      final alerta = _alertas[indice];
                      final esAlza = alerta.condicion == CondicionAlerta.sube;
                      final color = esAlza
                          ? TemaApp.colorPositivo
                          : TemaApp.colorNegativo;

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: color.withValues(alpha: 0.14),
                            child: Icon(
                              esAlza
                                  ? Icons.trending_up_rounded
                                  : Icons.trending_down_rounded,
                              color: color,
                            ),
                          ),
                          title: Text(
                            '${alerta.simboloMoneda} • ${Formateadores.formatearDolares(alerta.precioObjetivo)}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            '${alerta.condicion.etiqueta}\n${alerta.nota}',
                          ),
                          isThreeLine: true,
                          trailing: IconButton(
                            tooltip: 'Eliminar alerta',
                            onPressed: () => _eliminarAlerta(alerta.id),
                            icon: const Icon(Icons.delete_outline_rounded),
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
    );
  }
}
