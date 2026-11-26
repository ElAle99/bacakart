# Comprobaciones

Fecha: 4 de noviembre de 2026. Motor instalado: Godot 4.7.2 stable, Windows x64.

- Importación del proyecto y compilación de GDScript con el editor headless.
- Integración en el motor: los seis karts completaron tres vueltas con checkpoints ordenados en simulación a pasos de 1/60 s.
- Entrada de aceleración y frenado del kart de jugador comprobada con acciones de teclado.
- Ejecución y consumo de los cinco poderes, creación de flor y activación del escudo.
- Recogida de caja y temporizador de reaparición.
- Cruce de meta sin checkpoints: no suma vuelta.
- Pausa: la posición permanece fija.
- Render real OpenGL 3.3 sobre NVIDIA GeForce RTX 3050 Laptop GPU; captura en `preview.png`. Se corrigió el orden de los vértices de la carretera tras inspeccionar el render.

La simulación prueba lógica de conducción; no sustituye una sesión humana completa. No se midieron FPS sostenidos. Los registros del entorno restringido incluyen avisos de certificados y permisos de caché/configuración de Godot en AppData; no son errores de scripts. La prueba de integración también emite un aviso de referencias pendientes al salir después de crear temporizadores de efectos.

Exportacion Windows x64: generados build/BacaKart_Magico.exe y su PCK con la plantilla oficial 4.7.2. El ejecutable se inicio con render OpenGL y seis corredores; la comprobacion de cinco segundos de aceleracion termino con PASS y salida 0. Registro: export_runtime.log.
