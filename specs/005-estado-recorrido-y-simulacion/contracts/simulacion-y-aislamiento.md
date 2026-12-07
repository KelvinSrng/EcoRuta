# Contrato: Aislamiento estricto y máquina de estados de simulación (`Demo`)

**Feature**: `005-estado-recorrido-y-simulacion` | **Principio**: III (Aislamiento estricto de simulaciones) y VII (Arquitectura tipada)

## 1. Frontera arquitectónica obligatoria (tiempo de compilación)

| Módulo / Dependencia | Estado real (`RecorridoOficialController`) | Simulación (`SimulacionRecorridoController`) |
|----------------------|--------------------------------------------|----------------------------------------------|
| `FirebaseFirestore` | Solo lectura puntual (`/estados_recorrido/{barrioId}`) | ❌ Prohibido importar o recibir |
| `PreferenciaBarrioStore` (`001`) | Lectura indirecta vía `barrioActivoControllerProvider` | ❌ Prohibido leer o escribir |
| `HorarioBarriosRepository` (`002`) | Lectura de apoyo contextual opcional | ❌ Prohibido leer o escribir |
| `GuiaResiduosRepository` (`003`) | Sin acceso | ❌ Prohibido leer o escribir |
| `PreferenciaRecordatoriosStore` / SO (`004`) | Sin acceso | ❌ Prohibido leer, reprogramar o simular notificaciones del SO |
| `FuenteSimulacionDemo` (en memoria) | ❌ Prohibido importar o usar como respaldo | ✅ Única fuente de datos (5 etapas genéricas fijas) |

## 2. Etiquetado persistente obligatorio (`FR-009`)

Mientras el modo `"Simulación (Demo)"` esté visible o activo en pantalla:
- Debe permanecer visible fuera del área desplazable o en la cabecera superior de la pestaña un contenedor de advertencia persistente que incluya:
  - **Icono**: `Icons.science_outlined` (o `Icons.play_circle_outline`)
  - **Texto explícito**: `"Simulación · Demo · Dato de ejemplo"`
  - **Color de apoyo**: Contraste ≥ 4.5:1 (`ColoresEstado.ambarAvisoTexto` sobre `ColoresEstado.ambarAvisoFondo` con borde `ColoresEstado.ambarAvisoBorde`)
  - **Nota aclaratoria**: `"Ejemplo educativo aislado en tu teléfono. No muestra cobertura GPS real ni envía notificaciones del sistema."`
- Cada tarjeta de etapa y mensaje de progreso incluye el prefijo `"Dato de ejemplo (Simulación)"` junto a un tiempo meramente ilustrativo (`"Ejemplo ilustrativo: ..."`).

## 3. Contrato de acciones y determinismo (`FR-010`)

| Método | Precondición | Efecto sobre `estadoReproduccion` | Efecto sobre `indiceEtapaActual` | Manejo de `Timer` |
|--------|--------------|-----------------------------------|----------------------------------|-------------------|
| `iniciar()` | `listo` o `completado` | `enCurso` | `0` (Paso 1 de 5) | Cancela previo e inicia `Timer.periodic(3 s)` |
| `pausar()` | `enCurso` | `pausado` | Conserva índice actual | Cancela `Timer` inmediatamente |
| `reanudar()` | `pausado` | `enCurso` | Conserva índice actual | Cancela previo e inicia `Timer.periodic(3 s)` |
| `reiniciar()` | Cualquier estado | `listo` | `0` (Paso 1 de 5) | Cancela `Timer` inmediatamente |
| `avanzarPaso()` | `indice < 4` | `completado` si llega a `4`; si era `enCurso` y `< 4`, pasa a `pausado` | `indice + 1` | Cancela `Timer` para lectura accesible sin saltos |
| `retrocederPaso()` | `indice > 0` | Si era `enCurso`, pasa a `pausado` | `indice - 1` | Cancela `Timer` para lectura accesible sin saltos |
| `dispose()` | Cierre de provider | — | — | Cancela `Timer` inmediatamente |

## 4. Verificabilidad de no contaminación

- Cambiar de barrio en `001` o abrir/ejecutar/pausar/reiniciar la simulación no escribe en `SharedPreferences`, no registra/cancela alarmas en `ProgramadorNotificacionesLocales` (`004`) y no ejecuta llamadas a `FirebaseFirestore`.
- Al volver al selector `"Estado real"`, la UI consulta únicamente `RecorridoOficialController`, mostrando siempre la condición verificable real del barrio activo (o `"Sin barrio activo"` / `"Sin seguimiento en tiempo real publicado"`).
