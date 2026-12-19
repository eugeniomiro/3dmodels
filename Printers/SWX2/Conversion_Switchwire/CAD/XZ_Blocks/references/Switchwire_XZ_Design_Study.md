# Switchwire XZ: estudio de adaptación para riel MGN12

> **Estado:** estudio y prototipo CAD en desarrollo. No existe todavía una pieza reforzada ni una fijación validada para impresión y uso mecánico.  
> **Proyecto:** `3dmodels/Printers/SWX2/Conversion_Switchwire/CAD/XZ_Blocks/` (estructura propuesta; ajustar a la ruta efectiva del commit).  
> **Método:** mayéutica CAD, experimentos controlados y registro de mediciones, hipótesis y decisiones.

## 1. Objetivo y restricciones

Adaptar los bloques XZ de Voron Switchwire a la conversión de una Artillery Sidewinder X2, aprovechando un riel **MGN12H de 400 mm** sobre un perfil **2020**. El perfil actual mide aproximadamente **440 mm** y se prevé cortarlo a **400 mm**; la cama es **310 × 310 mm**. Se busca **no aumentar el ancho del conjunto**.

- Conservar las funciones mecánicas de los bloques: recorrido de correas, alojamiento de poleas, superficies de apoyo útiles y fijaciones.
- Usar los STL específicos de izquierda/derecha y A/B; **no presuponer que un `mirror()` conserva todos los detalles**.
- Permitir que el riel atraviese la zona del bloque correspondiente, retirar restos de escalones que pierdan función y agregar un **puente estructural** para la pieza impresa.
- Replantear la fijación original **M5** para aprovechar un tornillo **M3** y una tuerca T M3 del riel. La longitud del tornillo, la alineación de ejes y la resistencia **siguen pendientes**.

## 2. Archivos y fuentes de referencia

- Voron Switchwire: [ensamblaje CAD original](https://github.com/VoronDesign/Voron-Switchwire/tree/master/CAD), incluidos `Switchwire_Assembly_v1_STEP.zip` y `.f3d`.
- STL de referencia: `xz_block_left_a.stl`, `xz_block_left_b.stl`, `xz_block_right_a.stl`, `xz_block_right_b.stl`.
- FreeCAD 26.3: `Switchwire_Study.FCStd` (STEP importado y guardado localmente).
- OpenSCAD Nightly: estudio paramétrico `Switchwire_X.scad`.
- Nota inicial: `Switchwire_XZ_Design_Study.md`, guardada previamente en el Lab. Este documento integra el progreso posterior.

**Criterio de autoridad:** el STEP original sirve para verificar la **geometría y orientación originales**; el perfil físico comprado para la conversión es la referencia para el **encastre real**. Nuestro modelo modificado no tiene por qué reproducir la longitud o posición longitudinal del riel del STEP.

## 3. Identificación de piezas

| FreeCAD | Componente | Convención visual |
|---|---|---|
| `COMPOUND047` | Left A | Rojo |
| `COMPOUND048` | Left B | Azul |
| `COMPOUND050` | Right A | Rojo |
| `COMPOUND051` | Right B | Azul |

A es la mitad **lisa**; B contiene **cavidades/escalones** distintos. Los colores indican la identidad de la pieza, **no** el lado del perfil en que se encuentra.

### Bounding boxes de STL según OrcaSlicer (mm)

| Pieza | X | Y | Z |
|---|---:|---:|---:|
| Left A | 26.6394 | 49.5808 | 15.0086 |
| Left B | 27.7796 | 49.58 | 15 |
| Right A | 26.6529 | 49.5804 | 15.0184 |
| Right B | 27.7796 | 49.58 | 15 |

Los bounding boxes no sustituyen referencias funcionales: el saliente redondeado del alojamiento de polea altera el extremo exterior y, por lo tanto, la ubicación derivada de `block_length_a`.

## 4. Mediciones físicas

| Elemento | Medición |
|---|---|
| Left A: cara exterior a apoyos del perfil | 4.84 y 4.91 mm |
| Left A: cara exterior a escalón del canal | 5.72 mm |
| Left A: espesor total impreso | 14.78 mm |
| Left B: cara exterior a apoyos | 4.80 y 4.82 mm |
| Perfil físico 2020, lado medido | 19.94 mm |
| Riel: distancia entre agujeros | 25 mm |
| Riel: extremo a primer agujero | ~12 mm medidos; nominal ~12.5 mm, por verificar |

El perfil para la conversión fue comprado por separado (Mercado Libre), **no es necesariamente idéntico** al perfil de Voron. Tiene esquinas redondeadas. Los perfiles de la Trident también tienen cierto radio de esquina. No se midió aún el radio real.

## 5. Sistemas de coordenadas

Orientaciones **confirmadas por observación del usuario**:

| Dirección física | FreeCAD STEP | OpenSCAD |
|---|---|---|
| Longitudinal, hacia la derecha | +X | -X |
| Vertical, hacia arriba | +Z | +Y |
| Hacia atrás | +Y | +Z |

Para **vectores de dirección/desplazamiento**, la correspondencia acordada es:

```text
(x, y, z)_OpenSCAD = (-x, z, y)_FreeCAD
```

Para **posiciones absolutas** falta además una traslación entre orígenes. No comparar coordenadas absolutas de ambos programas sin aplicar la transformación completa.

### Consulta del agujero original en FreeCAD

- Agujero para M5 de `COMPOUND047`: **Ø5.40 mm** (radio 2.70 mm).
- FreeCAD 26.3 depreca `Curve.Center`; usar `Curve.Location`.

```python
sel = Gui.Selection.getSelectionEx()[0]
print(sel.SubObjects[0].Curve.Location)
# (-152.614453351198, -33.0000340448723, 154.400003520545)
```

Consulta mediante ruta jerárquica:

```python
sel = Gui.Selection.getSelectionEx('', 0)[0]
path = sel.SubElementNames[0]
edge = sel.Object.getSubObject(path)
print(edge.Curve.Location)
# (-160.00000000000603, -14.000034044873097, 161.90000352051158)
```

Ruta observada: `Gantry.X_Axis_Assembly.XZ_Block___Left.COMPOUND012.Part__Feature674.Edge185`. El `Placement` de `COMPOUND047` aparecía como identidad, pero los dos accesos dan coordenadas distintas. **No está completamente validado qué marco de referencia utiliza cada consulta.**

## 6. Segunda sesión: corrección del ensamblaje y referencias funcionales

### 6.1 Orientación A/B corregida

La comparación con el STEP reveló que el montaje inicial de OpenSCAD estaba orientado incorrectamente. Se rotó el conjunto 180° alrededor de Z y se **reordenaron A y B** para que A (lisa) quedara en el lado correspondiente según el STEP. Se restauró la convención **A roja / B azul**. La disposición fue revisada visualmente; aún conviene validar el montaje final con medidas funcionales.

### 6.2 Saliente longitudinal medido en FreeCAD

Se seleccionaron la **superficie curva exterior de Left A** y la **cara extrema izquierda del perfil**, y se consultaron sus bounding boxes **en el mismo marco del STEP**:

```python
sel = Gui.Selection.getSelectionEx('', 0)[0]
face = sel.Object.getSubObject(sel.SubElementNames[0])
print(face.BoundBox.XMin, face.BoundBox.XMax)
```

- Curva exterior de A: `XMin = -176.0784961334474`, `XMax = -171.35812194053304` mm.
- Cara izquierda del perfil: `XMin = -169.9999885559147`, `XMax = -169.9999885559143` mm.

Distancia entre plano extremo del perfil y plano tangente al extremo curvo de A:

```text
(-169.9999885559147) - (-176.0784961334474)
= 6.0785075775327 mm
```

**Resultado:** A sobresale aproximadamente **6.0785 mm** respecto del extremo del perfil **original**. Es una medida funcional, no una dimensión del bounding box de A. Se usó provisionalmente en OpenSCAD una expresión del tipo:

```openscad
profile_x = (block_length_a - profile_length) / 2 - 6.078508;
```

**Advertencia:** la fórmula aún mezcla la referencia medida con `block_length_a` derivado del bounding box; falta comprobar que reproduce exactamente el desplazamiento deseado en el sistema OpenSCAD.

### 6.3 Intersección con el riel y fijación

- El riel se representó inicialmente mediante un prisma de **400 × 12 × 8 mm**, colocado sobre una cara del perfil.
- Se verificó visualmente, en vista superior, que el eje del agujero original es paralelo a **Z de OpenSCAD**.
- El agujero M5 queda en la región atravesada por el riel; al sustraer el volumen del riel, buena parte del agujero y de los escalones originales de B pierde su función.
- Se propone crear un agujero de paso **M3 de aproximadamente Ø3.4 mm**, manteniendo el eje funcional **si coincide con un agujero del riel**. **No se ha demostrado todavía esa coincidencia longitudinal X**.
- Se considera un refuerzo/puente sobre el riel, eventualmente hasta un segundo punto de fijación separado 25 mm. No se ha calculado la resistencia ni definido longitud de tornillo (se mencionaron M3×16 o M3×20 solo como candidatos).

### 6.4 Pruebas booleanas: distinguir las operaciones

```openscad
intersection() { rail(); profile2020(); } // Riel ∩ perfil
intersection() { xz_block_b(LEFT); rail(); } // B ∩ riel, antes de cortar
intersection() {
    profile2020();
    difference() { xz_block_b(LEFT); rail(); }
} // Perfil ∩ (B - riel)
```

La tercera operación **no** mide `riel ∩ perfil`; mostró restos de material de B que aún invadían el perfil simplificado. Se realizó `difference()` entre B y el volumen del riel y se inspeccionó B aislada desde varias vistas. Quedaron dos salientes/escalones, uno a cada lado del antiguo agujero M5, aparentemente sin apoyo útil en la configuración nueva. **Su eliminación definitiva está pendiente.**

### 6.5 Perfil 2020: canales, chaflanes y tolerancias

- Se modeló una sección 2D con `difference()` y cuatro canales rectangulares repetidos mediante rotaciones de 90°, luego `linear_extrude()` longitudinal.
- La sección **es simplificada**: no reproduce los canales T ni los radios reales del perfil.
- Se probó un chaflán en las cuatro esquinas exteriores, sustrayendo cuadrados rotados 45° en un `for`. El parámetro `chamfer`/`chanfer` tuvo una confusión de escritura; mantener **un único identificador consistente**.
- Con `chamfer = 0.9` y `block_b_z_offset = 0`, quedaba una intersección visible; con `block_b_z_offset = -0.1` disminuyó hasta casi desaparecer.
- **Interpretación provisional:** la forma de las esquinas y pequeñas diferencias de posición explican parte de la interferencia. **No está demostrado** que 0.9 sea el chaflán real ni que -0.1 mm sea la posición mecánica correcta. El valor 0.9 corresponde al lado del cuadrado de corte, no directamente a un radio de esquina.
- No conviene seguir ajustando hasta lograr una intersección vacía si eso elimina apoyo útil entre B y el perfil.

## 7. Arquitectura CAD acordada

Separar la geometría original, las modificaciones de cada pieza y el ensamblaje:

```openscad
LEFT  = -1;
RIGHT =  1;

module xz_block_a(side) {
    // Seleccionar el STL A correspondiente.
    // Transformaciones y modificaciones propias de A.
}

module xz_block_b(side) {
    // Seleccionar el STL B correspondiente.
    // Restar espacio para el riel y escalones obsoletos.
    // Agregar refuerzo y fijación cuando se validen.
}

module xz_block(side) {
    xz_block_a(side);
    xz_block_b(side);
}
```

`side` puede determinar el signo de desplazamientos simétricos y seleccionar lógica condicional, pero **no implica reflejar automáticamente geometrías asimétricas**. A y B deben poder exportarse **por separado**. Mantener `rail()` como geometría física independiente y crear un volumen de corte (`rail_clearance()`) distinto, que puede sobresalir aproximadamente **1 mm hacia Z positivo** para retirar escalones; **esa operación aún no está integrada/validada**. Prestar atención al orden de transformaciones y al sistema local/global de cada módulo.

## 8. Control de versiones y documentación

Se decidió integrar el trabajo en el repositorio existente **`eugeniomiro/3dmodels`**, dentro del proyecto `Printers/SWX2/Conversion_Switchwire`, en lugar de crear un repositorio independiente. El README cuenta la motivación, reconoce el origen Voron y enlaza esta nota de estudio. **Eugenio confirmó que ya hizo el primer commit.**

Mantener atribución, enlace y condiciones de licencia correspondientes a los modelos derivados de Voron. No duplicar el repositorio entero si solo se necesitan las piezas de referencia.

## 9. Estado comprobado, hipótesis y pendientes

### Comprobado/observado

- Identidad de las cuatro piezas en FreeCAD; diferencia funcional entre A y B.
- Orientación original comparada con STEP y reconstrucción corregida visualmente.
- Medición del saliente de A de **6.0785 mm** respecto del extremo del perfil del STEP.
- Diámetro **Ø5.40 mm** del agujero original; eje paralelo a Z en el montaje OpenSCAD.
- La sustracción del riel modifica sustancialmente B y deja restos de escalones.
- El modelo del perfil con canales y chaflanes reduce interferencias frente al prisma macizo.
- Primer commit realizado.

### Pendiente de demostrar

- Alineación exacta en X e Y entre el agujero original y un agujero M3 del riel real.
- Posición final de A/B respecto del perfil físico, sin interferencia **ni pérdida de apoyo**.
- Geometría real del canal y radio/chaflán de esquinas del perfil comprado.
- Diseño y espesor del puente, continuidad estructural, tolerancias, trayectoria del carro y resistencia de la pieza impresa.
- Tipo y longitud final del tornillo M3, alojamiento de cabeza, tuerca T y apriete.
- Equivalencia del conjunto izquierdo y derecho después de aplicar modificaciones.

## 10. Próximos pasos, en orden

1. **Refactor sin cambio geométrico:** extraer `xz_block_a(side)` y `xz_block_b(side)`; mantener el mismo ensamblaje visible. Commit independiente.
2. **Corte reproducible en B:** mover `difference()` al módulo de B; crear `rail_clearance()` con dirección de sobrecorte explícita. Verificar exportación individual y continuidad del sólido.
3. **Retirar escalones obsoletos:** probar el sobrecorte hacia Z positivo, observar B aislada y comprobar que no se eliminan apoyos útiles. Commit independiente.
4. **Referencias de fijación:** medir eje y posición longitudinal del agujero M3 real del riel y contrastar con el eje original de B; evitar mover el riel fuera de los 400 mm disponibles.
5. **Puente estructural:** diseñar primero volumen de refuerzo, después agujero M3; verificar superficie de apoyo, recorrido del patín y estrategia de impresión.
6. **Repetir en lado derecho:** usar sus STL específicos y validar transformaciones, sin suponer simetría exacta.
7. **Prototipo físico:** revisar ajuste con perfil y riel reales, fijación, resistencia y recorrido antes de utilizar la pieza en servicio.

## Principio de trabajo

Distinguir **medición**, **observación**, **hipótesis**, **decisión** y **validación física**. FreeCAD para inspeccionar el STEP, OpenSCAD para construir y experimentar paramétricamente, OrcaSlicer para preparar y verificar impresión, calibre para comprobar el hardware. La meta es aprender a diseñar, no solo a manejar comandos.
