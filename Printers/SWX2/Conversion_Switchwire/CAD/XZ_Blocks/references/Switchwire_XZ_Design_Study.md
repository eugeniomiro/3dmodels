# Switchwire XZ: estudio de adaptación para riel MGN12

**Estado:** exploración geométrica, sin pieza modificada definitiva.  
**Destino:** Lab / proyecto Switchwire.  
**Método:** aprendizaje colaborativo, hipótesis explícitas, cambios pequeños y verificables.

## Objetivo y restricciones

Adaptar los bloques XZ originales de Voron Switchwire a la conversión de una Artillery Sidewinder X2, con riel MGN12H de **400 mm** sobre un perfil 2020. El perfil X actual mide aproximadamente **440 mm** y se prevé cortarlo a **400 mm**. La cama es **310 × 310 mm**. No aumentar el ancho disponible de la impresora.

- Conservar las características funcionales de los bloques: apoyo en el perfil, recorrido de correas y agujeros necesarios.
- Usar las piezas originales específicas de izquierda y derecha; **no asumir que un `mirror()` reproduce las diferencias de geometría**.
- El riel atraviesa la región de la pieza A (roja). Una simple sustracción podría dividirla: se considera añadir un puente estructural sobre el riel.
- El agujero original de fijación del bloque es para **M5**; el riel usa **M3** y tuercas T M3. Se estudia un tornillo M3 más largo, posiblemente aprovechando el segundo agujero del riel, pero **no se ha elegido longitud ni validado resistencia**.
- El riel tiene agujeros separados **25 mm**; distancia medida desde el extremo al primero aproximadamente **12 mm** (nominal a verificar: 12,5 mm). Se desea dejar alrededor de **1 mm** de riel sobresaliendo de la pieza en el extremo correspondiente, sujeto a verificación geométrica.

## Fuentes de geometría

- STL originales: `xz_block_left_a.stl`, `xz_block_left_b.stl`, `xz_block_right_a.stl`, `xz_block_right_b.stl`.
- Repositorio Voron Switchwire, carpeta `CAD`: [CAD oficial](https://github.com/VoronDesign/Voron-Switchwire/tree/master/CAD), que incluye `Switchwire_Assembly_v1_STEP.zip` y `.f3d`.
- Proyecto FreeCAD local: `Switchwire_Study.FCStd` (guardado por Eugenio).
- Proyecto OpenSCAD local: `Switchwire_X.scad`.
- **Prioridad para verificar orientación y montaje original:** ensamblaje STEP de Voron. El STL importado y centrado en OpenSCAD puede perder la referencia del ensamblaje.

## Identificación en FreeCAD 26.3

| Componente | Pieza |
|---|---|
| `COMPOUND047` | Left A (roja) |
| `COMPOUND048` | Left B (azul) |
| `COMPOUND050` | Right A |
| `COMPOUND051` | Right B |

Los componentes aparecen en la jerarquía del ensamblaje `Gantry / X Axis Assembly / XZ Block - Left` (nombres internos y etiquetas pueden diferir).

### Dimensiones de bounding box (OrcaSlicer, mm)

| Pieza | X | Y | Z |
|---|---:|---:|---:|
| Left A | 26.6394 | 49.5808 | 15.0086 |
| Left B | 27.7796 | 49.58 | 15 |
| Right A | 26.6529 | 49.5804 | 15.0184 |
| Right B | 27.7796 | 49.58 | 15 |

Estas son **dimensiones exteriores**, no distancias entre superficies funcionales. Las diferencias entre A/B y entre izquierda/derecha deben preservarse.

## Medidas físicas con calibre (mm)

- Left A: desde cara exterior a las dos caras de apoyo contra perfil: **4.84 y 4.91**; escalón del canal en el agujero de fijación: **5.72**; espesor total impreso: **14.78**.
- Left B: cara exterior a apoyos: **4.80 y 4.82**.
- Perfil real, lado de contacto: **19.94** (nominal 20).
- Las dos mitades abrazan caras opuestas del perfil y tienen salientes que encajan en los canales.

## Reconstrucción experimental en OpenSCAD

- Se importaron STL con `center=true`.
- A roja se importó **sin rotación**; B azul se trasladó y rotó `rotate([180,0,0])`.
- Modelo simplificado de perfil: sección 2D `difference()` de cuadrado y cuatro canales rectangulares, generados con `for(angle=[0:90:270])`, extruida a lo largo de X con `rotate([0,-90,0]) linear_extrude(..., center=true)`.
- Modelo inicial de riel: prisma de **400 × 12 × 8 mm**, sobre la cara Z negativa del perfil, con `rail_z = profile_z - profile_side/2 - rail_height/2`.
- Valores experimentales: `block_spacing = 14.685`, `profile_z = 7.375`, `profile_side = 19.94`. **No son cotas definitivas**: se derivaron en parte de piezas impresas y un modelo simplificado.
- `intersection()` mostró grandes interferencias con perfil macizo; al modelar los canales desaparecieron las regiones principales correspondientes a los salientes. Quedaron intersecciones menores, sensibles a dimensión y posición del perfil.
- `intersection()` entre bloque A y riel identificó el volumen que habría que liberar; contiene una zona con agujero. Aún **no** se hizo ni validó la modificación estructural.

## Hallazgo crítico: orientación por verificar

Al comparar capturas del ensamblaje STEP en FreeCAD con el montaje reconstruido en OpenSCAD, **la pieza roja parece estar invertida en OpenSCAD** respecto de Voron. Las cámaras no son idénticas, así que no se debe aplicar una rotación a ciegas. Antes de diseñar el puente, verificar orientación con referencias comunes: dirección X del riel, cara de apoyo, eje del agujero M5 y detalles asimétricos. **Esta es la prioridad actual.**

## Exploración geométrica de `COMPOUND047` en FreeCAD

- Superficie cilíndrica del agujero M5: **diámetro 5.40 mm**, radio **2.70 mm**. Se corrigió una confusión inicial entre radio y diámetro.
- FreeCAD 26.3 avisa que `Part.Conic.Center` está deprecado y recomienda **`Curve.Location`**.
- Selección directa:
  ```python
  sel = Gui.Selection.getSelectionEx()[0]
  print(sel.SubObjects[0].Curve.Location)
  # Vector(-152.614453351198, -33.0000340448723, 154.400003520545)
  ```
- `sel.Object.Label` dio `COMPOUND047`; `sel.Object.Placement` fue identidad.
- Ruta jerárquica de la selección: `Gantry.X_Axis_Assembly.XZ_Block___Left.COMPOUND012.Part__Feature674.Edge185`.
- Consulta por ruta completa:
  ```python
  sel = Gui.Selection.getSelectionEx('', 0)[0]
  path = sel.SubElementNames[0]
  obj = sel.Object.getSubObject(path)
  print(obj.Curve.Location)
  # Vector(-160.00000000000603, -14.000034044873097, 161.90000352051158)
  ```
- **Ambas coordenadas difieren**: se sospechan transformaciones jerárquicas. La segunda es candidata a coordenada en el ensamblaje, pero falta verificación independiente; no tratarla como global confirmada.

## Hipótesis mecánica pendiente

Se propone un **puente sobre el riel** para conectar el material de A tras abrir el paso, y prolongar o rediseñar el agujero para M3. Considerar dos puntos de fijación separados 25 mm si conviene, pero validar interferencia con carro, recorrido útil, superficie de apoyo, espesor, material de impresión, dirección de carga y fuerza de apriete. La cama de 310 mm no demuestra por sí sola el recorrido libre del carro en un riel de 400 mm.

## Próximo experimento (uno por vez)

1. En FreeCAD, aislar `COMPOUND047` y la geometría de referencia del perfil/riel original; registrar una vista ortogonal común.
2. En OpenSCAD, colocar cámara comparable y determinar **qué transformación de A** reproduce la orientación STEP. No modificar el STL original.
3. Confirmar las coordenadas funcionales del agujero M5 y su distancia al extremo correspondiente del bloque.
4. Revalidar ensamblaje, intersecciones y posición de agujeros del riel **después** de corregir orientación.
5. Recién entonces esbozar y probar la geometría del puente; revisar resistencia y tornillería antes de imprimir una pieza funcional.

## Principio de trabajo

Distinguir siempre **observación**, **medición**, **hipótesis** y **decisión**. Usar FreeCAD para inspeccionar el STEP, OpenSCAD para experimentos paramétricos, OrcaSlicer para comprobaciones de impresión y el calibre para contrastar con hardware real. Aprender CAD y criterio de diseño, no solo comandos.
