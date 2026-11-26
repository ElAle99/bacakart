# BacaKart Mágico 0.4.0 — Seis GLB y calles amplias

Actualización del proyecto existente para Godot Engine 4.7.2 / GDScript. Conserva los seis pilotos, los cinco rivales, los cinco poderes, los tres circuitos, los desbloqueos, las tres vueltas, los checkpoints, los derrapes, la cámara, el minimapa, los tiempos, las posiciones y el guardado.

## Descargar y jugar en Windows

1. [Descarga BacaKart Mágico 0.4.0 para Windows de 64 bits](https://github.com/ElAle99/bacakart/raw/refs/heads/main/build/BacaKart_Magico_0.4.0_Windows.zip).
2. Extrae el ZIP en una carpeta.
3. Abre **BacaKart_Magico.exe** y mantén **BacaKart_Magico.pck** en la misma carpeta. Puedes jugar sin instalar Godot.

Elige piloto, abre la tarjeta del circuito para seleccionar una pista desbloqueada y pulsa **¡VAMOS A CORRER!**. La salida tiene dos filas de tres karts, con cámara más amplia durante la cuenta atrás. Al terminar puedes repetir o volver al selector.

| Control | Acción |
| --- | --- |
| W / ↑ | Acelerar |
| S / ↓ | Frenar y después retroceder |
| A D / ← → | Girar |
| Espacio + dirección | Derrapar; mantener más de 0.7 s y soltar para obtener impulso |
| E | Usar poder |
| Q | Mirar atrás |
| R | Volver al último punto de carretera validado |
| Esc | Pausar / continuar |

## Vehículos personalizados

Se utilizan los seis GLB originales aportados en `assets/veiculos/models`, sin modificar sus archivos ni ampliar su escala:

| Piloto | GLB |
| --- | --- |
| KAI | `01_KAI_Aventurero_Naranja.glb` |
| LILA | `02_LILA_Nebulosa_Violeta.glb` |
| TUKO | `03_TUKO_Turquesa_Tropical.glb` |
| BUBI | `04_BUBI_Inventor_Amarillo.glb` |
| NEREA | `05_NEREA_Ola_Celeste.glb` |
| ROKO | `06_ROKO_Rojo_Guerrero.glb` |

Los modelos conservan escala 1.0 y materiales PBR. La representación anterior del kart se sustituyó por las escenas importadas. Los pilotos originales permanecen sentados, con brazos ajustados al volante. Las cuatro ruedas giran según velocidad y radio; las delanteras tienen dirección independiente. La suspensión visual mantiene contacto con el asfalto en curvas, puentes, rampas y aterrizajes. El enlace de ruedas se valida mediante geometría, posición y jerarquía, no solo por sus nombres.

El menú muestra el vehículo 3D real de cada piloto. Las imágenes PNG del paquete de modelos no se usan para representar el juego.

## Carreteras ampliadas

| Circuito | Longitud por vuelta | Anchura principal | Checkpoints |
| --- | ---: | ---: | ---: |
| Vuelta al Fuerte de San Felipe | 1.638 km | 14–16 m | 26 |
| Gran Premio de San Joaquín | 2.152 km | 14–16 m | 34 |
| Muelle Mágico de la Laguna | 2.500 km | 14–16 m | 39 |

Se amplió la malla real de carretera, sus límites de circulación y los elementos laterales. Las rectas alcanzan 16 m y las curvas disponen de margen adicional. El desvío del mercado tiene 12 m y sus uniones se recortan para evitar asfalto duplicado y bordillos atravesando el enlace. Los puentes de carrera mantienen 14–16 m, y los muelles turísticos decorativos tienen plataformas de 12 m; estos últimos conservan su función escénica y no son nuevas rutas de competición.

Se redondearon únicamente los retornos muy cerrados junto a la salida de San Joaquín y Laguna. El diseño general se conserva; las longitudes cambian 0 %, +1.80 % y +1.37 % respecto a 0.3.0. La parroquia y su plaza se desplazaron para respetar el retorno suavizado. El minimapa usa los recorridos actualizados.

Los karts tienen colisiones orientadas ajustadas a su tamaño real. Caben tres en paralelo con separación. La IA ocupa tres carriles, busca huecos y responde al tráfico; conserva las velocidades y aceleración originales. Las colisiones de conos y bordes también se ajustaron a los nuevos vehículos.

## Progresión y poderes

El Fuerte está abierto inicialmente. Un podio en el Fuerte abre San Joaquín; un podio en San Joaquín abre Laguna; un podio final muestra y guarda la copa 3D. Se pueden repetir los circuitos abiertos.

**El guardado sigue usando `user://career_v030.cfg` para conservar el progreso de 0.3.0.** Normalmente está en `%APPDATA%\Godot\app_userdata\BacaKart Mágico\career_v030.cfg`. La actualización no borra desbloqueos, podios ni mejores tiempos. Los tiempos históricos se conservan aunque dos retornos hayan variado ligeramente.

Continúan los poderes: impulso turquesa, escudo de burbuja, remolino, flor-trampa y brújula atajo. Las cajas reaparecen a los cinco segundos y ahora se distribuyen en tres columnas. La brújula no puede saltarse el siguiente checkpoint.

## Proyecto y organización

Importa `project.godot` en Godot 4.7.2, deja que importe los GLB y pulsa F5. La escena inicial sigue siendo `scenes/main.tscn`.

- `scripts/vehicle_visual.gd`: importación visual, validación geométrica de ruedas, asiento y contacto con la carretera.
- `scripts/kart.gd`: conducción existente, animación de ruedas y respuesta de colisiones.
- `scripts/track.gd`: perfil de anchura, malla vial, consulta de superficie y uniones del mercado.
- `scripts/main.gd`: carrera, parrilla, tráfico de IA, cámara y contacto entre karts.
- `scripts/course_scenery.gd`: reubicación de edificios, vegetación y mobiliario.
- `scripts/course_catalog.gd`: trazados conservados con ajustes locales de curvatura.
- `scenes/courses/`: las tres escenas independientes.
- `scripts/career_progress.gd`: formato de progreso compatible con 0.3.0.
- `assets/veiculos/`: seis GLB y documentación original aportada.

Las copias de seguridad se conservan en `backups/version_0.3.0_codigo.zip` y `backups/version_0.3.0_Windows.zip`. Para restaurar una copia, extráela en otra carpeta limpia.

## Pruebas

Informe detallado: `tools/VALIDACION_0.4.0.md`.

Se probaron los seis modelos, materiales, cuatro ruedas, dirección, contacto con pendientes y enlaces con grupos renombrados. Se comprobaron tres karts en paralelo, parrillas sin solapamientos, ambos bordes y obstáculos visibles. Los bordes de las tres carreteras no presentan intersecciones; el desvío se comprueba por cobertura y ausencia de superficies duplicadas.

Las pruebas de carrera ejecutan tres vueltas de los seis corredores en cada circuito con la lógica real del motor. Incluyen controles, derrape, cinco poderes, cajas, checkpoints, recuperación y desbloqueos. Las pruebas usan archivos de progreso independientes; no alteran la partida del jugador.

```powershell
godot --headless --path . --script tools/test_glb_v040.gd
godot --headless --path . --script tools/test_wide_geometry.gd
godot --headless --path . --script tools/test_junction_v040.gd
godot --headless --path . --script tools/test_collisions_v040.gd
godot --headless --path . --script tools/test_v040.gd
godot --path . --script tools/capture_v040.gd
godot --path . --script tools/benchmark_v040.gd
```

No se ha realizado una partida humana completa ni un benchmark térmico durante una carrera entera. Los FPS del archivo `tools/v040_benchmark.txt` son muestras cortas a 1280 × 720 con seis GLB sobre una RTX 3050 Laptop GPU; no garantizan una tasa constante en todos los sectores. El modelo exacto de CPU no se verificó.

## Exportar

```powershell
godot --headless --path . --export-release "Windows Desktop" build/BacaKart_Magico.exe
```

Instala las plantillas de exportación de tu versión de Godot desde **Editor → Administrar plantillas de exportación** antes de ejecutar el comando. La distribución de Windows incluye capturas, instrucciones, pruebas y licencias.

La física sigue siendo arcade en GDScript, con tracción, derrape, gravedad y aterrizaje. Se conservan sonidos sintetizados; no se añadieron música ni multijugador. Fuentes y licencias en `LICENSE.md` y `assets/veiculos/FUENTES_INTEGRACION.md`.