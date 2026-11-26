# Procedencia de los vehículos integrados en 0.4.0

Los seis GLB se encontraban en el proyecto al comenzar esta actualización, aportados por el usuario. Se integraron los archivos de `assets/veiculos/models`, no los modelos de nombres distintos que aparecen en otra carpeta de Descargas.

| Piloto | Archivo original |
| --- | --- |
| KAI | `01_KAI_Aventurero_Naranja.glb` |
| LILA | `02_LILA_Nebulosa_Violeta.glb` |
| TUKO | `03_TUKO_Turquesa_Tropical.glb` |
| BUBI | `04_BUBI_Inventor_Amarillo.glb` |
| NEREA | `05_NEREA_Ola_Celeste.glb` |
| ROKO | `06_ROKO_Rojo_Guerrero.glb` |

Fuentes locales del paquete: `LEEME_IMPORTAR_GODOT.md` y `manifest.json`. El README declara que son recreaciones procedurales estilizadas originales construidas para el proyecto, sin descargar assets ajenos, y que no incluyen pilotos. La integración y redistribución del juego con estos archivos fueron solicitadas expresamente por el usuario. No se atribuye una licencia de terceros ni una autoría nueva a estos GLB.

Se preservaron los GLB originales, su escala de metros, su orientación -Z y sus materiales PBR. Los pilotos reutilizan los modelos y animaciones originales del juego; las ruedas se enlazan por dimensiones, posición y jerarquía inspeccionadas en Godot. La comprobación de integridad SHA256 se conserva en las herramientas de validación del proyecto.

Las imágenes de `previews/` pertenecen al paquete aportado y sirven únicamente de referencia. El juego utiliza las escenas 3D importadas, no esas imágenes; las capturas nuevas de entrega se generan desde el render real de Godot.
