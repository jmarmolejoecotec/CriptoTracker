import 'package:material_ui/material_ui.dart';

import '../models/alerta_precio.dart';

class FormularioAlerta extends StatefulWidget {
  final String? simboloInicial;
  final Future<void> Function(AlertaPrecio alerta) alGuardar;

  const FormularioAlerta({
    super.key,
    this.simboloInicial,
    required this.alGuardar,
  });

  @override
  State<FormularioAlerta> createState() => _EstadoFormularioAlerta();
}

class _EstadoFormularioAlerta extends State<FormularioAlerta> {
  final _claveFormulario = GlobalKey<FormState>();
  final _controladorSimbolo = TextEditingController();
  final _controladorPrecio = TextEditingController();
  final _controladorNota = TextEditingController();
  CondicionAlerta _condicion = CondicionAlerta.sube;

  @override
  void initState() {
    super.initState();
    if (widget.simboloInicial != null && widget.simboloInicial!.isNotEmpty) {
      _controladorSimbolo.text = widget.simboloInicial!.toUpperCase();
    }
  }

  @override
  void didUpdateWidget(covariant FormularioAlerta oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.simboloInicial != oldWidget.simboloInicial &&
        widget.simboloInicial != null &&
        widget.simboloInicial!.isNotEmpty) {
      _controladorSimbolo.text = widget.simboloInicial!.toUpperCase();
    }
  }

  @override
  void dispose() {
    _controladorSimbolo.dispose();
    _controladorPrecio.dispose();
    _controladorNota.dispose();
    super.dispose();
  }

  Future<void> _enviarFormulario() async {
    if (!_claveFormulario.currentState!.validate()) return;

    final textoPrecio = _controladorPrecio.text.trim().replaceAll(',', '.');
    final precio = double.parse(textoPrecio);

    final nuevaAlerta = AlertaPrecio(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      simboloMoneda: _controladorSimbolo.text.trim().toUpperCase(),
      precioObjetivo: precio,
      condicion: _condicion,
      nota: _controladorNota.text.trim(),
      fechaCreacion: DateTime.now(),
    );

    await widget.alGuardar(nuevaAlerta);

    _controladorPrecio.clear();
    _controladorNota.clear();
    if (!mounted) return;
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _claveFormulario,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Nueva alerta de precio',
                style: tema.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _controladorSimbolo,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        labelText: 'Símbolo',
                        hintText: 'Ej. BTC',
                      ),
                      validator: (valor) {
                        final limpio = valor?.trim() ?? '';
                        if (limpio.isEmpty) {
                          return 'Ingresa un símbolo';
                        }
                        if (!RegExp(r'^[A-Za-z0-9]{2,10}$').hasMatch(limpio)) {
                          return 'Entre 2 y 10 letras';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: _controladorPrecio,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Precio objetivo (USD)',
                        hintText: 'Ej. 95000',
                        prefixText: '\$ ',
                      ),
                      validator: (valor) {
                        final limpio =
                            valor?.trim().replaceAll(',', '.') ?? '';
                        if (limpio.isEmpty) {
                          return 'Ingresa el precio';
                        }
                        final numero = double.tryParse(limpio);
                        if (numero == null || numero <= 0) {
                          return 'Debe ser mayor a 0';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SegmentedButton<CondicionAlerta>(
                segments: const [
                  ButtonSegment(
                    value: CondicionAlerta.sube,
                    label: Text('Sube de'),
                    icon: Icon(Icons.trending_up_rounded),
                  ),
                  ButtonSegment(
                    value: CondicionAlerta.baja,
                    label: Text('Baja de'),
                    icon: Icon(Icons.trending_down_rounded),
                  ),
                ],
                selected: {_condicion},
                onSelectionChanged: (seleccion) {
                  setState(() => _condicion = seleccion.first);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _controladorNota,
                maxLength: 80,
                decoration: const InputDecoration(
                  labelText: 'Nota o motivo',
                  hintText: 'Ej. Evaluar compra parcial si alcanza soporte',
                ),
                validator: (valor) {
                  final limpio = valor?.trim() ?? '';
                  if (limpio.length < 5) {
                    return 'Escribe una nota de al menos 5 caracteres';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _enviarFormulario,
                icon: const Icon(Icons.add_alert_rounded),
                label: const Text('Guardar alerta'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
