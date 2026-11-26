# Validación de BacaKart Mágico 0.3.0

Fecha: 5 de noviembre de 2026. Godot 4.7.2 oficial para Windows x64. Render real: Vulkan / Forward+ sobre NVIDIA GeForce RTX 3050 Laptop GPU.

## Circuitos medidos

| Escena | Longitud por vuelta | Carrera de 3 vueltas | Checkpoints |
| --- | ---: | ---: | ---: |
| `scenes/courses/fort.tscn` | 1 637.90 m | 4.91 km | 26 |
| `scenes/courses/town.tscn` | 2 113.46 m | 6.34 km | 33 |
| `scenes/courses/lagoon.tscn` | 2 466.15 m | 7.40 km | 38 |

Son tres trazados nuevos definidos por puntos de control diferentes y muestreo de curvas cerradas. No se utiliza el óvalo de la versión 0.2.0 ampliado. Los metros corresponden a unidades de Godot tratadas como metros; carretera de 12 m y desvío urbano de 9 m. La distancia inicial de parrilla adelanta unos pocos metros respecto a la línea de meta.

Como comparación, la fórmula y las 180 muestras del circuito anterior de 0.2.0 dan **372.95 m**. Los nuevos recorridos equivalen aproximadamente a **4.4, 5.7 y 6.6 veces** esa longitud, respectivamente.

## Pruebas ejecutadas en el motor

`tools/test_v030.gd`, semilla 30105, integración con la escena principal:

- Los seis corredores completaron tres vueltas en cada uno de los tres circuitos. Se verificó `lap == 4`, que indica tres vueltas finalizadas.
- Se ejecutaron las mismas físicas, navegación, colisiones entre karts, cajas y poderes del juego, a pasos de 1/60 s, sin renderizado. La simulación duró aproximadamente 230, 299 y 310 segundos por carrera hasta la llegada del último corredor.
- Ningún corredor superó el límite de prueba del 2 % de fotogramas conduciendo fuera del asfalto. En la última ejecución, el máximo fue 0.717 %. Los valores de desviación lateral máxima del registro incluyen también la desaceleración posterior a la meta.
- En el tercer circuito los seis corredores realizaron seis saltos cada uno durante las tres vueltas.
- Aceleración y frenado mediante acciones de entrada, derrape mantenido con dirección y carga de impulso al soltar; consumo de los cinco poderes; escudo, flor y cajas con reaparición.
- Rechazo de teletransporte y de cruces de meta sin los checkpoints en orden. La recuperación utiliza el último punto validado. La brújula solo adelanta hasta antes del siguiente checkpoint.
- Comprobación del corredor alternativo del mercado, y exclusión de casas dentro del corredor de circulación.
- Pruebas de topología de la línea central: cero intersecciones no adyacentes. Separación mínima entre tramos no locales: 36.77, 19.93 y 17.13 m. Separación entre muestras consecutivas: aproximadamente 3.34–3.57 m, sin segmentos faltantes; la malla vial une todos los segmentos, incluida la unión final.

Resultado: **0 fallos**. Registro y valores: `v030_tests.log` y `v030_tests.txt`.

`tools/test_visuals.gd`: comprobados los seis modelos y su selección, los pivotes de ruedas después del agrupado, escudo, impulso, resultados y reinicio desde el menú. Las casas, árboles y decorados no tienen colisiones ocultas; los conos urbanos tienen una respuesta de colisión visible y las barreras limitan el borde exterior de la carretera.

## Guardado y desbloqueos

Probados: inicio con solo nivel 1, cuarto puesto sin desbloqueo, podio en nivel 1 que abre nivel 2, podio en nivel 2 que abre nivel 3 y podio final que concede la copa. Escritura mediante archivo temporal y sustitución del archivo de carrera; recarga de mejores tiempos y podios.

`tools/test_save_restart.gd` se ejecutó en **dos procesos distintos** de Godot: el primero escribió un archivo de prueba en el directorio real `user://`, y el segundo recuperó los tres desbloqueos, los tiempos y la copa. Ambos terminaron correctamente. Se utilizaron archivos de QA separados; no se modificó el progreso real del jugador.

## Renderizado y capturas

`tools/capture_v030.gd` ejecutó las tres escenas con Vulkan. Se revisaron las imágenes del fuerte, la parroquia y el circuito de laguna, además de los tres HUD, el selector inicialmente bloqueado y la copa 3D. Las tomas panorámicas y el estado de copa se preparan mediante el script de captura; no pretenden documentar una partida humana.

Capturas principales: `v030_circuito_1.png`, `v030_circuito_2.png`, `v030_circuito_3.png`. Son imágenes del render 3D real, no fondos utilizados por el juego.

## Exportación Windows

Se generaron `BacaKart_Magico.exe` y `BacaKart_Magico.pck` mediante la plantilla oficial Windows x64 de Godot 4.7.2. La prueba `--qa-courses` arrancó la **exportación release** con Vulkan y seis karts, recorrió automáticamente el inicio de los tres niveles durante 12 segundos simulados por nivel y terminó con código de salida **0**. El progreso registrado fue aproximadamente 280, 276 y 308 m; en el nivel 3 también se confirmó un salto. Registro: `v030_export_runtime.log`.

Esta comprobación de la exportación verifica carga, render y conducción inicial; las tres vueltas completas de cada corredor se verificaron en las pruebas de integración sin render indicadas arriba.

Además, se ejecutó la propia exportación release con `--headless --fixed-fps 60 -- --qa-courses --qa-full-race`: los **seis corredores finalizaron las tres vueltas en los tres niveles** y el proceso terminó con salida **0**. El registro `v030_export_full_races.log` muestra `laps=[4, 4, 4, 4, 4, 4]` para cada circuito. Esta segunda comprobación completa se ejecuta sin renderizado, usando el PCK y el ejecutable que se distribuyen.

## Rendimiento

`tools/benchmark_v030.gd`: 120 fotogramas de calentamiento y 360 medidos al inicio de cada circuito, seis corredores, 1280 × 720, Forward+, MSAA 2×, sombras, oclusión ambiental y glow. Medias finales: **141.1 / 144.3 / 144.2 FPS**; percentil 95 de tiempo por fotograma: 9.59 / 8.93 / 8.94 ms. Estas muestras parecen alcanzar el límite de presentación de la pantalla; no representan un benchmark sin límite de FPS. Son mediciones orientativas del entorno de trabajo, con posibles tareas de preparación ejecutándose en el host.

No se midió una carrera completa con renderizado ni el comportamiento térmico sostenido de la laptop. No se garantiza esa tasa en todos los sectores o equipos. El modelo exacto del procesador no se verificó. Datos en `v030_benchmark.txt`.

## Alcance de la comprobación

Se realizaron carreras completas automatizadas sin render, pruebas reales de render y comprobaciones de arranque de la exportación. No se realizó una partida humana completa ni una inspección manual de cada metro del escenario. Las construcciones son interpretaciones estilizadas originales, no reconstrucciones históricas exactas.

El entorno restringido de algunas pruebas emitió avisos de certificados, permisos de caché/configuración en AppData y referencias pendientes al cerrar con efectos activos. No se detectaron errores de GDScript o shaders en las ejecuciones finales de las escenas. El render y las pruebas de persistencia con acceso normal a AppData se ejecutaron sin esos errores de permisos.
