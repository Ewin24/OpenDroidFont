# Requerimientos: app Flutter de fuentes open source

29 dic 2026 · @Baguer

## Resumen

La app permite explorar, probar, instalar y configurar fuentes tipográficas open source en teléfonos Android. V1 se enfoca en Xiaomi, Redmi y POCO, donde puede cambiar la letra de todo el sistema sin root mediante la app Temas. En los demás Android, V1 exporta la fuente para usarla en otras apps. iOS llega en V2.

La condición principal es que Xiaomi autoriza cada paquete desde sus servidores y puede rechazarlo. Por eso el proyecto empieza con una prueba en teléfonos reales, antes de construir la app.

Este documento usa tres términos que no son equivalentes:

- **Instalar:** la fuente queda disponible para que otras apps compatibles la elijan.
- **Aplicar al sistema:** la fuente reemplaza la de menús, ajustes y notificaciones.
- **Exportar:** la app entrega el archivo para importarlo en otra app, como un editor de video.

Supuestos de partida, por confirmar en la última sección: app gratuita, sin cuentas de usuario, en español e inglés, publicada en Google Play.

## Viabilidad por plataforma

Xiaomi es la marca viable para empezar: tiene una vía sin root para cambiar la fuente de todo el sistema. Samsung, en cambio, cerró la suya en marzo de 2026.

| Plataforma | Vía | Qué consigue el usuario | Condición o límite | Decisión |
| --- | --- | --- | --- | --- |
| Xiaomi, Redmi, POCO | Paquete de tema .mtz en la app Temas | Aplicada al sistema | [Probado sin root en HyperOS 4, ROM china](https://github.com/zhangswings/hyperos-font-mtz); falta comprobar la ROM global | V1 |
| Android, todos | Exportar el archivo | Fuente utilizable en apps que importan TTF u OTF | [CapCut y PixelLab lo permiten; WhatsApp e Instagram no](https://fonter.am/en/articles/how-to-install-fonts-on-android) | V1 |
| vivo e iQOO | Paquete de tema .txj | Aplicada al sistema | [Funciona sin root según iFont](https://ifontapp.com/help/system-fonts/vivo/); falta probarlo | V1.1, si pasa la prueba |
| iOS | Registro de fuentes del sistema | Fuente disponible en apps compatibles | [Solo fuentes incluidas en la app u On-Demand Resources](https://developer.apple.com/documentation/xcode/configuring-custom-fonts), con permiso del usuario | V2 |
| iOS | Perfil de configuración | Igual, para fuentes importadas | El usuario lo instala a mano en Ajustes; [una fuente TTF u OTF por bloque del perfil](https://mosen.github.io/profiledocs/payloads/font.html) | V2 |
| Samsung con One UI 8.5 o parche de marzo de 2026 | FlipFont | Nada con fuentes propias | [Solo acepta paquetes firmados por Monotype o Samsung](https://sammyguru.com/one-ui-8-5-march-patch-update-breaks-custom-font-support/) | Exportar y guiar a Galaxy Store |
| Samsung anterior | FlipFont | Aplicada al sistema | [Dependía de simular que Galaxy Store era el instalador](https://droidwin.com/why-custom-fonts-will-not-work-on-one-ui-8-5-and-beyond/) | Fuera de alcance |
| Android con root | Módulo que reemplaza la fuente | Aplicada al sistema | Exige root; riesgo para el equipo | Por decidir |

### Qué se sabe de Xiaomi

La app crea el paquete .mtz y el usuario lo importa y lo aplica en Temas. Ese último paso no se puede automatizar sin permisos especiales.

- **Xiaomi puede rechazar el paquete al aplicarlo.** Temas consulta la autorización en sus servidores y a veces responde [«downloadRight!402»](https://github.com/zhangswings/hyperos-font-mtz/releases/tag/v1.0.0). Depende de la cuenta, la red y la ROM, no del paquete.
- **La ROM global es la mayor duda.** El mismo proyecto advierte que [restringe más la importación local](https://github.com/zhangswings/hyperos-font-mtz). Otra guía dice que casi siempre hace falta [desbloquear el equipo o usar otra ROM](https://fonter.am/en/articles/how-to-install-fonts-on-android).
- **La pestaña Fuentes puede estar oculta.** iFont indica que aparece al [cambiar la región a India o Indonesia](https://ifontapp.com/help/system-fonts/xiaomi/).
- **La fuente puede revertirse.** En algunas versiones Temas vuelve a comprobar los paquetes y [restaura MiSans a las pocas horas](https://ifontapp.com/help/system-fonts/xiaomi/).
- **Las apps con fuente propia no cambian.** Esto ocurre con cualquier vía, incluso con root.

### Por qué Android lo impide

El servicio de fuentes de Android 12 y posteriores exige el permiso `UPDATE_FONT`, [reservado a apps privilegiadas o firmadas por el fabricante](https://source.android.com/docs/core/fonts/custom-font-fallback). Una app de Google Play no puede obtenerlo.

### Límites de iOS que condicionan V2

- **La fuente del sistema no se puede cambiar.** Apple [lo confirma en su foro](https://developer.apple.com/forums/thread/756340).
- **Las fuentes descargadas no se pueden registrar.** Intentarlo devuelve el [error 306](https://developer.apple.com/forums/thread/861645), también con Background Assets.
- **On-Demand Resources está obsoleto desde iOS 27** y [Apple anuncia que lo retirará](https://developer.apple.com/help/app-store-connect/reference/on-demand-resources-size-limits/). Por eso el catálogo instalable de iOS viaja dentro de la app.
- **En iOS 27.0 algunas fuentes desaparecen al reiniciar.** [Apple reprodujo el fallo y lo investiga](https://developer.apple.com/forums/thread/847370); la app debe detectarlo y ofrecer reinstalar.
- **Si se borra la app, iOS borra sus fuentes.** No aplica a las instaladas por perfil, que se quitan desde Ajustes.

## Usuarios y objetivos

V1 sirve primero a quien tiene un Xiaomi y quiere cambiar la letra de todo el teléfono.

| Usuario | Qué necesita | Cómo lo resuelve la app |
| --- | --- | --- |
| Usuario de Xiaomi que personaliza su teléfono | Cambiar la letra de menús, ajustes y notificaciones | Paquete .mtz listo y guía para aplicarlo en Temas |
| Persona con dificultad de lectura | Letras más legibles en todo el sistema | Colección de lectura fácil, prueba con texto propio y aplicación en Xiaomi |
| Creador de contenido con cualquier Android | Fuentes de marca en editores de foto y video | Exportar el archivo con instrucciones por app |
| Usuario de otra marca | Saber si su teléfono permite cambiar la letra | Diagnóstico claro al abrir la app |

### Métricas de éxito

Las metas son propuestas iniciales; se ajustan con los datos de la beta.

| Métrica | Meta en V1 |
| --- | --- |
| Instalaciones iniciadas en modelos Xiaomi aprobados que terminan aplicadas | 70 % o más |
| Fuentes que siguen aplicadas 7 días después | 80 % o más |
| Exportaciones iniciadas que se completan | 90 % o más |
| Tiempo desde abrir la app hasta la primera fuente aplicada en Xiaomi | 3 minutos o menos (mediana) |
| Sesiones sin cierres inesperados | 99,5 % o más |
| Reseñas que reclaman que la app «no cambia la letra» | Menos del 5 % |

## Alcance por versión

V1 es Android con Xiaomi como primera marca. Cada marca nueva entra solo después de probarla en equipos reales.

| Versión | Incluye |
| --- | --- |
| V1 | Diagnóstico del equipo, catálogo, vista previa y configuración, creación y aplicación guiada de paquetes .mtz en Xiaomi, comprobación y aviso de reversión, exportación en cualquier Android, importación de archivos, «Mis fuentes» y licencias |
| V1.1 | Paquetes .txj para vivo e iQOO, comparador de fuentes y aviso de actualizaciones |
| V2 | iOS: instalación por registro del sistema y por perfil |
| Por decidir | Módulo para Android con root, estilos fijos desde fuentes variables y copia de seguridad |

### Fuera de alcance

- Eludir la autorización de Xiaomi con módulos, certificados ajenos o versiones modificadas de Temas.
- Eludir los controles de firma de Samsung o de cualquier otro fabricante.
- Obtener root o desbloquear el gestor de arranque.
- Cambiar la fuente del sistema en iOS.
- Vender fuentes o distribuir fuentes comerciales.
- Teclados con letras decorativas Unicode, que no son fuentes.
- Cambiar emojis.

## Requisitos funcionales

Son 39 requisitos en ocho módulos; 32 forman V1. «Ambas» significa Android en V1 e iOS desde V2. La última columna dice cómo se comprueba cada uno.

### A. Diagnóstico del equipo

| ID | Requisito | Plataforma | Versión | Se acepta cuando |
| --- | --- | --- | --- | --- |
| RF-01 | Detectar sistema, versión, fabricante, capa del fabricante y parche de seguridad | Ambas | V1 | El resultado coincide con Ajustes en todos los equipos de prueba |
| RF-02 | Mostrar «Qué puedes hacer en este teléfono» antes de la primera instalación | Ambas | V1 | El usuario ve si puede instalar, aplicar al sistema o solo exportar |
| RF-03 | Obtener las reglas de compatibilidad de un archivo remoto versionado, con copia incluida en la app | Ambas | V1 | Se puede desactivar una vía sin publicar una versión nueva |
| RF-04 | Mostrar «Instalar» solo si hay una vía verificada para el equipo | Ambas | V1 | Sin vía verificada, el botón principal dice «Exportar» |

### B. Catálogo

| ID | Requisito | Plataforma | Versión | Se acepta cuando |
| --- | --- | --- | --- | --- |
| RF-05 | Listar familias con su nombre escrito en la propia fuente | Ambas | V1 | La lista se desplaza sin saltos y muestra un texto provisional mientras carga |
| RF-06 | Buscar por nombre o diseñador, sin distinguir mayúsculas ni tildes | Ambas | V1 | «jose» encuentra «José» |
| RF-07 | Filtrar por categoría, alfabeto, número de estilos, fuente variable y licencia | Ambas | V1 | Los filtros se combinan y muestran cuántos resultados quedan |
| RF-08 | Ordenar por popularidad, nombre o fecha | Ambas | V1 | El orden elegido se conserva al volver |
| RF-09 | Mostrar la ficha: diseñador, versión, estilos, alfabetos, tamaño y licencia | Ambas | V1 | Ningún campo obligatorio aparece vacío |
| RF-10 | Ofrecer colecciones: lectura fácil, títulos, texto largo, código y manuscritas | Ambas | V1 | Se editan desde el catálogo, sin publicar la app |
| RF-11 | Marcar favoritos | Ambas | V1 | Se conservan sin conexión y al reiniciar |

### C. Vista previa y configuración

| ID | Requisito | Plataforma | Versión | Se acepta cuando |
| --- | --- | --- | --- | --- |
| RF-12 | Probar con texto propio; el texto inicial incluye ñ, tildes, ü, ¿ y ¡ | Ambas | V1 | Los caracteres que la fuente no tiene se señalan |
| RF-13 | Ajustar tamaño, peso, cursiva, espacio entre letras, interlineado, alineación y fondo | Ambas | V1 | El cambio se ve al instante |
| RF-14 | Mover los ejes de las fuentes variables | Ambas | V1 | Los controles respetan el mínimo y máximo de cada eje |
| RF-15 | Guardar una configuración con nombre | Ambas | V1 | Se puede reabrir, renombrar y borrar |
| RF-16 | Ver la fuente en un chat, un documento y un artículo simulados | Ambas | V1 | Un aviso aclara que es una simulación |
| RF-17 | Comparar hasta tres fuentes con el mismo texto | Ambas | V1.1 | Los ajustes se aplican a las tres a la vez |

### D. Instalación en Xiaomi y exportación en Android

| ID | Requisito | Plataforma | Versión | Se acepta cuando |
| --- | --- | --- | --- | --- |
| RF-24 | Crear en el teléfono un paquete .mtz a partir de una fuente TTF u OTF, fija o variable | Xiaomi | V1 | Temas importa el paquete y muestra su nombre y vista previa |
| RF-35 | Guardar el paquete en Descargas, abrir Temas y guiar la importación y la aplicación paso a paso | Xiaomi | V1 | Una persona sin experiencia lo completa sin ayuda externa |
| RF-36 | Detectar la región, el tipo de ROM y la versión de Temas, y avisar si la pestaña Fuentes puede estar oculta | Xiaomi | V1 | El aviso explica qué cambia al modificar la región; el cambio lo hace el usuario |
| RF-37 | Ofrecer ayuda si Xiaomi rechaza el paquete: red, cuenta, permiso de ID de dispositivo y caché de Temas | Xiaomi | V1 | Si los pasos fallan, la app ofrece exportar y enviar un reporte |
| RF-38 | Comprobar si la fuente quedó aplicada, al volver de Temas y al abrir la app | Xiaomi | V1 | El estado coincide con lo que se ve en Ajustes |
| RF-39 | Avisar cuando la fuente se revierte y ofrecer aplicarla otra vez | Xiaomi | V1 | El aviso aparece al abrir la app y se puede desactivar |
| RF-25 | Explicar cómo volver a MiSans o Roboto antes de aplicar una fuente | Xiaomi | V1 | La reversión funciona en cada modelo aprobado |
| RF-22 | Exportar TTF, OTF o ZIP con el menú de compartir o a una carpeta elegida | Android | V1 | El ZIP incluye el archivo de licencia |
| RF-23 | Dar instrucciones para importar la fuente en apps compatibles | Android | V1 | Cada guía indica la fecha en que se comprobó |
| RF-26 | Generar un módulo reversible para equipos con root | Android | Por decidir | El equipo arranca y se puede desactivar el módulo |

### E. Instalación en iOS (V2)

| ID | Requisito | Plataforma | Versión | Se acepta cuando |
| --- | --- | --- | --- | --- |
| RF-18 | Instalar en un toque las fuentes incluidas en la app, eligiendo estilos | iOS | V2 | La fuente aparece en Ajustes > General > Fuentes |
| RF-19 | Instalar por perfil las fuentes descargadas o importadas, con guía paso a paso | iOS | V2 | La guía continúa donde quedó al volver de Ajustes |
| RF-20 | Verificar por nombre que la fuente sigue instalada, tras instalar y al abrir la app | iOS | V2 | Si falta, «Mis fuentes» lo muestra y ofrece reinstalar |
| RF-21 | Desinstalar las fuentes registradas y explicar cómo quitar un perfil | iOS | V2 | La fuente deja de aparecer en Ajustes |

### F. Importación de archivos

| ID | Requisito | Plataforma | Versión | Se acepta cuando |
| --- | --- | --- | --- | --- |
| RF-27 | Importar TTF, OTF y ZIP; con TTC, avisar que primero hay que separar sus fuentes | Ambas | V1 | Un archivo dañado se rechaza con un motivo claro |
| RF-28 | Leer nombre, estilo y licencia del archivo, y avisar si la licencia no se reconoce | Ambas | V1 | El usuario confirma que tiene derecho a usarla antes de continuar |

### G. Mis fuentes

| ID | Requisito | Plataforma | Versión | Se acepta cuando |
| --- | --- | --- | --- | --- |
| RF-29 | Listar las fuentes con su estado: descargada, instalada, falta o exportada | Ambas | V1 | El estado refleja el del sistema al abrir la pantalla |
| RF-30 | Mostrar el espacio usado y permitir borrar varias a la vez | Ambas | V1 | El espacio liberado se actualiza al borrar |
| RF-31 | Avisar cuando hay una versión nueva de una fuente | Ambas | V1.1 | El usuario decide si actualiza |

### H. Ajustes y ayuda

| ID | Requisito | Plataforma | Versión | Se acepta cuando |
| --- | --- | --- | --- | --- |
| RF-32 | Elegir idioma, tema claro u oscuro y descarga solo por wifi | Ambas | V1 | Los cambios no exigen reiniciar la app |
| RF-33 | Mostrar la licencia completa y los autores de cada fuente | Ambas | V1 | Se puede leer sin conexión si la fuente está descargada |
| RF-34 | Enviar un reporte de compatibilidad con los datos técnicos visibles antes de enviarlo | Ambas | V1 | Nada se envía sin la aprobación del usuario |

## Pantallas y flujos

En Xiaomi, la app prepara el paquete y acompaña al usuario; el toque final ocurre en Temas.

![Diagram: En Xiaomi la fuente llega a todo el sistema; si falla, se exporta (Flujo de instalación de V1 en Android)](images/chart-6ab26e6b0456ae9c.png)

+ El usuario elige una fuente
+ ¿Es un Xiaomi aprobado? · Modelo, ROM y versión de HyperOS
+ La app crea el paquete .mtz · Lo guarda en Descargas y abre Temas
+ El usuario lo importa y lo aplica · En Temas, con la guía de la app
+ ¿Quedó aplicada? · Se comprueba al volver de Temas
+ Aplicada al sistema (highlighted) · Al abrir, la app avisa si se revirtió
+ Exportar archivo · TTF, OTF o ZIP con su licencia
+ Ayuda y nuevo intento · Red, cuenta, permisos y caché
+ El usuario elige una fuente → ¿Es un Xiaomi aprobado?
+ ¿Es un Xiaomi aprobado? → La app crea el paquete .mtz: sí
+ La app crea el paquete .mtz → El usuario lo importa y lo aplica
+ El usuario lo importa y lo aplica → ¿Quedó aplicada?
+ ¿Quedó aplicada? → Aplicada al sistema: sí
+ ¿Es un Xiaomi aprobado? → Exportar archivo: no
+ ¿Quedó aplicada? → Ayuda y nuevo intento: no
+ Ayuda y nuevo intento → Exportar archivo: si sigue fallando

Exportar siempre queda disponible, también cuando Xiaomi rechaza el paquete. La vía de Xiaomi se activa por modelo y versión desde las reglas remotas de RF-03.

### Pantallas de V1

| Pantalla | Contenido principal | Acción principal | Estados que se deben diseñar |
| --- | --- | --- | --- |
| Bienvenida | Qué puede hacer este teléfono | Explorar fuentes | Equipo no reconocido |
| Explorar | Colecciones, buscador, filtros y lista | Abrir una fuente | Cargando, sin conexión, sin resultados |
| Ficha de la fuente | Vista previa, estilos, alfabetos y licencia | Instalar o Exportar | Descargando, instalada, falta, error |
| Configurar | Texto propio, tamaño, peso, ejes y fondo | Guardar configuración | Caracteres no disponibles |
| Guía de instalación | Pasos con imágenes para el equipo | Abrir Temas | En curso, aplicada, rechazada por Xiaomi, revertida |
| Mis fuentes | Fuentes con su estado y configuraciones guardadas | Reinstalar o borrar | Vacía, fuentes que faltan |
| Importar | Archivo elegido, datos y licencia | Añadir a Mis fuentes | Archivo dañado, licencia desconocida |
| Ajustes y ayuda | Idioma, tema, datos, licencias y reporte | Guardar | Sin conexión |

La navegación inferior tiene tres destinos: Explorar, Mis fuentes y Ajustes.

## Requisitos no funcionales

Los valores numéricos son objetivos de diseño, medidos en un equipo de gama media de cada plataforma.

| ID | Área | Requisito |
| --- | --- | --- |
| RNF-01 | Compatibilidad | Android 8.0 (API 26) o posterior; la vía de Xiaomi, solo en las versiones aprobadas en la fase 0. En V2, iOS 16 o posterior |
| RNF-02 | Compatibilidad | Apuntar a Android 16 (API 36) o superior, que [Google Play exige desde el 31 de agosto de 2026](https://support.google.com/googleplay/android-developer/answer/11926878) |
| RNF-03 | Rendimiento | Abrir en frío en 2 s o menos; mostrar la vista previa de una fuente descargada en 300 ms o menos |
| RNF-04 | Rendimiento | Desplazar el catálogo a 60 cuadros por segundo, cargando solo las fuentes visibles |
| RNF-05 | Tamaño | Descarga desde Google Play de 40 MB o menos. En V2, 200 MB o menos en iOS, con sus fuentes incluidas |
| RNF-06 | Sin conexión | Catálogo en caché, favoritos, fuentes descargadas y creación de paquetes funcionan sin red; aplicar en Xiaomi puede exigir conexión |
| RNF-07 | Seguridad | Descargar solo por HTTPS y verificar SHA-256 antes de abrir cada archivo |
| RNF-08 | Seguridad | Tratar los archivos importados como no confiables: límite de 50 MB, lectura aislada y rechazo de rutas peligrosas en los ZIP |
| RNF-09 | Seguridad | Los perfiles de iOS contienen únicamente bloques de tipo fuente |
| RNF-10 | Privacidad | Sin cuentas ni identificadores publicitarios; analítica anónima y desactivada hasta que el usuario acepte |
| RNF-11 | Privacidad | Los textos de prueba y las fuentes importadas nunca salen del teléfono |
| RNF-12 | Privacidad | Si se recogen datos personales en Colombia, cumplir la Ley 1581 de 2012 |
| RNF-13 | Accesibilidad | WCAG 2.2 nivel AA, lectores de pantalla y texto del sistema hasta 200 % sin cortes |
| RNF-14 | Accesibilidad | La interfaz usa siempre una fuente legible, aunque el usuario pruebe otra |
| RNF-15 | Idiomas | Español e inglés, con textos externos al código |
| RNF-16 | Permisos | No pedir acceso general al almacenamiento ni la lista completa de apps instaladas |
| RNF-17 | Calidad | Cobertura de pruebas de 80 % o más en la lógica de negocio; análisis estático sin advertencias |
| RNF-18 | Operación | Registrar errores sin datos personales y poder apagar una vía de instalación en menos de 1 hora |

## Arquitectura técnica y modelo de datos

Flutter resuelve la interfaz, las reglas y los datos. Registrar una fuente en el sistema exige código nativo en Swift y Kotlin.

![Diagram: Flutter decide la vía y el código nativo la ejecuta (Arquitectura de la app y del catálogo)](images/chart-e7ee3afe5090486b.png)

+ App Flutter (Dart)
  + Presentación · Pantallas y estado
  + Dominio · Elige la vía de instalación
  + Datos · Base local, caché, descargas
+ iOS (Swift), en V2
  + Core Text · Registrar y verificar
  + Perfil · Crear y entregar
+ Android (Kotlin)
  + Exportar · Compartir y guardar
  + Adaptadores · Xiaomi primero
+ Repositorio Google Fonts · Fuentes y licencias
+ Proceso de publicación · Valida licencia y SHA-256
+ Catálogo en CDN · JSON, reglas y archivos
+ Canal nativo tipado (Pigeon)
+ Repositorio Google Fonts → Proceso de publicación
+ Proceso de publicación → Catálogo en CDN
+ Catálogo en CDN → Datos: HTTPS
+ Presentación → Dominio
+ Dominio → Datos
+ App Flutter (Dart) → Canal nativo tipado (Pigeon)
+ Canal nativo tipado (Pigeon) → iOS (Swift), en V2
+ Canal nativo tipado (Pigeon) → Android (Kotlin)

Cada vía de instalación es un adaptador independiente. Agregar o apagar un fabricante no toca el resto de la app.

### Tecnologías propuestas

| Necesidad | Propuesta | Motivo |
| --- | --- | --- |
| Estado e inyección | Riverpod | Fácil de probar sin interfaz |
| Navegación | go\_router | Enlaces directos a una fuente |
| Base local | Drift (SQLite) | Consultas con filtros y migraciones |
| Descargas | Dio | Cancelar, reanudar y reintentar |
| Vista previa | [FontLoader](https://api.flutter.dev/flutter/services/FontLoader-class.html) | Carga fuentes mientras la app corre |
| Puente nativo | Pigeon | Contrato con tipos en Dart, Swift y Kotlin |
| Catálogo | JSON estático en CDN | Sin servidor propio que mantener |

En iOS (V2), las fuentes instalables irán en el paquete nativo de la app, con la capacidad «Install Fonts» activada.

### Paquete .mtz para Xiaomi

La estructura sale de un [proyecto abierto probado en HyperOS 4](https://github.com/zhangswings/hyperos-font-mtz); la fase 0 debe confirmarla en ROM global.

| Elemento | Requisito |
| --- | --- |
| Contenedor | Archivo ZIP con extensión .mtz |
| Fuente | Dentro de `fonts/`, sin modificar, con el nombre que espera Temas, por ejemplo `Roboto-Regular.ttf` |
| description.xml | Título, autor, versión y pesos que coincidan con los de la fuente |
| preview/ | Cuatro imágenes de 1080 × 1920 y una miniatura, generadas por la app |
| Formatos | TTF y OTF, fijas o variables; TTC no |
| Licencia | Visible en la app y, si Temas lo acepta, incluida en el paquete |

No encontramos una forma documentada de saber desde otra app qué fuente aplicó Temas. Para RF-38 se propone comparar cómo se dibuja un texto con la fuente del sistema y con la elegida; la fase 0 debe demostrar que funciona.

### Contrato con el código nativo

```dart
enum InstallRoute { iosRegister, iosProfile, themePackage, rootModule, exportOnly }
enum InstallStatus { installed, missing, pendingUser, rejected, reverted, unsupported, failed }

@HostApi()
abstract class FontInstallerApi {
  DeviceInfo getDeviceInfo();

  @async
  InstallResult install(InstallRequest request);

  @async
  InstallResult uninstall(List<String> postScriptNames);

  /// Xiaomi: compara el texto dibujado. iOS: busca por nombre.
  @async
  List<FontStatus> verify(List<String> postScriptNames);
}
```

### Entidades principales

| Entidad | Campos |
| --- | --- |
| FontFamily | id, nombre, diseñadores, categoría, alfabetos, versión, licencia, popularidad, incluida en iOS |
| FontFile | id, familia, estilo, peso, cursiva, ejes, nombre PostScript, formato, tamaño, SHA-256, URL |
| License | id, nombre, texto completo, nombre reservado, URL |
| Preset | id, nombre, familia, estilo, tamaño, espaciado, interlineado, ejes, fondo, texto |
| Installation | id, archivo, vía, estado, fecha, última verificación |
| CompatibilityRule | fabricante, modelo, región de la ROM, versiones, parche desde y hasta, vía, activa, fecha de comprobación |
| ImportedFont | id, archivo local, datos leídos, licencia declarada, fecha |

## Licencias y catálogo

El catálogo se genera desde el [repositorio de Google Fonts](https://github.com/google/fonts), que organiza las fuentes por licencia e incluye el texto legal de cada familia. La [API de Google Fonts](https://developers.google.com/fonts/docs/developer_api) exige clave y su documentación no menciona un campo de licencia, por lo que solo se usa como dato de popularidad.

### Reglas de publicación

1. Solo entran familias con licencia SIL OFL 1.1, Apache 2.0 o Ubuntu Font License 1.0.
2. Cada familia publicada lleva licencia, autores, versión de origen y SHA-256 de cada archivo. Si falta un dato, no se publica.
3. Un proceso automático prepara el catálogo y una persona aprueba cada versión.
4. En V2, el grupo incluido en iOS empieza con unas 150 familias. El número final depende del límite de 200 MB.
5. En Android, todo el catálogo se descarga cuando el usuario lo pide.

### Obligaciones de la licencia OFL

La [licencia SIL OFL](https://openfontlicense.org/open-font-license-official-text/), la más común del catálogo, impone estas condiciones al producto:

- **No vender una fuente por sí sola.** Si la app cobra algo, debe ser por funciones, nunca por acceder a una fuente.
- **Entregar siempre el aviso de derechos y la licencia** con cada copia exportada o instalada.
- **Respetar los nombres reservados.** Una versión modificada no puede conservar el nombre sin permiso. Esto afecta a crear estilos fijos desde fuentes variables, si se incluye más adelante.
- **No sugerir que los autores respaldan la app.**

Un abogado debe validar estas reglas, y en especial los paquetes .mtz, antes de publicar.

## Pruebas y criterios de aceptación

V1 se aprueba cuando los seis escenarios pasan en todos los equipos físicos que correspondan. Los emuladores no bastan, porque no reproducen las capas de cada fabricante.

| Escenario | Dado | Cuando | Entonces |
| --- | --- | --- | --- |
| 1. Aplicar en Xiaomi | Un modelo aprobado y una fuente descargada | El usuario completa la guía en Temas | Menús y ajustes usan la fuente, y la app muestra «Aplicada» |
| 2. Xiaomi rechaza | El mismo caso | Temas responde con el error 402 | La app ofrece la ayuda y, si no basta, exportar |
| 3. Reversión | Una fuente aplicada | Temas restaura MiSans | Al abrir, la app avisa y ofrece aplicarla otra vez |
| 4. Volver al original | Una fuente aplicada | El usuario sigue la guía de reversión | El teléfono vuelve a MiSans o Roboto |
| 5. Otra marca | Un Samsung con One UI 8.5 | El usuario abre una fuente | El botón dice «Exportar» y el aviso explica por qué no se puede aplicar |
| 6. Descarga alterada | Un archivo cuyo SHA-256 no coincide | Termina la descarga | La app borra el archivo y muestra un error con opción de reintentar |

### Equipos mínimos de prueba

| Equipo | Qué comprueba |
| --- | --- |
| Redmi Note con la ROM global que se vende en Colombia | Caso principal de V1 |
| POCO con ROM global | Diferencias entre submarcas |
| Xiaomi con HyperOS 4, ROM global | Última versión del sistema |
| Xiaomi o Redmi con HyperOS 2 o 3 | Versiones anteriores aún en uso |
| Xiaomi con ROM china | Referencia: es donde la vía está probada |
| Samsung Galaxy con One UI 8.5 | Exportación y mensaje para otras marcas |
| Motorola o Google Pixel | Android sin app de temas |
| Android 8.0 de gama baja | Rendimiento y versión mínima |

Cada Xiaomi se prueba con y sin cuenta iniciada, y se revisa a las 24 horas y a los 7 días para detectar reversiones.

## Plan de entregas

La fase 0 decide si el proyecto sigue: si la ROM global rechaza los paquetes, no conviene construir V1 como está. Las duraciones se estiman al cerrarla, con el equipo ya definido.

| Fase | Trabajo | Se cierra cuando |
| --- | --- | --- |
| 0. Prueba en Xiaomi | Aplicar un .mtz ya hecho y luego uno creado por nosotros; comprobar detección y reversión | Funciona en 3 de los 5 Xiaomi de prueba, y al menos 2 tienen ROM global |
| 1. Diseño y catálogo | Prototipo de las ocho pantallas; proceso de publicación del catálogo | Cinco usuarios de Xiaomi completan la guía en el prototipo |
| 2. Base de la app | Diagnóstico, catálogo, vista previa y configuración | RF-01 a RF-16 aprobados |
| 3. Instalación | Paquetes .mtz, guía, comprobación, exportación, importación y «Mis fuentes» | Los seis escenarios de prueba pasan |
| 4. Beta y publicación | Prueba cerrada en Google Play; revisión legal y de accesibilidad | Métricas de V1 cumplidas y app aprobada en Google Play |
| 5. V1.1 | vivo e iQOO, comparador y actualizaciones | Cada modelo activado tiene instalación y reversión comprobadas |
| 6. V2 | iOS | Registro y perfil comprobados en iPhone y iPad |

## Riesgos y decisiones pendientes

El mayor riesgo es depender de Xiaomi: puede rechazar los paquetes o cerrar la vía en cualquier actualización.

| Riesgo | Probabilidad | Impacto | Respuesta |
| --- | --- | --- | --- |
| La ROM global rechaza los paquetes .mtz | Alta | Alto | Fase 0 antes de construir; como alternativa, investigar cómo publicar las fuentes en la tienda oficial de Temas |
| Xiaomi cierra la vía, como hizo Samsung | Media | Alto | Reglas remotas para apagarla (RF-03) y exportación siempre disponible |
| La fuente se revierte sola | Alta en algunas versiones | Medio | Aviso y nueva aplicación guiada (RF-39) |
| Usuarios de otras marcas decepcionados | Alta | Medio | Ficha de Google Play que nombre las marcas compatibles; diagnóstico al inicio (RF-02) |
| La app no logra detectar si la fuente está aplicada | Media | Medio | Preguntar al usuario al volver de Temas |
| Una fuente se publica con licencia incorrecta | Baja | Alto | Validación automática más aprobación humana |

### Decisiones pendientes

1. ¿Qué modelos de Xiaomi, con qué versión de HyperOS y qué ROM, hay disponibles para la fase 0?
2. Si la ROM global rechaza los paquetes, ¿se cambia de marca, se busca publicar en la tienda de Temas o se lanza solo con exportación?
3. ¿Se acepta pedir al usuario que cambie la región del teléfono cuando la pestaña Fuentes esté oculta?
4. ¿Cuál es el modelo de ingresos: gratis, donaciones o pago por funciones?
5. ¿El código de la app también será open source? De ser así, ¿con qué licencia?
6. ¿Cuáles son el nombre de la app, el presupuesto, el equipo y la fecha objetivo?
