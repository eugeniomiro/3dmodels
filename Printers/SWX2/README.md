# Artillery Sidewinder X2 (SWX2)

> **Estado actual:** impresora original retirada de servicio (*retired*). Conversión a una máquina inspirada en Voron Switchwire en desarrollo.
>
> Este documento conserva la historia de la SWX2 y distingue lo que se construyó, lo que se probó y lo que está planificado. No representa una configuración operativa de la futura Switchwire.

## Historia de la impresora

Compré la Sidewinder X2 el **23/05/2023**, después de haber desarmado y vuelto a armar con éxito mi Artillery Hornet.

### De la tarjeta USB a OctoPrint

Al principio exploré [OctoPrint](https://octoprint.org/) usando una laptop vieja. Eso cambió la interacción con la impresora: dejé de trasladar los archivos con un pendrive y pasé a controlarla por web.

Para instalarlo en la laptop utilicé [octoprint_deploy](https://github.com/paukstelis/octoprint_deploy.git), que me simplificó la instalación. En ese momento no tenía una Raspberry Pi adecuada para ejecutar OctoPi.

El **14/04/2024** compré una **Raspberry Pi B+** e intenté utilizarla con OctoPi, pero su capacidad resultó insuficiente: se producían pausas durante la impresión, así que volví a la laptop.

La laptop tampoco era una solución ideal. La utilizaba para otras tareas y, si la reiniciaba mientras imprimía, interrumpía la impresión. Aquellas pérdidas de tiempo, material y energía reforzaron la necesidad de un servidor dedicado.

### Raspberry Pi 4 y Klipper

El **16/07/2024** compré una **Raspberry Pi 4** e instalé inicialmente OctoPi. Después conocí **Klipper**, que separa el procesamiento de los comandos de impresión del control de bajo nivel de los microcontroladores, y empecé a utilizar **MainsailOS**.

Referencias que utilicé:

- [Video de Ethereal Project 3D sobre Klipper en Sidewinder X2](https://www.youtube.com/watch?v=7iQK6uSapJ0).
- [How to Install Klipper on Sidewinder X2: Config and Setup](https://3dprintbeginner.com/how-to-install-klipper-on-sidewinder-x2/).

Para conectarme por SSH utilicé el cliente incluido en Windows 11, en lugar de PuTTY.

**Situación actual de la Raspberry Pi 4:** sigue operativa, separada de la impresora y ubicada en el escritorio. Cambié la tarjeta SD y reinstalé MainsailOS. La recuperación o descarga de los repositorios y configuraciones de la impresora está pendiente porque la conversión todavía no está lista. Una eventual nueva instalación de MainsailOS se evaluará cuando corresponda.

## Enclosures: lo construido y lo imaginado

### Primeras exploraciones

El **14/08/2023** compré una plancha de acrílico transparente para explorar un enclosure que permitiera imprimir materiales como ABS. El directorio [`enclosure/`](enclosure/) contiene STL de un diseño inicial.

### Printed Enclosure Project: construido y retirado

Posteriormente construí una adaptación del [Printed Enclosure Project de shayan_akbari](https://www.printables.com/model/1052036-printed-enclosure-project-step-file) para la Sidewinder X2.

- **Resultado:** se construyó y funcionó razonablemente durante un tiempo.
- **Estado:** desmontado / *retired*.
- **Material recuperado:** algunas hojas de plexiglás disponibles para otros proyectos; buena parte de las piezas impresas pasó al material destinado a reciclaje.

Este es el enclosure que efectivamente se utilizó; no debe confundirse con la propuesta posterior basada en perfiles de aluminio.

### EnclosureX2_Switchwire: propuesta no construida

El directorio [`EnclosureX2_Switchwire/`](EnclosureX2_Switchwire/) documenta una exploración paramétrica de un enclosure modular con perfiles **2020**, paneles desmontables, ventilación y Nevermore V6. **Fue una intención de diseño, no el enclosure que se terminó construyendo.**

Su README y el checklist asociado se conservan como referencias históricas y de aprendizaje. Las menciones a porcentajes de avance o mejoras futuras corresponden al momento en que fueron escritas, y no deben interpretarse automáticamente como estado actual.

## Conversión a Switchwire: proyecto activo

La Sidewinder X2 original está retirada de servicio, pero sus componentes y el proyecto evolucionan hacia una conversión tipo **Voron Switchwire**.

El trabajo actual se centra en el estudio y adaptación mecánica, especialmente los bloques **XZ** y su compatibilidad con un riel **MGN12H de 400 mm** y perfil **2020**.

- Diseño paramétrico y ensamblajes en **OpenSCAD**.
- Inspección y medición de geometría original **STEP** en **FreeCAD**.
- Refactors incrementales, pruebas geométricas y decisiones documentadas en Git.
- Estudio técnico: [`Conversion_Switchwire/CAD/XZ_Blocks/Switchwire_XZ_Design_Study.md`](Conversion_Switchwire/CAD/XZ_Blocks/Switchwire_XZ_Design_Study.md).

**Importante:** el diseño mecánico aún está en estudio. No se debe asumir que las piezas actuales están listas para fabricación o montaje definitivo. La electrónica, cableado y cerramiento de la nueva máquina quedan por definir.

A diferencia del enclosure agregado a la SWX2 original, en la futura Switchwire el cerramiento se considerará dentro del diseño general de la máquina. Su implementación concreta sigue abierta.

## Estado resumido

| Elemento | Estado | Observaciones |
|---|---|---|
| Sidewinder X2 original | Retirada de servicio | Base del proyecto de conversión |
| Raspberry Pi 4 | Operativa, separada de la impresora | MainsailOS reinstalado; repositorios/configuración pendientes |
| Primer enclosure | Histórico | STL en `enclosure/` |
| Printed Enclosure Project adaptado | Construido y retirado | Plexiglás parcialmente recuperado |
| Enclosure modular con perfiles 2020 | Concepto no construido | Documentado en `EnclosureX2_Switchwire/` |
| Conversión Switchwire | En desarrollo | Diseño mecánico XZ en estudio |
| Electrónica y cerramiento futuros | Pendientes | Sin configuración definitiva documentada |

## Pendientes de documentación

- [ ] Inventariar qué componentes originales de la SWX2 se conservarán en la conversión.
- [ ] Registrar la configuración electrónica definitiva cuando se defina.
- [ ] Recuperar y revisar configuraciones/repositorios de Klipper cuando corresponda.
- [ ] Documentar el cerramiento integrado una vez que exista un diseño concreto.
- [ ] Revisar los enlaces internos si cambia la organización del repositorio.

## Criterio de documentación

Este README es la puerta de entrada a la historia y al estado actual del proyecto. Los directorios históricos se conservan por su valor como registro de decisiones, pruebas y aprendizajes. **Git mantiene las versiones; la documentación explica el contexto y los motivos.**
