import 'package:flutter/material.dart';

import '../tema/tema_app.dart';
import '../textos/textos_es.dart';

class ShellPrincipal extends StatelessWidget {
  const ShellPrincipal({
    super.key,
    required this.indiceActual,
    required this.onCambiarIndice,
    required this.cuerpo,
  });

  final int indiceActual;
  final ValueChanged<int> onCambiarIndice;
  final Widget cuerpo;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool usarRail =
            constraints.maxWidth >= TemaApp.puntoQuiebreEscritorio;
        if (usarRail) {
          return Scaffold(
            body: Row(
              children: <Widget>[
                NavigationRail(
                  key: const Key('barra_navegacion_rail'),
                  selectedIndex: indiceActual,
                  onDestinationSelected: onCambiarIndice,
                  extended: constraints.maxWidth >= 980,
                  leading: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: ColoresMarca.verdeBosque,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.recycling,
                            color: Colors.white,
                          ),
                        ),
                        if (constraints.maxWidth >= 980) ...<Widget>[
                          const SizedBox(width: 10),
                          Text(
                            TextosEs.appTitle,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: ColoresMarca.verdeBosqueOscuro,
                                ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  // Lista no constante para que el tree-shaker web conserve cada `const Icon` literal.
                  // ignore: prefer_const_literals_to_create_immutables
                  destinations: <NavigationRailDestination>[
                    const NavigationRailDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(
                        Icons.home,
                        color: ColoresMarca.verdeBosqueOscuro,
                      ),
                      label: Text(TextosEs.tabInicio),
                    ),
                    const NavigationRailDestination(
                      icon: Icon(Icons.menu_book_outlined),
                      selectedIcon: Icon(
                        Icons.menu_book_outlined,
                        color: ColoresMarca.verdeBosqueOscuro,
                      ),
                      label: Text(TextosEs.tabGuia),
                    ),
                    const NavigationRailDestination(
                      icon: Icon(Icons.notifications_none_outlined),
                      selectedIcon: Icon(
                        Icons.notifications_none_outlined,
                        color: ColoresMarca.verdeBosqueOscuro,
                      ),
                      label: Text(TextosEs.tabAlertas),
                    ),
                    const NavigationRailDestination(
                      icon: Icon(Icons.local_shipping_outlined),
                      selectedIcon: Icon(
                        Icons.local_shipping,
                        color: ColoresMarca.verdeBosqueOscuro,
                      ),
                      label: Text(TextosEs.tabRecorrido),
                    ),
                  ],
                ),
                const VerticalDivider(
                  width: 1,
                  color: ColoresMarca.bordeTarjeta,
                ),
                Expanded(child: cuerpo),
              ],
            ),
          );
        }

        return Scaffold(
          body: cuerpo,
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: ColoresMarca.bordeTarjeta),
              ),
            ),
            child: NavigationBar(
              key: const Key('barra_navegacion_inferior'),
              selectedIndex: indiceActual,
              onDestinationSelected: onCambiarIndice,
              // ignore: prefer_const_literals_to_create_immutables
              destinations: <Widget>[
                const NavigationDestination(
                  key: Key('nav_tab_inicio'),
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(
                    Icons.home,
                    color: ColoresMarca.verdeBosqueOscuro,
                  ),
                  label: TextosEs.tabInicio,
                ),
                const NavigationDestination(
                  key: Key('nav_tab_guia'),
                  icon: Icon(Icons.menu_book_outlined),
                  selectedIcon: Icon(
                    Icons.menu_book_outlined,
                    color: ColoresMarca.verdeBosqueOscuro,
                  ),
                  label: TextosEs.tabGuia,
                ),
                const NavigationDestination(
                  key: Key('nav_tab_alertas'),
                  icon: Icon(Icons.notifications_none_outlined),
                  selectedIcon: Icon(
                    Icons.notifications_none_outlined,
                    color: ColoresMarca.verdeBosqueOscuro,
                  ),
                  label: TextosEs.tabAlertas,
                ),
                const NavigationDestination(
                  key: Key('nav_tab_recorrido'),
                  icon: Icon(Icons.local_shipping_outlined),
                  selectedIcon: Icon(
                    Icons.local_shipping,
                    color: ColoresMarca.verdeBosqueOscuro,
                  ),
                  label: TextosEs.tabRecorrido,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
