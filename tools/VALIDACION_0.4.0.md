# Validación de BacaKart Mágico 0.4.0

Proyecto existente actualizado con Godot Engine 4.7.2, GDScript y Forward+. Se conserva la versión anterior en `backups/version_0.3.0_codigo.zip` y `backups/version_0.3.0_Windows.zip`.

## Vehículos

Se importaron los seis archivos GLB aportados en `assets/veiculos/models`, asociados a KAI, LILA, TUKO, BUBI, NEREA y ROKO. Los SHA256 originales permanecen sin cambios. Escala de los GLB y de los vehículos en carrera y menú: **1.0**. Ancho medido: **2.384 m**; longitud aproximada: **3.53–3.58 m**.

La inspección con Godot encontró un grupo de carrocería, dos grupos de dirección con ruedas hijas y dos grupos de ruedas traseras. Cada rueda contiene siete mallas agrupadas por material, con centros aproximadamente en X ±0.91, Y 0.445 y Z -0.99 / +1.01. No se enlazan únicamente por los nombres: se validan dimensiones, eje, posición del pivote y descendientes, y se elige el grupo más profundo de cada rueda. La prueba también renombra los grupos antes de enlazarlos y vuelve a detectar correctamente las cuatro ruedas y los dos soportes de dirección.

El giro se calcula con velocidad/radio sobre X; las ruedas delanteras conservan su giro independiente en Y. El contacto visual usa el radio medido de la geometría y la altura del asfalto en cada rueda, incluyendo inclinación de carrocería, dirección y suspensión visual. En las muestras de recta, puente y rampas, los vértices inferiores de los seis modelos quedaron **0.0202–0.0342 m sobre la superficie**, sin atravesarla. Se alineó la carrocería al aterrizar para evitar que una inclinación residual empuje los guardabarros contra las ruedas.

Se reutilizan los pilotos y sus animaciones, con asiento y alcance de brazos ajustados. Se conservan los materiales PBR originales: entre 45 y 47 superficies por modelo, todas con material asignado. No se utiliza la antigua carrocería procedural ni imágenes de los vehículos para renderizarlos. Las vistas previas del menú son escenas GLB reales.

Pruebas: `test_glb_v040.gd`, `v040_glb_tests.txt`, `glb_inspection.txt` y comprobación de SHA256.

## Carreteras y colisiones

| Circuito | Longitud 0.3.0 | Longitud 0.4.0 | Variación | Anchura principal |
| --- | ---: | ---: | ---: | ---: |
| Fuerte de San Felipe | 1637.90 m | 1637.90 m | 0 % | 14–16 m |
| San Joaquín | 2113.46 m | 2151.53 m | +1.80 % | 14–16 m |
| Muelle Mágico | 2466.15 m | 2499.82 m | +1.37 % | 14–16 m |

No se escalaron los circuitos completos ni los vehículos. Se amplió la malla vial mediante anchos por vértice compartidos: rectas de hasta 16 m, carretera principal de al menos 14 m y zonas de curva con margen adicional. La consulta de superficie, el terreno lento y la colisión de borde interpolan esos mismos anchos.

Se redondearon localmente los retornos cercanos a la salida de San Joaquín y Laguna. El radio mínimo pasó de unos 5.43 y 4.33 m a **14.73 y 14.76 m**. Se conserva el recorrido general y su identidad; la parroquia y su plaza se reubicaron para no invadir el retorno suavizado. El Fuerte mantiene exactamente su longitud.

El desvío del mercado tiene **12 m**. Sus triángulos se recortan geométricamente contra la avenida para eliminar superficies coplanares duplicadas en las dos uniones; se omiten los bordillos que quedarían atravesando la zona de enlace. Los puentes de carrera conservan **14–16 m** de calzada y apoyos más anchos. Los muelles turísticos decorativos se ampliaron a **12 m** de plataforma; conservan su función escénica, sin convertirse en nuevos recorridos competitivos.

La prueba de las uniones comprobó los 108 triángulos emitidos para el desvío: cero intersecciones de área superior a 0.001 m² con la avenida y cero muestras sin cobertura al recorrer centro y lados de la calle alternativa. No se resolvió el problema elevando una carretera sobre otra, sino recortando la geometría.

Se desplazaron bordillos, barandillas, señales, árboles, jardines, casas, espectadores, arcos y bandas de turbo según la anchura real. Se verificó que las casas respeten la separación de la calzada. Los bordes izquierdo y derecho de las tres mallas principales presentan **cero intersecciones** en la prueba geométrica; los tramos están conectados con vértices comunes. El minimapa sigue la nueva línea de recorrido y el desvío.

Las colisiones entre karts utilizan rectángulos orientados de aproximadamente 2.44 × 3.66 m, ajustados a los GLB. La parrilla tiene tres columnas y dos filas, con 3.4 m entre columnas y 5.2 m entre filas. Las pruebas no detectaron solapamientos y verificaron tres karts en paralelo, ambos bordes de cada pista y separación tras contacto. Se corrigió una condición anterior que impedía generar los conos urbanos y se verificó su colisión visible.

Pruebas: `test_wide_geometry.gd`, `test_junction_v040.gd`, `test_collisions_v040.gd` y sus registros.

## Mecánicas y progresión

Los seis corredores completaron tres vueltas en los tres circuitos mediante integración real del motor sin renderizado. El registro comprueba `lap == 4` para los seis al terminar cada carrera. En la última prueba de integración se registró **0 % de fotogramas activos fuera del asfalto** en los seis corredores de los tres circuitos. El nivel 3 mantiene sus saltos y turbo; los corredores realizaron cinco o seis saltos durante la carrera según su velocidad al llegar a cada rampa.

Se conservaron la aceleración, frenado, velocidades base, límite de impulso y parámetros físicos de derrape. El sesgo original de ritmo de cada piloto se separó de la anchura de su carril para que ampliar las trayectorias no cambie sus estadísticas. La IA distribuye trayectorias entre tres carriles, busca huecos para adelantar y reduce temporalmente el acelerador si hay tráfico.

Pasaron las comprobaciones de entrada, derrape mantenido y liberación de impulso, cinco poderes, cajas, checkpoints secuenciales, rechazo de atajos por teletransporte y recuperación. Continúan posición, tiempo, tres vueltas, HUD, selección de pilotos y resultados. La prueba de progresión verifica podios, niveles bloqueados, desbloqueos y persistencia de la copa.

Se mantiene **`user://career_v030.cfg`** para conservar los desbloqueos y récords existentes de 0.3.0; la actualización no borra ese archivo. Las pruebas usan archivos de QA independientes. Los récords históricos se conservan, aunque dos retornos hayan cambiado ligeramente de longitud.

Prueba principal: `tools/test_v040.gd`, resultados en `v040_tests.txt` y `v040_tests.log`.

## Render, rendimiento y entrega

Se ejecutó Godot con Vulkan / Forward+ sobre NVIDIA GeForce RTX 3050 Laptop GPU y se capturaron los seis modelos en el menú y los tres escenarios ampliados. Se conservan sombras, MSAA 2×, oclusión ambiental a media resolución, glow, materiales compartidos y agrupado por sectores para el escenario.

El benchmark se guarda en `v040_benchmark.txt`: 120 fotogramas de calentamiento y 360 de muestra al inicio de cada circuito, seis GLB y sus pilotos, 1280 × 720. Son muestras cortas; no garantizan rendimiento térmico sostenido ni FPS constantes en todo el recorrido. No se verificó el modelo exacto de CPU.

La última pasada registró medias de **121.0 / 145.0 / 104.9 FPS** para Fuerte, San Joaquín y Laguna, respectivamente. El percentil 95 del tiempo por fotograma fue **25.89 / 10.21 / 25.21 ms**: hubo picos de tiempo de cuadro en dos muestras, por lo que no se afirma que mantenga 60 FPS constantes. Las cifras variaron entre pasadas en el entorno de trabajo; se incluyen los datos finales, no solo los mejores resultados.

La validación del ejecutable exportado se registra por separado en `v040_export_runtime.log` y `v040_export_full_races.log`. No se ha realizado una partida humana completa ni una revisión manual de cada metro del escenario. Algunos procesos headless restringidos emiten avisos de certificados, caché o referencias pendientes al cerrar con efectos activos; se distinguen de errores de scripts o de importación.

La exportación oficial Windows x64 de Godot 4.7.2 se ejecutó con Vulkan en los tres circuitos y verificó los seis GLB, cuatro ruedas y dos soportes de dirección por kart. Terminó con código **0**. También se ejecutó el propio `.exe` sin render, con simulación acelerada: los seis corredores completaron tres vueltas en los tres circuitos (`laps=[4,4,4,4,4,4]`), y el proceso terminó con código **0**. Duraciones simuladas hasta la llegada del último corredor: aproximadamente 229, 318 y 317 s. Los archivos de QA del ejecutable están separados del progreso real del jugador.

La prueba de guardado también se ejecutó en dos procesos distintos usando un archivo aislado en `user://`: el segundo recuperó desbloqueos, mejores tiempos y copa del primero. El test de interfaz verificó los seis pilotos, ruedas, escudo, impulso, pausa del vehículo y cronómetro, pantalla de resultados y reinicio. Las capturas finales incluyen seis vehículos en selección, tres panorámicas, tres parrillas y un puente; corresponden al render 3D real de la versión entregada.
