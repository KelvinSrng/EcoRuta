import 'package:flutter/material.dart';

import '../../../app.dart';
import '../../../core/tema/tema_app.dart';
import '../../../core/textos/textos_es.dart';
import '../../../core/widgets/contenedor_responsivo.dart';
import 'widgets/vista_estado_real_recorrido.dart';
import 'widgets/vista_simulacion_demo.dart';

enum ModoVistaRecorrido {
  estadoReal,
  simulacionDemo,
}

class EstadoRecorridoScreen extends StatefulWidget {
  const EstadoRecorridoScreen({
    super.key,
    this.modoInicial = ModoVistaRecorrido.estadoReal,
  });

  final ModoVistaRecorrido modoInicial;

  @override
  State<EstadoRecorridoScreen> createState() => _EstadoRecorridoScreenState();
}

class _EstadoRecorridoScreenState extends State<EstadoRecorridoScreen> {
  late ModoVistaRecorrido _modoActivo;

  @override
  void initState() {
    super.initState();
    _modoActivo = widget.modoInicial;
  }

  void _seleccionarModo(ModoVistaRecorrido modo) {
    if (_modoActivo == modo) {
      return;
    }
    setState(() {
      _modoActivo = modo;
    });
  }

  void _irASeleccionBarrio() {
    Navigator.of(context).pushNamed(EcoRutaApp.rutaSeleccionBarrio);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(TextosEs.recorridoTitulo),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ContenedorResponsivo(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  key: const Key('selector_modo_recorrido'),
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    _BotonModoRecorrido(
                      key: const Key('boton_modo_estado_real'),
                      icono: Icons.verified_outlined,
                      etiqueta: TextosEs.modoEstadoReal,
                      seleccionado:
                          _modoActivo == ModoVistaRecorrido.estadoReal,
                      onPressed: () =>
                          _seleccionarModo(ModoVistaRecorrido.estadoReal),
                    ),
                    _BotonModoRecorrido(
                      key: const Key('boton_modo_simulacion_demo'),
                      icono: Icons.science_outlined,
                      etiqueta: TextosEs.modoSimulacionDemo,
                      seleccionado:
                          _modoActivo == ModoVistaRecorrido.simulacionDemo,
                      onPressed: () =>
                          _seleccionarModo(ModoVistaRecorrido.simulacionDemo),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_modoActivo == ModoVistaRecorrido.estadoReal)
                  VistaEstadoRealRecorrido(
                    onCambiarAModoDemo: () =>
                        _seleccionarModo(ModoVistaRecorrido.simulacionDemo),
                    onIrASeleccionBarrio: _irASeleccionBarrio,
                  )
                else
                  const VistaSimulacionDemo(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BotonModoRecorrido extends StatelessWidget {
  const _BotonModoRecorrido({
    super.key,
    required this.icono,
    required this.etiqueta,
    required this.seleccionado,
    required this.onPressed,
  });

  final IconData icono;
  final String etiqueta;
  final bool seleccionado;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: seleccionado,
      button: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: TemaApp.alturaTactilMinima,
        ),
        child: seleccionado
            ? FilledButton.icon(
                onPressed: onPressed,
                icon: Icon(icono),
                label: Text(etiqueta),
              )
            : OutlinedButton.icon(
                onPressed: onPressed,
                icon: Icon(icono),
                label: Text(etiqueta),
              ),
      ),
    );
  }
}
