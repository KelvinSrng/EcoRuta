import 'package:flutter/material.dart';

import '../../../../core/textos/textos_es.dart';

class CampoBusquedaResiduo extends StatefulWidget {
  const CampoBusquedaResiduo({
    super.key,
    required this.consulta,
    required this.onChanged,
    required this.onLimpiar,
  });

  final String consulta;
  final ValueChanged<String> onChanged;
  final VoidCallback onLimpiar;

  @override
  State<CampoBusquedaResiduo> createState() => _CampoBusquedaResiduoState();
}

class _CampoBusquedaResiduoState extends State<CampoBusquedaResiduo> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.consulta);
  }

  @override
  void didUpdateWidget(covariant CampoBusquedaResiduo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.consulta != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.consulta,
        selection: TextSelection.collapsed(offset: widget.consulta.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: TextosEs.buscarResiduoLabel,
      hint: TextosEs.buscarResiduoHint,
      textField: true,
      child: TextField(
        key: const Key('campo_busqueda_residuo'),
        controller: _controller,
        onChanged: widget.onChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          labelText: TextosEs.buscarResiduoLabel,
          hintText: TextosEs.buscarResiduoHint,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: widget.consulta.isNotEmpty
              ? IconButton(
                  key: const Key('boton_limpiar_busqueda_residuo'),
                  icon: const Icon(Icons.clear),
                  tooltip: TextosEs.limpiarBusqueda,
                  onPressed: widget.onLimpiar,
                )
              : null,
        ),
      ),
    );
  }
}
