import 'package:flutter/material.dart';

import '../../../../core/tema/tema_app.dart';
import '../../../../core/textos/textos_es.dart';
import '../../domain/anticipacion_recordatorio.dart';

class SelectorAnticipacion extends StatelessWidget {
  const SelectorAnticipacion({
    super.key,
    required this.seleccionada,
    required this.onSeleccionar,
  });

  final AnticipacionRecordatorio seleccionada;
  final ValueChanged<AnticipacionRecordatorio> onSeleccionar;

  @override
  Widget build(BuildContext context) {
    final ThemeData tema = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              TextosEs.recordatoriosAnticipacionTitulo,
              style: tema.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              TextosEs.recordatoriosAnticipacionSubtitulo,
              style: tema.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            RadioGroup<AnticipacionRecordatorio>(
              groupValue: seleccionada,
              onChanged: (AnticipacionRecordatorio? valor) {
                if (valor != null) {
                  onSeleccionar(valor);
                }
              },
              child: Column(
                children: AnticipacionRecordatorio.values.map(
                  (AnticipacionRecordatorio opcion) {
                    final bool esSugerida =
                        opcion == AnticipacionRecordatorio.min30;
                    final bool activa = opcion == seleccionada;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Semantics(
                        container: true,
                        button: true,
                        selected: activa,
                        label: esSugerida
                            ? '${opcion.etiqueta}, ${TextosEs.anticipacionSugeridaBadge}'
                            : opcion.etiqueta,
                        child: InkWell(
                          key: Key('opcion_anticipacion_${opcion.minutos}'),
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => onSeleccionar(opcion),
                          child: Container(
                            constraints: const BoxConstraints(
                              minHeight: TemaApp.alturaTactilMinima,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: activa
                                  ? ColoresEstado.verdeConfirmadoFondo
                                  : Colors.white,
                              border: Border.all(
                                color: activa
                                    ? ColoresEstado.verdeConfirmadoBorde
                                    : Colors.grey.shade300,
                                width: activa ? 1.5 : 1,
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: <Widget>[
                                Radio<AnticipacionRecordatorio>(
                                  value: opcion,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: <Widget>[
                                      Text(
                                        opcion.etiqueta,
                                        style:
                                            tema.textTheme.bodyLarge?.copyWith(
                                          fontWeight: activa
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          color: activa
                                              ? ColoresEstado
                                                  .verdeConfirmadoTexto
                                              : null,
                                        ),
                                      ),
                                      if (esSugerida)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: ColoresEstado.grisCacheFondo,
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            TextosEs.anticipacionSugeridaBadge,
                                            style: tema.textTheme.labelSmall
                                                ?.copyWith(
                                              color:
                                                  ColoresEstado.grisCacheTexto,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
