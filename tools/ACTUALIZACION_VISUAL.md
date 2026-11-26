# Actualización visual 0.2.0

Se ha ampliado el proyecto existente. El trazado y los índices de checkpoints, la aceleración, frenado, derrape, recuperación, IA, tres vueltas y cinco poderes conservan sus reglas. Copia del código anterior: `backups/version_inicial.zip`.

## Arte 3D original

- Carrocerías modeladas con anillos de sección elíptica y superficies continuas (`ArrayMesh`), morro, pontones, alerón, soportes metálicos, faros emisivos y doble escape. Pintura con clearcoat, metal y rugosidad diferenciados.
- Neumáticos toroidales con relieve de rodadura, aros y radios. Las ruedas giran con la marcha; los ejes delanteros muestran la dirección.
- Seis personajes con rasgos faciales, manos, brazos, piernas y accesorios diferentes. Pivotes animados para inclinación, vibración suave y gesto de victoria.
- Palmeras con troncos curvados, anillos y hojas modeladas mediante cintas de malla. Jardines, árboles de copa, flores, cocos y piedras.
- Casas con tejados inclinados, nervios de teja, contraventanas y jardineras. Iglesia inspirada en San Joaquín, letrero turístico de letras extruidas, kayaks, sombrillas, camastros, faroles y muelles con tablones y palapas.
- Bordillos continuos, postes, barandillas, flechas y banderines. Texturas procedurales de asfalto y arena, agua con reflejos y normales animadas.

Toda la escena se renderiza como geometría real en Godot. No se emplean imágenes de carreras ni fondos 2D para simular los gráficos. Las capturas de `tools/` son solo documentación, excluidas del ejecutable.

## Render y presentación

Forward+ / Vulkan, MSAA 2×, sombras direccionales, oclusión ambiental a media resolución, reflejos del cielo, tone mapping Filmic, niebla ligera y glow. Cielo procedural y grupos de nubes 3D. Resolución base 1280 × 720.

Menú con presentación 3D del piloto seleccionado y botones con estados visuales. HUD de posición, vuelta, tiempo, velocidad, carga de derrape, poder y minimapa. Cámara con posición, objetivo y rotación suavizados, anticipación según velocidad y campo de visión dinámico.

Escapes animados al acelerar, chispas al derrapar, ráfagas y ondas al recoger o usar poderes y confeti al cruzar la meta.

## Optimización y límites

Mallas estáticas agrupadas por material, incluidos elementos de ruedas que conservan sus pivotes animados; materiales compartidos; geometría de detalle moderado; sin luces puntuales con sombras ni iluminación global en tiempo real. El benchmark real y sus condiciones se guardan en `benchmark.txt`. La última muestra registrada dio 100.2 FPS de media, 9.98 ms por fotograma y percentil 95 de 8.77 ms; el promedio incluye algunos fotogramas atípicamente lentos, por eso puede superar el percentil 95. Estos valores corresponden a una muestra corta del inicio del circuito, no a una carrera completa.

Este acabado sigue siendo estilizado y procedural; no equivale a personajes esculpidos y animados por un equipo de arte comercial. Conserva la física arcade sobre un plano y decorados sin colisión. No se añadieron nuevas pistas, música ni multijugador.

## Verificación

- `test_race.gd`: tres vueltas de los seis pilotos, aceleración/frenado, poderes, cajas, checkpoints y pausa.
- `test_visuals.gd`: selección de los seis modelos, supervivencia de pivotes tras el agrupado, efectos de escudo e impulso, resultados, menú y reinicio.
- `visual_review.gd`: capturas reales del menú, piloto, carrera y escudo sobre RTX 3050 Laptop GPU con Vulkan.
- `benchmark.gd`: muestra de 480 fotogramas tras 100 de calentamiento, seis corredores con IA, 720p; no es garantía de rendimiento durante una carrera completa.
- Exportación y arranque del ejecutable: registro en `upgrade_export.log` y `upgrade_export_runtime.log`.

Los avisos de certificados y de caché/configuración en AppData provienen del entorno restringido de ejecución. Se revisan por separado de los errores de scripts. El arranque del ejecutable con acceso normal a AppData terminó sin estos avisos, con `PASS: exported race running; speed=7.0; racers=6`. Algunas ejecuciones breves de pruebas headless emitieron avisos de referencias pendientes al cerrar durante efectos activos; una ejecución de diagnóstico de la prueba visual con liberación de la escena no los reprodujo. No se ha realizado una partida humana completa.
