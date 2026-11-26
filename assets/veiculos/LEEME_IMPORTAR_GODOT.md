# BacaKart Mágico — Vehículos 3D (GLB)

**Contenido:** seis modelos `.glb` reales, materiales PBR, ruedas separadas, carrocerías, asientos y accesorios individuales según estilo.

**Importante:** son recreaciones **procedurales estilizadas** basadas en las imágenes de referencia; **no son conversiones 3D exactas** de las fotos ni contienen personajes/pilotos. Los modelos 3D se construyeron específicamente para este proyecto, sin descargar ni incorporar assets ajenos.

## Vehículos

1. KAI — Kart aventurero naranja (compás, defensas, motor trasero, escape, ruedas todoterreno)
2. LILA — Kart mágico violeta (óptica central, brillos y decoraciones curvas)
3. TUKO — Kart turquesa tropical (accesorios de hojas y detalles acuáticos)
4. BUBI — Kart amarillo inventor (engranajes, accesorios mecánicos)
5. NEREA — Kart celeste acuático (aletas y detalles luminosos)
6. ROKO — Kart rojo guerrero (armadura, defensas, detalles agresivos)

## Importación en Godot

1. Copia la carpeta `models` dentro de la raíz de tu proyecto, por ejemplo `res://assets/vehicles/`.
2. Abre o refresca Godot para que importe los `.glb`.
3. Instancia el modelo del vehículo como subescena visual dentro de la escena de kart existente. **Mantén el vehículo físico actual** y oculta/elimina únicamente su representación visual antigua.
4. Los archivos miran al eje local **-Z** (frente del coche); **Y** es vertical. Las unidades son metros.
5. Centro de pivote del vehículo: **(0,0,0)** cerca del suelo, con un tamaño aprox. de 2.4 metros de ancho por 3.5 de largo. En Godot escala según tu física actual; no hagas física rígida a las mallas individuales.
6. Los pivotes por nombre `Wheel_FL`, `Wheel_FR`, `Wheel_RL`, `Wheel_RR` están localizados en el centro de las ruedas. Rota las ruedas alrededor de su eje local **X** para simular giro. Las delanteras tienen padres `Steer_FL` y `Steer_FR` para animar el giro del volante alrededor de **Y**.
7. El conductor debe colocarse aparte, sentado mirando hacia **-Z**. Ajusta su transform visualmente.
8. Si hay materiales translúcidos difíciles en Godot, cambia a StandardMaterial3D o ajusta roughness/metalic.

## Validación

Todos los `.glb` se volvieron a abrir con trimesh y se verificaron los cuatro pivotes de las ruedas, los límites 3D y la geometría. No se han probado dentro de tu proyecto Godot; Codex debe revisar colisiones, posición del conductor, escena y exportación en tu Windows.

Las imágenes PNG en `previews` son vistas generadas a partir de la geometría, y permiten identificar cada modelo. Consulta `manifest.json` para estadísticas y nombres exactos.
