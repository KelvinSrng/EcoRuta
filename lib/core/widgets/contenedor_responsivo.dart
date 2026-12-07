import 'package:flutter/material.dart';

import '../tema/tema_app.dart';

class ContenedorResponsivo extends StatelessWidget {
  const ContenedorResponsivo({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.maxWidth = TemaApp.anchoMaximoContenido,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}
