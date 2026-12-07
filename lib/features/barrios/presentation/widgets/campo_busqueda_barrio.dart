import 'package:flutter/material.dart';

import '../../../../core/textos/textos_es.dart';

class CampoBusquedaBarrio extends StatefulWidget {
  const CampoBusquedaBarrio({
    super.key,
    required this.consulta,
    required this.onChanged,
    required this.onLimpiar,
  });

  final String consulta;
  final ValueChanged<String> onChanged;
  final VoidCallback onLimpiar;

  @override
  State<CampoBusquedaBarrio> createState() => _CampoBusquedaBarrioState();
}

class _CampoBusquedaBarrioState extends State<CampoBusquedaBarrio> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.consulta);
  }

  @override
  void didUpdateWidget(covariant CampoBusquedaBarrio oldWidget) {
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
      label: TextosEs.buscarBarrioLabel,
      hint: TextosEs.buscarBarrioHint,
      textField: true,
      child: TextField(
        key: const Key('campo_busqueda_barrio'),
        controller: _controller,
        onChanged: widget.onChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          labelText: TextosEs.buscarBarrioLabel,
          hintText: TextosEs.buscarBarrioHint,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: widget.consulta.isNotEmpty
              ? IconButton(
                  key: const Key('boton_limpiar_busqueda'),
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
