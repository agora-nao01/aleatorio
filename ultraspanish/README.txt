ULTRASPANISH 2.0 CLIMAX - TRADUCCIÓN AL ESPAÑOL
Adaptación del paquete Turksih_translate_mode.zip proporcionado (v1.8.0).

CONTENIDO
- main.lua: inicializa los módulos de interfaz y subtítulos.
- engine.lua: conserva los hooks IL2CPP originales para texto UI.
- subtitle_engine.lua: conserva los hooks nativos de subtítulos.
- translations.lua: diccionario de interfaz, títulos de niveles y descripciones de dificultad en español.
- subtitles_es.lua: líneas de diálogo conocidas en español.
- manifest.json: metadatos del mod.

INSTALACIÓN
Instala el ZIP usando el mismo cargador/mod manager y el mismo método que
utilizas para el mod turco original. Conserva la estructura interna del paquete.
No lo instales como APK ni reemplaces archivos originales del juego.

IMPORTANTE
Esta adaptación mantiene la arquitectura y los hooks del ZIP de origen, pero
no se ha ejecutado dentro de ULTRADROID Jakitomized Edition / 8c2v.
El diccionario incluye más títulos de niveles y descripciones de dificultad, pero solo traduce cadenas que coincidan exactamente con las incluidas. Los textos de
imágenes, texturas y diálogos no incluidos seguirán en su idioma original.
Haz una copia de seguridad y prueba el mod; la compatibilidad depende del
ModLoader y de la versión concreta del juego.

REGISTRO DE TEXTOS PENDIENTES (v1.2)
main.lua tiene CAPTURE_PENDING=true. Mientras juegas, el log del cargador
mostrará líneas "[UltraSpanish PENDIENTE] ..." y "[UltraSpanish SUBTITULO
PENDIENTE] ..." con cada texto exacto que aún está en inglés. Envía esas
líneas para completar el diccionario. Cuando termines, pon CAPTURE_PENDING=false.

v1.3: la fuente del juego no muestra á é í ó ú ñ (el texto quedaba en blanco);
la interfaz ahora usa letras sin acento. Las descripciones de dificultad
(varias líneas y colores) se traducen por fragmentos.

v1.7: coincidencia tolerante de frases largas y registro de pendientes también en
el archivo pendientes.txt dentro de la carpeta del mod (si el sistema permite
escribir). Envía ese archivo si algo sigue en inglés.

v1.8 (traduccion ampliada)
- Se agregaron ~55 cadenas pendientes del pendientes.txt: modulos de pierna/brazo/ala/corteza, 
  mensajes de arranque, Cyber Grind, consejos de Idolos y enemigos, menu de trucos, 
  ajustes de resolucion PSX, nombres de niveles/actos y textos de estado.
- Las nuevas cadenas usan letras sin acento (a e i o u n) por la limitacion de fuente del juego.
- Sigue habiendo textos largos de terminales y fragmentos de tipeo progresivo en ingles;
  captura mas pendientes jugando con CAPTURE_PENDING=true y reenvia el archivo.

v1.9: se agrego el texto de Gabriel de la fogata ("Silence. Introspection..." /
"Two defeats at the hands of the machine..." / "The pieces never fit together..."),
con variantes de tipeo progresivo, con triangulo y con saltos de linea.

v1.9.1: se agregaron la escena de la fogata con el Consejo ("The supposed Council...") y el texto del auditorio ("Death stains the auditorium...").

v1.9.2: correccion de subtitulos que no se mostraban. Las lineas de subtitulos_es.lua tenian acentos, n y signos de apertura que la fuente no dibuja (el subtitulo quedaba en blanco); subtitle_engine.lua ahora los convierte a letras base como la interfaz.

v1.9.3: subtitulos "Nothing but scrap!", "You're getting rusty, machine!" e "Is this what I lost to!?"; titulo "GABRIEL, THE APOSTATE OF HATE"; los subtitulos ahora se buscan sin distinguir mayusculas/minusculas (y se muestran en mayusculas si el original lo esta).

v1.9.4: terminales (modulos "STATUS CHECK", etc.) que no se traducian: las claves con \n literal ahora tambien se buscan con saltos de linea reales. Se agregaron los consejos del dia (Hitscan, observar al enemigo, Idolos, sonidos en reposo, trucos, Carga de bomba) y textos de logros/menu.

v1.9.5: medidor de estilo traducido: rangos (DESTRUCTIVO, CAOTICO, ...) y bonificaciones (BAJA, TIRO A LA CABEZA, EXPLOTADO, ENFURECIDO...). El motor reconoce lineas que empiezan con "+ ".

v1.9.6: nombres de rango del estilo (Chaotic, Supreme, SSadistic...) por letras para conservar el color; consejos de armas/puertas con colores originales; bonificaciones FISTFUL OF DOLLAR y FULL IMPACT; "MULTIPLIC." (la etiqueta se partia en dos lineas); captions "LIMBO /// THIRD"; "NOMBRE (n)" para enemigos como Radiant Zombie. Las frases largas ahora tambien se buscan ignorando etiquetas y saltos de linea (marcadores <1>..</1> = color de la N-esima etiqueta).

v1.9.7: captions de capitulo (LUST /// SECOND, etc.) mas robustos: ignoran mayusculas, espacios y el cursor, y se traducen tambien mientras se escriben. Ordinales hasta DECIMO.

v1.9.8: Consejo del dia de la terminal SmileOS: magenta/esquive, clavadora atractora, esquive/deslizamiento/salto, dano localizado del Revolver; descripcion de Carga de bomba.

v1.9.9 (version final): se agregaron 512 traducciones a partir de pendientes.txt: bestiario
(Ferrymen, Deathcatchers, Idols, Strays, Stalkers, demonios), consejos de armas y movimiento,
textos de terminales y datos, mensajes de arranque y calibracion, editor del modo libre, pesca,
nombres de niveles secretos, desafios y bonificaciones del medidor de estilo. Nuevas reglas del
motor para contadores ("HEADSHOT COMBO x5", "MULTIKILL x4", "+BEAM X2", "DISTANCE: 3.2",
"SIZE: 1"), tanto sueltos como dentro de lineas del medidor. main.lua queda activo (antes
main.lua.off) y CAPTURE_PENDING=false. Si quieres otra ronda de captura, ponlo en true.
Sin traducir a proposito: nombres propios (Ferryman, Stray, Knuckleblaster, Whiplash...), teclas
(LMB, RMB, CTRL), lineas de codigo del terminal y chistes internos. El tipeo progresivo de
terminales aun muestra fragmentos en ingles mientras se escribe, hasta completar la linea.


v1.9.10: tipeo progresivo de terminales (<mark>/<alpha>): el motor reconstruye el texto completo,
lo traduce y lo vuelve a cortar, asi ya no parpadea en ingles mientras se escribe. Testamento II
(titulo, "THE RESULTS REFUSE TO ALTER", "MY FAITH BEGINS TO FALTER") y las lineas repetidas
"FAILURE AFTER..." / "AGAIN AND AGAIN..." con cualquier cantidad de repeticiones. "TRUCOS ACTIVADOS".

v1.9.11: capitulo de Gabriel del Acto II. El juego arma ese texto por prefijos (las pausas "▼"
pasan a espacios dobles), asi que cada cuadro era una cadena distinta. Nuevo emparejamiento por
prefijo en el motor (prefix_match): cualquier texto largo del diccionario que se vaya escribiendo
poco a poco se traduce en proporcion, respetando las pausas y los saltos de parrafo. Se agrego el
texto completo del capitulo como clave unica.

v1.9.12 (modo captura): CAPTURE_PENDING=true. Los textos largos (25+ letras: bestiario, terminales,
dialogos) se guardan en pendientes_largos.txt, con limite aparte de 20000, y el resto en
pendientes.txt (limite 4000). Abre cada entrada del bestiario y cada terminal, y envia
pendientes_largos.txt para traducirlos. Al terminar, pon CAPTURE_PENDING=false.

v1.9.13: bestiario ampliado con 177 parrafos (Sisyphus, Minos, Powers, Virtues, Providence, Gabriel,
Hideous Mass, Mannequin, Leviathan, Geryon, Schism, Gutterman, Guttertank, Swordsmachine, Sentry,
Mindflayer, Drone, Streetcleaner, V1/V2, Mirror Reaper, Insurrectionist, Flesh Prison/Panopticon).
La captura (CAPTURE_PENDING) sigue activa para reunir las terminales que faltan.

v1.9.14: 43 textos nuevos (incluye 4 consejos del dia: resistencia, explosiones, rebote de golpe, arenas grandes) con etiquetas de color y varios parrafos que seguian en ingles aunque
sus frases sueltas ya estuvieran traducidas: descripciones de armas alternativas (Alt Fire:
rayo de 3 impactos, motosierra, gasolina, iman, taladro, cable, cohetes congelados, bala de canon,
nucleos de escopeta, moneda, etc.), consejos y tutoriales (esquive, golpe de suelo, deslizamiento,
parry, orbes de alma, dano duro, puertas de color dividido, "weigh your options"), pantalla de
muerte, aviso de reinicio del juego y "ENEMY STEP" con sus colores. Los pendientes.txt y
pendientes_largos.txt se vaciaron para empezar una captura limpia (CAPTURE_PENDING sigue en true).

v1.9.15: arreglo de fondo en engine.lua: los consejos con colores (<color>) cuyo texto completo estaba en el
diccionario SIN marcadores <1>..</1> se quedaban en ingles dentro del juego (solo traducia la palabra
suelta "Enemies"->"Enemigos"). Ahora se muestran traducidos (sin colores) y los que llevan marcadores
conservan el color. Nuevos: "Enemies scream when falling...", "Use the ATTRACTOR NAILGUN's magnets...",
"Attack sound cues...", terminal de puertas (OPENED/CLOSED), "BECOME MARKED FOR DEATH?", "Y E S",
"F E E D   I T ." (variantes de espaciado) y subtitulos "We're gonna need a bigger boom", "Here already?",
"FUCK!", "Whoosh!".

v1.9.16: consejo de los maniquies, testamentos III-V (lineas legibles en capturas; el texto exacto de IV y V
falta, hace falta captura con CAPTURE_PENDING), variantes de "BECOME MARKED FOR DEATH?".

v1.9.17: libro "1000-THR EARTHMOVER" (parrafos, version espaciada con tipeo), subtitulo "The pages of the book are
blank." y "PRESS "F" to CLOSE". Los demas libros requieren captura (pendientes_largos.txt).

v1.9.18: main.lua define MENU_SUBTITLE_ES ("EN ESPANOL") para el texto bajo el logo del menu principal. Si no aparece, copia el texto exacto original a MENU_SUBTITLE_ORIGINALS.

v1.9.19: la linea "EARLY_ACCESS READY [8c2]" del menu principal ahora agrega una segunda linea "EN ESPANOL".

v1.9.20: "EN ESPANOL" ahora va en la misma linea que [8c2] en el menu principal; se quito de main.lua la lista de textos de prueba (podia reemplazar VERSION/DEMO/etc. por error).

v1.9.21: se agregaron los archivos de terminal (EARTHMOVER / ANOMALY), el texto de Gabriel con "L U C I F E R" y "Whoops, sorry about that". CAPTURE_PENDING=false y pendientes vaciados. Para otra ronda de captura, pon CAPTURE_PENDING=true en main.lua.

v1.9.22: CAPTURE_PENDING=true para capturar testamentos IV-V y libros. Vuelve a false al terminar.

v1.9.23: Testamento IV completo, mensajes de pesca/cocina y "fuera de agua". Captura sigue en true.

v2.0 (version final): captura desactivada (CAPTURE_PENDING=false). Incluye Testamento IV completo, terminales de archivo, mensajes de pesca/cocina y "EN ESPANOL" junto a [8c2]. Para capturar mas textos, pon CAPTURE_PENDING=true en main.lua.

El menu principal muestra "SISTEMA V1 INICIADO - ULTRASPANISH 2.0" en la terminal junto al logo.
