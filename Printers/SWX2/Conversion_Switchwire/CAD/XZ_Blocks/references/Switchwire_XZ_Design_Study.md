# Switchwire XZ Blocks — Design Study

> **Estado:** estudio CAD en desarrollo. Las piezas modificadas y la fijación M3 todavía no están validadas físicamente.  
> **Repositorio:** `eugeniomiro/3dmodels/Printers/SWX2/Conversion_Switchwire/CAD/XZ_Blocks/`  
> **Actualización:** 19 de diciembre de 2026.  
> **Propósito:** registrar hechos, decisiones, experimentos y preguntas abiertas para retomar el trabajo sin reconstruir la conversación.

## 1. Objetivo

Adaptar los bloques XZ originales de Voron Switchwire para la conversión de una Artillery Sidewinder X2, con riel MGN12H de **400 mm** sobre perfil 2020, sin aumentar el ancho del conjunto. Preservar la función de las poleas, las correas y los apoyos mecánicos. El perfil físico fue comprado por separado y no necesariamente reproduce la sección del perfil original de Voron.

Se utilizaron los STEP originales como referencia de orientación y geometría, y los STL originales de A/B izquierdo/derecho como punto de partida para OpenSCAD. El STEP es la referencia del **montaje original**, no una especificación obligatoria para la modificación.

## 2. Referencias y mediciones

| Elemento | Dato | Estado |
|---|---|---|
| Riel MGN12H | 400 mm; representación simplificada de 12 × 8 mm de sección | Longitud objetivo; sección del modelo de prueba |
| Perfil 2020 | lado físico medido: 19,94 mm | Medición del perfil disponible |
| Agujero M5 original | Ø5,40 mm | Medido sobre STEP en FreeCAD |
| Agujero de paso M3 propuesto | Ø3,4 mm aprox. | Diseño pendiente |
| Saliente longitudinal Left A frente al extremo del perfil STEP | 6,078508 mm aprox. | Medición CAD |
| Separación de piezas | `block_spacing = 14.685` mm | Ajuste experimental |
| Desplazamiento de B | `block_b_z_offset = -0.1` mm | Ajuste experimental, no validado físicamente |
| Chaflán de la sección simplificada | `chamfer = 0.9` | Parámetro de corte, **no radio medido** |

En FreeCAD 26.3, los componentes se identificaron como `COMPOUND047` (Left A), `COMPOUND048` (Left B), `COMPOUND050` (Right A), `COMPOUND051` (Right B). A es la mitad lisa; B contiene los escalones/cavidades. Convención de color: A roja, B azul.

El saliente longitudinal se obtuvo comparando `XMin` de la superficie curva exterior de A (`-176.0784961334474`) y de la cara extrema del perfil (`-169.9999885559147`) en el STEP. La fórmula actual de `profile_x` todavía mezcla esta distancia con `block_length_a` procedente del bounding box; conviene validarla contra una referencia local funcional.

### Coordenadas

- **FreeCAD STEP:** +X a la derecha a lo largo del riel; +Z arriba; +Y hacia atrás.
- **OpenSCAD:** +X a la izquierda a lo largo del riel; +Y arriba; +Z hacia atrás.
- Transformación de **direcciones**: `(x,y,z)_SCAD = (-x,z,y)_FreeCAD`. Para posiciones absolutas falta la traslación de orígenes.
- FreeCAD 26.3: para curvas circulares se usó `Curve.Location` en lugar de la propiedad deprecada `Curve.Center`.

## 3. Avances geométricos anteriores

1. Se corrigió la orientación de A/B contrastando con el STEP: rotación de 180° del conjunto alrededor de Z y disposición de las mitades según su cara funcional.
2. Se construyó una sección 2020 simplificada mediante `square()`, `difference()`, canales repetidos a 90° y chaflanes con cuadrados rotados a 45°.
3. Se estudiaron por separado `rail ∩ profile`, `B ∩ rail` y `profile ∩ (B - rail)`. **No confundir estas operaciones**: la última mostró restos de interferencia entre B y el perfil simplificado.
4. Con chaflán y pequeño desplazamiento de B disminuyeron las interferencias. No se ha demostrado que el encastre físico sea perfecto ni que las esquinas reales tengan ese chaflán.
5. Al sustraer el prisma del riel a B quedan dos escalones alrededor de la zona del agujero M5 que parecen perder su función. Se propuso ampliar el prisma de corte aproximadamente **1 mm hacia +Z** para retirarlos limpiamente, pendiente de implementación y comprobación.
6. Se considera construir un puente/refuerzo impreso con fijación M3 al riel. **Aún falta demostrar** la coincidencia entre el eje del antiguo M5 y uno de los agujeros M3 reales del riel, así como la resistencia de la pieza y el recorrido libre del patín.

## 4. Avances de esta sesión: arquitectura y código

El trabajo se trasladó al repositorio existente `eugeniomiro/3dmodels`, bajo `Printers/SWX2/Conversion_Switchwire/CAD/XZ_Blocks/`. Los STL están en `models/`, y el archivo principal usa rutas relativas a esa carpeta. Se hicieron commits pequeños durante los refactors, incluidos dos para completar el ajuste de colores.

### Estructura actual confirmada en el ZIP `Switchwire_X.zip 5.txt`

```text
XZ_Blocks/
├── Switchwire_X.scad
├── models/
│   ├── xz_block_left_a.stl
│   ├── xz_block_left_b.stl
│   └── ... (archivos del lado derecho)
└── src/
    ├── dimensions.scad
    ├── positions.scad
    ├── parameters.scad
    ├── profile.scad
    └── rail.scad
```

**Configuración**:

- `src/parameters.scad` incluye `positions.scad`.
- `src/positions.scad` incluye `dimensions.scad` y define relaciones de posición (`profile_x/y/z`, `rail_z`, `block_spacing`, `block_b_z_offset`, etc.).
- `src/dimensions.scad` contiene las dimensiones compartidas de bloques, perfil y riel.

**Convención de módulos reutilizables**:

- Construir la **geometría en coordenadas locales**, preferentemente centrada en el origen.
- Recibir **dimensiones como argumentos** en vez de depender de las variables globales del ensamblaje.
- El **ensamblaje aplica las transformaciones de posición**; el módulo no decide dónde vive el componente en la máquina.
- `include` para configuración compartida; `use` para importar módulos sin ejecutar geometría de nivel superior.
- Un módulo autocontenido debe conocer su geometría y parámetros, pero no la implementación de los demás componentes.

### `profile()`

Se renombró `profile2020()` como `profile(profile_size, length)` y se extrajo a `src/profile.scad`. Ya no contiene `translate([profile_x,profile_y,profile_z])` ni `include <parameters.scad>`. El ensamblaje realiza esa traslación.

`profile_section(profile_size)` conserva `slot_width=4`, `slot_depth=6` y `chamfer=0.9` como detalles internos. El perfil aún es una **aproximación geométrica**, no un modelo exacto del aluminio disponible.

### `rail()`

Se extrajo a `src/rail.scad`. Interfaz actual:

```openscad
module rail(length, width, height, part_color="grey") {
    color(part_color)
        cube([length, width, height], center=true);
}
```

El ensamblaje lo posiciona con `translate([profile_x, profile_y, rail_z])`. Por ahora representa un **prisma de referencia**, no el MGN12 con agujeros y patín.

### `xz_block_a()`, `xz_block_b()` y `xz_block()`

Ya se separaron las definiciones de las mitades y la composición, pero **todavía están en `Switchwire_X.scad`**. Se decidió mantener un parámetro `side` para futura selección de STL y transformaciones específicas:

```openscad
LEFT = -1;
RIGHT = 1;
```

Estos valores son una **convención acordada**, aún no aplicada en los módulos del ZIP. No presuponer que las piezas derecha e izquierda son reflejos perfectos.

Convención de color implementada:

```openscad
module xz_block_a(side, part_color="red") { /* ... */ }
module xz_block_b(side, part_color="blue") { /* ... */ }
module xz_block(side, colors=["red", "blue"]) {
    A = 0;
    B = 1;
    rotate([0, 0, 180]) {
        xz_block_a(side, colors[A]);
        xz_block_b(side, colors[B]);
    }
}
```

El color es **apariencia**, no dato mecánico; puede sobrescribirse desde el llamador. El módulo compuesto distribuye colores a sus componentes mediante un arreglo. No se creó un archivo `colors.scad` por ahora.

### Estado de render y límites de la prueba

Las capturas muestran el conjunto con los colores esperados y la consola de OpenSCAD indica `NoError`. Esto verifica que el modelo se procesa, **no** demuestra identidad geométrica exacta entre commits ni resistencia mecánica. El archivo principal todavía contiene una operación experimental `difference() { xz_block(); translate(...) rail(...); }`.

## 5. Decisiones pendientes sobre la pieza B

- **Responsabilidad:** `xz_block_b(side)` debe generar la pieza **modificada final**, exportable por separado; no delegar su modificación al archivo principal.
- **Desacoplamiento:** B no debe depender de `rail()`; necesita dimensiones y posición local del **volumen libre** que debe respetar.
- **Transformaciones:** expresar el corte en el sistema local de B o transformar explícitamente la referencia del ensamblaje. No mezclar coordenadas locales y globales.
- **Corte:** sustraer el paso del riel y ampliar la herramienta hacia +Z para retirar los dos escalones remanentes, comprobando que no se eliminan apoyos útiles.
- **Refuerzo:** agregar material continuo hasta una superficie de apoyo apropiada sobre el riel, con paso M3, sin invadir el patín. Todavía no existe diseño validado.

## 6. Próximos pasos recomendados

1. Extraer `xz_block_a(side)` y `xz_block_b(side)` a archivos propios, **sin cambiar el render**. Mantener `xz_block(side)` como ensamblador.
2. Crear un archivo de prueba/render de B aislada, separado de `Switchwire_X.scad`, para dejar de comentar y descomentar operaciones experimentales.
3. Definir una herramienta de corte parametrizada por `size` y `position` **en coordenadas locales de B**, sin invocar `rail()`.
4. Mover la sustracción definitiva dentro de B; comprobar el sólido y los apoyos remanentes.
5. Verificar con FreeCAD y/o el riel físico la alineación del M3; recién después diseñar el puente de material y el agujero de paso.
6. Repetir para el lado derecho usando sus STL específicos y validar la orientación.
7. Probar prototipos impresos en la Trident con el montaje físico existente antes de cualquier ensayo de movimiento de la SW2.

## 7. Método de trabajo

Seguimos con *pair programming* y experimentos pequeños: **una hipótesis, un cambio, una comprobación, un commit**. El repositorio `3dmodels` también contiene configuraciones de impresoras como submódulos, una posible base futura para trazabilidad y automatización; **no es una tarea implementada**. Documentar por qué se tomó cada decisión, no solamente qué comando se ejecutó.

**Recordatorio:** las decisiones de arquitectura son más maduras que el diseño mecánico de B. No confundir un render exitoso con una pieza lista para imprimir y montar.

## 2026-12-20 - Modificación para injectar una geometría en XZ Block B

1. Decisión arquitectónica

    Los módulos reciben geometría de modificación mediante children().

* xz_block_b() realiza la sustracción.
* xz_block() transmite el volumen.
* El llamador define su geometría y posición.
* Ninguno de los dos módulos necesita conocer el riel.

2. Convención de coordenadas

    El llamador debe entregar el volumen de corte expresado en las coordenadas locales adecuadas.
    
    La compensación de la rotación de 180° queda fuera de B.

3. Experimentos validados

* Esfera: confirmó que solamente B recibe la modificación.
* Riel como volumen de corte: confirmó que podemos utilizar una geometría real.
* Recuperación de la orientación original de las piezas.
* Commit 652a544: experimento con esfera.
* Commit ccd2733: utilización del riel como volumen de corte.

4. Resultado de la intersección

    Tu última captura es especialmente interesante.
    
    Al comentar A y utilizar intersection(), aislaste una pequeña región de material.
    
    Eso confirma que el volumen de corte intersecta B, pero todavía no demuestra que la modificación sea mecánicamente adecuada.

5. Preguntas abiertas

* ¿Cuánto material debe retirarse realmente?
* ¿Qué holgura necesita el alojamiento?
* ¿Se conserva suficiente material alrededor de los agujeros?
* ¿Cómo adaptaremos el mismo mecanismo al bloque derecho?