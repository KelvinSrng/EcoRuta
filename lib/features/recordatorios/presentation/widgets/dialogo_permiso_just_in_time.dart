import 'package:flutter/material.dart';

import '../../../../core/tema/tema_app.dart';
import '../../../../core/textos/textos_es.dart';

class DialogoPermisoJustInTime extends StatelessWidget {
  const DialogoPermisoJustInTime({super.key});

  static Future<bool> mostrar(BuildContext context) async {
    final bool? resultado = await showDialog<bool>(
      context: context,
      builder: (_) => const DialogoPermisoJustInTime(),
    );
    return resultado ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData tema = Theme.of(context);
    return Dialog(
      key: const Key('dialogo_permiso_just_in_time'),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.notifications_active_outlined,
                      color: ColoresEstado.verdeConfirmadoTexto,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      TextosEs.permisoJustInTimeTitulo,
                      style: tema.textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                TextosEs.permisoJustInTimeMensaje,
                style: tema.textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  TextButton(
                    key: const Key('boton_permiso_ahora_no'),
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text(TextosEs.permisoJustInTimeAhoraNo),
                  ),
                  FilledButton(
                    key: const Key('boton_permiso_continuar'),
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text(TextosEs.permisoJustInTimeContinuar),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
