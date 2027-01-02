# Perfiles de JOSM de AC3

**Página con descargas y comandos para cada sistema:** https://ac3colombia.github.io/josm-perfiles/

Perfiles listos de [JOSM](https://josm.openstreetmap.de/) para las tareas de mapeo de AC3 (capítulo de OpenStreetMap en Colombia). Cada perfil abre JOSM con sus propias preferencias, plugins, estilos y reglas del validador, sin tocar tu JOSM de siempre.

| Perfil | Para qué | Trae |
|---|---|---|
| `indoor` | Mapeo de interiores (por ejemplo los edificios de la UNAL para el SotM 2027) | Estilo de interiores por piso (activo), reglas de interiores y ruteo indoor, PicLayer (planos), utilsplugin2, urbaneye3d (ver los edificios en 3D), buildings_tools (dibujar edificios), indoorhelper (panel «Indoor Mapping Helper», oculto: se abre en Ventanas; sus plantillas dibujan muros como área, y Simple Indoor Tagging prefiere el muro como línea por su eje, así que en AC3 se usan muros como línea salvo muros irregulares), opendata (abrir CSV, shapefile, etc.), capas de AC3 y 9 filtros listos |
| `aceras` | Mapatones de aceras/andenes, bordillos y cruces | Estilo de bordillos por tipo, reglas de aceras, bordillos y cruces, utilsplugin2, continuosDownload (descarga continua al recorrer la zona, tecla `Z`), capas de AC3 y 7 filtros listos |
| `rios` | Mapeo de ríos y quebradas | Estilo de ríos por tipo (río, quebrada, canal, zanja; intermitentes punteados; alcantarillas), reglas de ríos (cauce cerrado, área con waterway, intermittent, nombre «Quebrada» como river y «Río» como stream, abreviados, mayúsculas, alcantarillas, source), FastDraw (dibujo a mano alzada), continuosDownload (descarga automática de datos al moverse, tecla `Z`), utilsplugin2, en el menú Imágenes las capas del IGAC (Ríos y quebradas, Drenaje sencillo 2016 y 2022, Drenaje doble 2022) y el filtro `waterway=*` |
| `desastres` | Respuesta a desastres: validar edificios dañados o destruidos | Estilo de validación de daños (hoy, el del terremoto del Palmar), utilsplugin2, buildings_tools, capas de AC3 y 4 filtros listos |
| `notas` | Resolver notas de OSM | notesolver (cerrar notas al subir), continuosDownload (tecla `Z`), FastDraw, damn, utilsplugin2, reverter, todo, Mapillary, panoramax (fotos de calle), imagery_offset_db; el estilo normal de JOSM y las reglas internas y de Colombia. El panel de notas ya viene en JOSM (**Ventanas > Notas**) y en Imágenes están las capas «AC3 · Open OSM Notes layer» y «AC3 · Closed OSM Notes layer» |
| `evacuacion` | Rutas de evacuación en interiores (relaciones `route=evacuation`) sobre un edificio que ya está mapeado por dentro | Estilo de evacuación (activo): el plano en gris y sin nombres, y resaltadas las vías de las rutas (verde con flechas en el sentido del rol), las salidas (emergencia en verde, principal en azul), escaleras, ascensores («no usar»), puntos de encuentro, tableros de evacuación («usted está aquí») y extintores, alarmas y DEA como íconos pequeños; el estilo indoor queda apagado. Reglas de rutas de evacuación (y las de indoor, apagadas). Los plugins de `indoor` más reltoolbox (panel Relation Toolbox); paneles Relaciones, Relation Toolbox y Filtros abiertos; 8 filtros (uno por piso y dos de limpieza) |

**Todos los perfiles traen además:**
- Modo experto activado, los IDs de los objetos visibles y la subida en un solo envío (`singlerequest`).
- El estilo normal de JOSM activo, junto con el de AC3 (el de AC3 va encima; `notas` no trae estilo ni reglas propias).
- Las reglas internas del validador de JOSM, las **reglas de Colombia** ([OSM-Colombia/ColombianJosmValidator](https://github.com/OSM-Colombia/ColombianJosmValidator)) y las de AC3 del perfil.
- Las capas de JOSM de siempre y las de AC3 ([ac3colombia/capas-josm](https://github.com/ac3colombia/capas-josm)) en el menú Imágenes.
- Los **preajustes de AC3** (menú Preajustes > AC3) y un botón con el logo de AC3 al final de la barra de herramientas (ver «Preajustes de AC3»).

## Cómo se usa

1. JOSM necesita Java 17 o más nuevo. Si no lo tienes (o es más viejo), el script te pregunta si baja un **Java 21 portátil** (Temurin, de [Adoptium](https://adoptium.net)) a `~/.josm-perfiles/java` (en Windows, `%USERPROFILE%\.josm-perfiles\java`): revisa su suma de verificación (sha256), no necesita sudo ni instala nada, y las veces siguientes lo usa sin preguntar. Si dices que no, te muestra cómo instalarlo (`sudo apt install openjdk-21-jre`, `sudo dnf install java-21-openjdk`, `brew install --cask temurin@21`, `winget install EclipseAdoptium.Temurin.21.JRE`). Para usar un java concreto: `AC3_JAVA=/ruta/a/bin/java`. No hace falta el `josm.jnlp` ni bajar JOSM a mano: si no hay `josm-tested.jar` en tu carpeta personal (o en la ruta de la variable `JOSM_JAR`), el script lo baja de josm.openstreetmap.de, y si esa página falla, de la copia en [Releases](https://github.com/ac3colombia/josm-perfiles/releases) de este repositorio. El script también pone las opciones de Java que JOSM necesita (van antes de `-jar`).
2. Baja solo el script (no hace falta el repositorio entero; estilos, reglas y capas se leen de GitHub):
   - Linux o Mac: `curl -fLO https://raw.githubusercontent.com/ac3colombia/josm-perfiles/main/josm-perfil.sh && chmod +x josm-perfil.sh`
   - Windows (cmd): `curl -fLO https://raw.githubusercontent.com/ac3colombia/josm-perfiles/main/josm-perfil.bat`
3. Ábrelo:
   - `./josm-perfil.sh indoor` (o `evacuacion`, `aceras`, `rios`, `desastres`, `notas`). En Windows, `josm-perfil.bat indoor`.
   - Sin nada (`./josm-perfil.sh`), pregunta qué abrir.
   - `./josm-perfil.sh normal` abre **tu JOSM de siempre** (tus preferencias de siempre), sin perfil de AC3, pero con las opciones de Java correctas y sin OpenWebStart. Sirve para quien solo quiere que JOSM arranque sin pelear con Java.

**Actualización automática.** Cada vez que abres un perfil, el script baja su `config.xml` de GitHub y lo compara con el que tienes. Si cambió, lo vuelve a cargar: se reemplazan las listas que trae el perfil (plugins, estilos, reglas, capas y filtros) y se conservan tu sesión de OSM, el historial y las ventanas. Si agregaste a mano un estilo, regla o filtro a un perfil, se pierde al actualizar: lo personal conviene ponerlo en el perfil `normal`. Sin conexión, abre el perfil como estaba. Para no actualizar: `AC3_NO_ACTUALIZAR=1 ./josm-perfil.sh indoor` (en Windows, `set AC3_NO_ACTUALIZAR=1`).

**Plugins y versión de JOSM.** JOSM no baja solo los plugins de un perfil nuevo (avisa «no ha podido encontrar información sobre los complementos»), así que el script baja los que falten, con sus dependencias, a `~/.josm-perfiles/<perfil>/plugins`. También compara tu jar con la versión probada que publica https://josm.openstreetmap.de/tested y, si hay una más nueva, la baja. Los perfiles traen `pluginmanager.version-based-update.policy` y `pluginmanager.time-based-update.policy` en `always`: después de actualizar JOSM, los plugins se actualizan sin el aviso «¿Deseas actualizar los complementos ahora?». En Windows esto lo hace `josm-perfil-ayuda.ps1`, que el `.bat` baja y corre solo. `AC3_NO_ACTUALIZAR=1` apaga ambas cosas.

**Por qué no se pasa la URL directo a JOSM:** al arrancar con pantalla, JOSM no puede bajar por https el archivo de `--load-preferences` («HTTP factory has not been set»). El script lo baja a `~/.josm-perfiles/<perfil>/ac3-perfil-config.xml` y se lo pasa como archivo local.

Cada perfil guarda todo en `~/.josm-perfiles/<perfil>`. Para empezar de cero, borra esa carpeta.

## Cómo funciona

JOSM guarda sus preferencias en una carpeta. Con `-Djosm.home=<carpeta>` se le dice qué carpeta usar, así que cada perfil es una carpeta distinta. La primera vez (cuando la carpeta del perfil no existe) se usa `--load-preferences` con el `config.xml` del perfil.

El `config.xml` usa `operation="replace"` y no `append`. Motivo: con `append`, JOSM solo agrega a una lista que ya exista en las preferencias; en un perfil nuevo esas listas (estilos, reglas, plugins, filtros, capas) todavía no existen, y JOSM las **omite** con el aviso «Settings file asks to append preferences to … but its default value is unknown at this moment» (código de JOSM: `PreferencesUtils.appendPreferences`). Con `replace` cada lista queda tal cual está en el archivo; por eso el archivo trae completo lo que JOSM tendría por defecto: su estilo normal (`resource://styles/standard/elemstyles.mapcss`, marcado en `mappaint.style.known-defaults`), sus 12 reglas internas del validador (`resource://data/validator/*.mapcss`) y su sitio de imágenes (`https://josm.openstreetmap.de/maps`), más lo de AC3. Se carga en una carpeta nueva y cada vez que el perfil cambia en GitHub (ver «Actualización automática»).

**Hashtag #AC3.** Cada `config.xml` trae `upload.comment.history` con `#AC3` y `upload.comment.last-used` en el año 2100. JOSM solo pone escrito el último comentario si se usó hace menos de `upload.comment.max-age` (4 horas); con la fecha en el futuro, el primer envío del perfil ya trae `#AC3` y la persona decide si lo deja. Después JOSM guarda la fecha real. `upload.changeset.hashtags` (por defecto sí) pasa los hashtags del comentario a la etiqueta `hashtags`. Al actualizar un perfil que ya existe, estas dos claves se quitan (igual que `osm-download.bounds`) para no borrar el historial de comentarios de la persona.

## Contenido

- `perfiles/<perfil>/config.xml`: lo que se agrega a JOSM en cada perfil.
- `estilos/`: estilos MapCSS de AC3.
- `presets/ac3_presets.xml`: preajustes de AC3; `presets/iconos/`: el símbolo de AC3 del botón.
- `validaciones/`: reglas del validador de AC3.
- Las capas vienen de [ac3colombia/capas-josm](https://github.com/ac3colombia/capas-josm).

Preguntas: contacto@ac3.org.co

## Consejos del perfil `rios`

- Activa las capas del IGAC en el menú **Imágenes** (salen arriba con el prefijo «AC3 ·»). Son superposiciones: ponlas sobre una ortofoto o imagen satelital.
- **FastDraw**: escoge su herramienta en la barra de la izquierda (o su atajo de teclado) y arrastra siguiendo el río; `Enter` termina. La simplificación de la línea se ajusta en sus preferencias.
- **continuosDownload**: baja los datos de OSM solo al moverte; se enciende y apaga con la tecla `Z` (ver «Descarga continua con la tecla Z»). No lo uses a zoom muy alejado.
- **Sentido del agua:** la línea se dibuja de arriba (nacimiento) hacia abajo (desembocadura). Para ver las flechas: Preferencias > Vista > dibujar la dirección de las vías.
- Las capas del IGAC sirven de guía: verifica con la imagen antes de trazar, y la licencia de algunas capas está por verificar [!].

## Preajustes de AC3

`presets/ac3_presets.xml` es un archivo de preajustes de JOSM (*tagging presets*). Los 6 perfiles lo cargan en `taggingpreset.entries`, junto con los preajustes internos de JOSM (`resource://data/defaultpresets.xml`). Sale en el menú **Preajustes > AC3** y como botón con el símbolo de AC3 al final de la barra de herramientas (en la lista `toolbar` es `tagginggroup_AC3`, el nombre que JOSM da a un grupo de preajustes; la lista trae completa la barra por defecto de JOSM 19700 y el botón al final). Al hacer clic se abre el menú del grupo:

| Grupo | Preajustes y etiquetas |
|---|---|
| Interiores | Cuarto o espacio (`indoor=room` + `level` + `name` + `ref` + `room=*`) · Pasillo de ruteo (`highway=corridor` + `level`) · Puerta (`door=*` + `level`) · Escalera (`highway=steps` + `level`, `repeat_on` opcional) |
| Emergencia | Salida de emergencia (`entrance=emergency`) · Punto de encuentro (`emergency=assembly_point` + `name` + `source=survey`) · Extintor (`emergency=fire_extinguisher` + `level`) · Pulsador de alarma (`emergency=fire_alarm_box` + `level`, sin `indoor=yes`) · Camilla (`emergency=stretcher`) · DEA (`emergency=defibrillator` + `indoor=yes` + `level`) · Ruta de evacuación en interiores (relación `type=route` + `route=evacuation` + `evacuation_route=fire;earthquake` + `indoor=yes` + `level` + `name`; esquema en borrador: [User:Angoca/Indoor_evacuation_routes](https://wiki.openstreetmap.org/wiki/User:Angoca/Indoor_evacuation_routes)) |
| Aceras | Acera o andén (`highway=footway` + `footway=sidewalk` + `surface`, `width` opcional) · Cruce peatonal (`highway=footway` + `footway=crossing` + `crossing=*`) · Bordillo (`barrier=kerb` + `kerb=raised/lowered/flush`) |
| Desastres | Daño por terremoto (`damage:type=earthquake`, `damage:date`, `damage:event`, `damage:event:wikidata`), con los valores del Palmar por defecto. Usan `use_last_as_default="force"`: también se llenan en edificios que ya tienen etiquetas, y JOSM recuerda el último valor usado (para otro evento se cambian una vez) |

Cada etiqueta se revisó en la wiki de OSM y en taginfo (30-dic-2026). `emergency=stretcher` tiene página en la wiki pero casi no se usa (4 veces en taginfo). El archivo se valida con el lector de JOSM 19700 (`TaggingPresetReader.readAll` con validación contra el esquema). Si cambias la barra de herramientas a mano, vuelve a la de AC3 cuando el perfil se actualice.

## Descarga continua con la tecla Z

En `aceras`, `rios` y `notas` la tecla `Z` (sola) enciende y apaga el plugin continuosDownload. `Ctrl+Z` sigue siendo deshacer. Se revisó que ni el núcleo de JOSM 19700 ni los plugins de esos perfiles usan la `Z` sola (en buildings_tools es `Alt+Z`; en utilsplugin2, `Mayús+Z`, `Alt+Mayús+Z` y `Ctrl+Mayús+Z`). El perfil la guarda como lo hace JOSM con un atajo cambiado por el usuario:

```xml
<list key="shortcut.entry.continuosdownload:activate">
  <!-- longText, requestedKey, requestedGroup, assignedKey (90 = Z), assignedModifier (0 = sin modificador), assignedDefault, assignedUser -->
  ...
</list>
```

`requestedKey` se deja en 65535 (lo que pide el plugin: sin tecla), así «Restablecer» en Preferencias > Atajos de teclado lo deja sin tecla. Se cambia allí mismo (busca «continuous download»).

## Filtros

Cada perfil trae filtros listos en la ventana **Filtros** (menú Ventanas > Filtros, o `Alt+Mayús+F`), todos **apagados**: se encienden con la casilla «E». Casi todos están «invertidos» (casilla «I»): muestran solo lo que cumple la búsqueda y ocultan o atenúan lo demás. «Ocultar» (casilla «H») quita del mapa lo filtrado; sin ella, solo se ve atenuado.

| Perfil | Filtros (en ese orden) |
|---|---|
| `indoor` | `indoor=room` · `indoor=*` · `indoor=wall OR building=*` · `repeat_on` · `highway=corridor` · `indoor=corridor` · `"building:part"=*` · `window=*` · `-repeat_on=*` (este no está invertido) |
| `aceras` | `barrier=kerb` · `sidewalk=*` · `highway=footway and footway=crossing` · `highway=footway and footway=sidewalk` · `highway=footway and -(footway=crossing or footway=sidewalk)` · `highway=footway AND -footway=*` (modo reemplazar) · `highway = /^(primary\|primary_link\|secondary\|secondary_link\|tertiary\|residential)/` (expresión regular) |
| `rios` | `waterway=*` |
| `evacuacion` | Un filtro por piso: `-level=* OR level~"((.*;)\|(.*[0-9.]-))?0([;-].*)?"` y lo mismo para 1, 2, 3, 4 y -1 (deja ver ese piso, también en listas `0;1` y rangos `0-1`, y lo que no tiene `level`: contorno del edificio, andenes de afuera, punto de encuentro) · «solo lo de evacuación» (relaciones `route=evacuation` y sus miembros, `emergency=*`, `entrance=*`, `exit=*`, ascensores, escaleras, tableros, muros y edificios; atenúa lo demás) · `indoor=room OR indoor=area OR indoor=corridor` (oculta cuartos y pasillos; no invertido). Encender un solo filtro de piso a la vez |
| `desastres` | `"damage:type"=*` · `building=* OR "destroyed:building"=*` · `"destroyed:building"=*` · `"damage:date"=2026-08-10` |

## Perfil `evacuacion`

Sirve para **armar las relaciones de rutas de evacuación** en un edificio que ya tiene su mapa de interiores (cuartos, pasillos de ruteo `highway=corridor`, escaleras, puertas, salidas). Esquema en borrador: [User:Angoca/Indoor_evacuation_routes](https://wiki.openstreetmap.org/wiki/User:Angoca/Indoor_evacuation_routes). Ejemplo: las 25 rutas de los edificios 310 y 311 de la UNAL (Facultad de Ciencias Económicas, Bogotá).

**La relación:** `type=route` + `route=evacuation` + `evacuation_route=fire;earthquake` + `indoor=yes` + `level` (el de la primera vía, es decir, el piso donde empieza; `level=0` es el piso 1) + `name`. Miembros en orden desde el salón hasta afuera: las vías (rol vacío o `forward` si la vía está dibujada en el sentido de la ruta, `backward` si está al revés), la puerta de salida con rol `exit` (nodo con `entrance=emergency`, `main` o `yes`) y el punto de encuentro con rol `assembly_point` (`emergency=assembly_point`, con `name`). Nunca un ascensor.

**Cómo se arma, paso a paso:**
1. Enciende el filtro del piso (ventana Filtros) para ver solo ese piso.
2. Selecciona, en orden, las vías desde el salón hasta la salida, luego la puerta y el punto de encuentro (con `Ctrl` + clic).
3. Botón **AC3 > Emergencia > Ruta de evacuación en interiores (relación)**, y ahí «Nueva relación» (o el panel **Relation Toolbox**). En el editor de relaciones, el campo de rol ofrece los roles del preajuste (`exit`, `assembly_point`, vacío, `forward`, `backward`) y el validador de JOSM avisa si un rol no corresponde al tipo de objeto.
4. En el editor de relaciones revisa la columna de la derecha: si la línea de conexión se corta, hay un **hueco** entre dos vías (falta una vía o están en desorden; el botón «Ordenar» ayuda).
5. Mira el mapa: las vías de la ruta salen en verde con flechas; las flechas deben apuntar hacia la salida. Corre el validador (`Mayús+V`).

**El validador** (`validaciones/evacuacion_ac3.validator.mapcss`) avisa: ruta sin salida (`exit`) o sin punto de encuentro (`assembly_point`), o con más de uno; ruta sin `level`, sin `name` o sin `evacuation_route`; `level` de la relación distinto del de la primera vía; nodo `exit` sin `entrance=*` (o con `exit=no`, `locked=yes`, `access=no/private`, `entrance=service`), o `exit` en una vía; miembro `assembly_point` sin `emergency=assembly_point`; punto de encuentro sin `name`; **ascensor dentro de la ruta (error)**; pasillo interior de la ruta sin `level`; rol de vía que no es vacío, `forward` ni `backward`; tablero de evacuación sin `level`; y, solo como información («Otro»), roles `forward` y `backward` mezclados (según el borrador son válidos; el aviso es para revisar las flechas).

**Lo que el validador no puede revisar** (MapCSS mira un objeto y sus padres o hijos, no varias relaciones ni el orden de los miembros): los **huecos** entre vías consecutivas (se ven en el editor de relaciones, paso 4) y los **nombres repetidos** entre relaciones (se ven en el panel Relaciones, ordenado por nombre).

## Perfil `desastres`

El estilo `estilos/danos_terremoto_ac3.mapcss` es el que se usó para validar los daños del **terremoto del Palmar (10-ago-2026)**. Colorea los edificios según tengan bien las 4 etiquetas del evento:

- `damage:type=earthquake`
- `damage:date=2026-08-10`
- `damage:event=2026ColombiaEarthquake-Palmar`
- `damage:event:wikidata=Q140984463`

Verde = edificio (`building`) con las 4 correctas; azul = destruido (`destroyed:building`) con las 4 correctas; rojo = tiene etiquetas de daño pero le falta alguna o tiene un valor mal; magenta = tiene `building` y `destroyed:building` a la vez.

**Para usarlo en otro evento:** copia el archivo, cambia en los selectores 2 y 3 los cuatro valores (tipo de daño, fecha, nombre del evento y el elemento de Wikidata del evento), cambia el `title` de `meta`, y en el perfil cambia la URL del estilo y el filtro de `"damage:date"` por la nueva fecha. Si el evento no es un sismo, `damage:type` cambia (por ejemplo `flood` o `landslide`) [!] verificar el valor en la wiki de OSM ([Key:damage](https://wiki.openstreetmap.org/wiki/Key:damage)) antes de mapear.

## Copia de JOSM en Releases

En [Releases](https://github.com/ac3colombia/josm-perfiles/releases) hay una copia del `josm-tested.jar` probado, con su número de versión, por si la página de JOSM no responde. JOSM es software libre (GPL v2 o posterior); la copia es idéntica a la oficial de https://josm.openstreetmap.de, de donde sale su código fuente.

**Overpass:** todos los perfiles de AC3 descargan por Overpass desde el servidor de AC3, `https://overpass.ac3.org.co/api/` (preferencia `download.overpass.server`), y no desde overpass-api.de. [!] Los datos de ese servidor pueden ir con horas de retraso: para editar lo más reciente, use la descarga normal de la API de OSM.
