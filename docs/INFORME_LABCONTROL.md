# LabControl · Informe técnico de las etapas 1 y 2

## 1. Objetivo

Configurar la base de una aplicación móvil Android para la gestión de equipos de laboratorio con Flutter y SQLite. La entrega comprende la pantalla de bienvenida, el tema visual, la organización del código y las dependencias de persistencia que se utilizarán en una etapa posterior.

## 2. Herramientas y versiones

| Herramienta | Versión |
| --- | --- |
| Windows | 11, versión 25H2, compilación 26200 |
| Flutter | 3.50.1, canal estable |
| Dart | 3.14.0 |
| Android SDK Build-Tools | 36.1.0 |
| Java | 21.0.10 LTS |

El entorno Android y sus licencias estaban configurados al comenzar la etapa.

## 3. Procedimiento de configuración

1. Se inspeccionó el directorio de trabajo. Los archivos `pubspec.yaml` y `.metadata`, junto con el módulo `android/`, confirmaron que el proyecto `labcontrol` ya estaba inicializado. Se conservó esa estructura y se mantuvieron los scripts existentes.
2. Se actualizó la descripción de la aplicación en `pubspec.yaml` y se verificó que su etiqueta en el manifiesto de Android fuera **LabControl**.
3. Se configuró el tema Material Design 3, se implementó la pantalla de bienvenida y se extrajo la tarjeta de presentación a un widget independiente.
4. Se resolvieron las dependencias directas, se adaptaron las pruebas de widgets y se verificó la disponibilidad de dispositivos Android.

## 4. Estructura de archivos

| Ruta | Responsabilidad |
| --- | --- |
| `android/` | Módulo Android. El manifiesto principal define el nombre visible de la aplicación. |
| `lib/main.dart` | Punto de entrada, título de la aplicación y configuración de la pantalla inicial. |
| `lib/theme/labcontrol_theme.dart` | Tema global Material 3 y esquema de colores. |
| `lib/screens/welcome_screen.dart` | Encabezado, estructura adaptable y desplazamiento vertical. |
| `lib/widgets/welcome_card.dart` | Tarjeta de presentación y botón de inventario deshabilitado. |
| `lib/models/` | Directorio reservado para los modelos de dominio. |
| `lib/database/` | Directorio reservado para la capa de persistencia. |
| `pubspec.yaml` y `pubspec.lock` | Declaración de dependencias y versiones resueltas. |
| `test/widget_test.dart` | Pruebas de la bienvenida y su comportamiento en una pantalla compacta. |

## 5. Dependencias

| Dependencia | Restricción | Versión resuelta | Uso previsto |
| --- | --- | --- | --- |
| `sqflite` | `^2.4.6` | 2.4.6 | Acceso a SQLite en Android. |
| `path` | `^1.9.1` | 1.9.1 | Composición de la ruta del archivo de base de datos. |
| `material_ui` | `^1.1.0` | 1.11.1 | Componentes Material de la interfaz. |

La aplicación de esta etapa se limita a la bienvenida. SQLite queda configurado como dependencia. El esquema, la apertura del archivo de base de datos y las operaciones CRUD se reservan para otra etapa.

## 6. Pantalla de bienvenida

El encabezado celeste (`#00AEEF`) presenta un icono de dispositivos y el nombre **LabControl**. Sobre el fondo blanco (`#FFFFFF`), la tarjeta celeste claro (`#E6F7FF`) contiene el título **Gestión de Equipos de Laboratorio** y una descripción breve. El azul oscuro (`#173E58`) se aplica a los textos y al icono.

Los márgenes respetan las áreas seguras del dispositivo y el ancho del contenido tiene un límite para mantener su legibilidad. El desplazamiento vertical permite acceder al contenido cuando la altura disponible es reducida o el sistema amplía el texto.

El botón **Explorar inventario** tiene su acción deshabilitada y la tarjeta indica que el inventario aún no está disponible. La pantalla se compone de contenido informativo y controles de presentación.

## 7. Comandos ejecutados y resultados

| Comando | Resultado |
| --- | --- |
| `flutter --version` | Confirmó Flutter 3.50.1 y Dart 3.14.0. |
| `java -version` | Confirmó Java 21.0.10 LTS. |
| `dart format lib test` | Revisó cinco archivos sin cambios de formato. |
| `flutter pub add sqflite path` | Identificó las dependencias existentes. La consulta en línea falló por un error de conexión. |
| `flutter pub add --offline sqflite path` | Resolvió ambas dependencias desde la caché local. |
| `flutter pub get` | Finalizó correctamente. Pub informó de cuatro versiones más recientes fuera de las restricciones vigentes. |
| `flutter analyze` | La ejecución final terminó sin incidencias. |
| `flutter test` | La ejecución final aprobó dos pruebas de widgets. |
| `adb devices -l` | El cliente no pudo iniciar por un error de permisos. Una consulta al servidor local confirmó que la lista de dispositivos estaba vacía. |
| `dart pub get --offline` | Regeneró la configuración de paquetes con el SDK instalado. |

## 8. Verificación de la aplicación

La primera prueba comprobó el nombre, el título, el icono, la tarjeta y el estado deshabilitado del botón. La segunda comprobó que se puede desplazar la pantalla hasta el botón en una superficie de 320 × 480 píxeles lógicos con una escala de texto de 1,8.

Al momento de la verificación no había un dispositivo Android disponible. La ejecución y la captura en un dispositivo quedaron pendientes.

## 9. Problemas encontrados y soluciones

- El lanzador del SDK instalado quedó esperando acceso a un bloqueo de caché fuera del área de escritura de la sesión. Se ejecutaron las verificaciones con una copia temporal de la misma versión del SDK. Al finalizar, se regeneró la configuración de paquetes y se restauró la ruta del SDK instalado en `android/local.properties`.
- La resolución en línea de `flutter pub add sqflite path` encontró un error de conexión con `pub.dev`. Se completó la operación con `--offline`, utilizando las versiones presentes en la caché. `flutter pub get` concluyó correctamente.
- El primer análisis detectó cinco avisos de obsolescencia por importar `package:flutter/material.dart` en Flutter 3.50.1. Se recuperó la dependencia `material_ui` que ya utilizaba el proyecto y se aplicó la importación vigente a la interfaz y a las pruebas.
- El cliente ADB de la sesión no pudo crear su directorio de configuración. La consulta directa al servidor ADB local, que ya estaba en ejecución, respondió correctamente con una lista vacía de dispositivos.

## 10. Espacios para capturas de evidencia

| Evidencia | Espacio reservado |
| --- | --- |
| Versiones de Flutter y Dart | **Figura 1.** Insertar captura de la salida de `flutter --version`. |
| Dependencias | **Figura 2.** Insertar captura de la resolución exitosa o de las entradas en `pubspec.lock`. |
| Análisis estático | **Figura 3.** Insertar captura del resultado final de `flutter analyze`. |
| Pruebas de widgets | **Figura 4.** Insertar captura del resultado final de `flutter test`. |
| Pantalla de bienvenida en Android | **Figura 5.** Insertar captura cuando se disponga de un dispositivo Android. |

## Etapa 2. Implementación de SQLite

### Objetivo

Preparar el almacenamiento local del inventario de equipos de laboratorio. Esta etapa define el modelo de datos, el esquema de SQLite y la apertura de la base. Las operaciones de inventario y las validaciones de los formularios corresponden a la Etapa 3.

### Modelo `Equipo`

`lib/models/equipo.dart` define un objeto inmutable. Los datos obligatorios se representan con `String`, el identificador con `int?` y la descripción con `String?`. El modelo contiene los tres estados admitidos y una lista de categorías sugeridas que se puede ampliar según el inventario.

`toMap()` convierte los campos en pares de columna y valor. Si el equipo es nuevo, omite el identificador para que SQLite lo genere. `fromMap()` recupera el identificador asignado y comprueba los tipos y el estado de la fila. Si la fila contiene datos incompatibles, informa el problema con `FormatException`. `copyWith()` permite cambiar los datos de un equipo conservando su identificador. El argumento `limpiarDescripcion: true` permite volver a una descripción nula.

### Tabla `equipos`

| Campo | Tipo SQLite | Propósito y restricciones |
| --- | --- | --- |
| `id` | `INTEGER` | Clave primaria de cada fila. `AUTOINCREMENT` permite que SQLite asigne el identificador al insertar. |
| `codigo` | `TEXT` | Código de inventario, por ejemplo `EQ-001`. Es obligatorio y `UNIQUE` impide guardar dos filas con el mismo código. |
| `nombre` | `TEXT` | Nombre obligatorio del equipo. |
| `categoria` | `TEXT` | Tipo de equipo obligatorio. Admite categorías como `Laptop`, `Computadora`, `Proyector`, `Herramienta`, `Instrumento` y `Otro`. |
| `estado` | `TEXT` | Valor obligatorio. `CHECK` admite `Disponible`, `Prestado` y `Mantenimiento`. Si se omite al insertar, SQLite asigna `Disponible`. |
| `ubicacion` | `TEXT` | Laboratorio o ubicación obligatoria del equipo. |
| `descripcion` | `TEXT` | Información opcional. Admite `NULL` y cadenas vacías. |

`NOT NULL` protege los campos obligatorios. Las comprobaciones `CHECK` de código, nombre, categoría y ubicación también rechazan cadenas vacías o compuestas solo por espacios ASCII, tabulaciones u otros separadores ASCII comunes.

### Inicialización y almacenamiento local

`lib/database/database_helper.dart` administra la conexión. Cuando la aplicación solicita `DatabaseHelper.instance.database` por primera vez, `sqflite` obtiene el directorio local mediante `getDatabasesPath()`. `path.join` compone la ruta de `labcontrol.db` y `openDatabase()` la abre de forma asíncrona con la versión 1. Al crear el archivo, `onCreate` ejecuta el esquema de `equipos`. Las aperturas posteriores reutilizan la conexión y las llamadas simultáneas esperan el mismo resultado. Si falla la apertura, la siguiente solicitud puede reintentar.

La actualización del esquema tiene un punto de entrada en `onUpgrade`. Para una versión futura se añadirán ahí los pasos de migración correspondientes. En la versión 1, una actualización sin migración definida informa un error y conserva los datos existentes.

En Android, `sqflite` comunica Flutter con SQLite. El motor guarda los registros en el archivo local de la aplicación y puede recuperarlos al volver a abrirlo. Las pruebas de escritorio inyectan una fábrica de `sqflite_common_ffi` y crean una base en memoria por caso, de modo que el archivo de la aplicación queda fuera de las pruebas. [Documentación de sqflite_common_ffi](https://pub.dev/packages/sqflite_common_ffi)

### Pruebas ejecutadas y resultados

`test/equipo_test.dart` cubre la conversión en ambas direcciones, el rechazo de tipos o estados incompatibles y la copia de equipos. `test/database_helper_test.dart` cubre la creación del esquema y su versión, la apertura compartida, los identificadores automáticos, los campos obligatorios, el código único, los estados y la descripción opcional.

| Comprobación | Resultado |
| --- | --- |
| `flutter pub get` y `flutter pub get --offline` | La primera ejecución encontró un error de conexión con `pub.dev`. El intento sin conexión confirmó que `sqflite_common_ffi` no estaba en la caché. |
| `flutter analyze` y `flutter test` | La resolución de dependencias impidió completar las ejecuciones con la configuración final. |
| Análisis parcial con `flutter analyze --no-pub` | Sin incidencias para `lib/`, las pruebas del modelo y las pruebas de bienvenida, en una copia temporal con las dependencias disponibles. |
| `flutter test --no-pub test/equipo_test.dart test/widget_test.dart` | Seis pruebas aprobadas en la copia temporal. Cuatro del modelo y dos de la bienvenida. |
| Esquema SQL con SQLite 3.40.1 | Verificación directa en memoria con el motor de SQLite disponible en Python. Confirmó el autoincremento, los campos obligatorios, el código único, el valor por defecto, los estados admitidos y la descripción opcional. |

### Problemas encontrados y soluciones

- El SDK instalado requería acceso de escritura a su bloqueo de caché y el analizador necesitaba crear un directorio de estado. Las comprobaciones se realizaron con un SDK temporal de la misma versión y rutas de estado temporales para los procesos.
- La descarga de `sqflite_common_ffi` quedó bloqueada por la conexión. La comprobación directa del SQL permitió verificar el esquema. Quedan pendientes la actualización de `pubspec.lock` y la ejecución de la suite FFI con el paquete disponible.
- Las comprobaciones se realizaron en Windows. La aplicación no se ejecutó en Android.

### Corrección y validación final de la Etapa 2

Se revisaron `pubspec.yaml`, `pubspec.lock`, `.dart_tool/package_config.json`, el modelo `Equipo`, `DatabaseHelper` y ambas suites. `sqflite` 2.4.6 está resuelto para la aplicación Android. `sqflite_common_ffi` está declarado como dependencia de desarrollo, pero su resolución sigue pendiente en el archivo de bloqueo y en la configuración generada de paquetes.

| Diagnóstico de la dependencia | Resultado |
| --- | --- |
| DNS de `pub.dev` | Windows obtuvo registros A y AAAA. |
| HTTPS desde la terminal | `curl` resolvió el host e intentó conectarse al puerto 443. La conexión TCP fue denegada. Una prueba con `TcpClient` devolvió `WSAEACCES` (10013) también para `storage.googleapis.com` y `github.com`. |
| TLS y proxy | El bloqueo se produjo antes del intercambio TLS, por lo que la prueba no alcanzó la validación del certificado. WinHTTP indicó acceso directo y la configuración consultada de Windows no mostró proxy ni PAC. Tampoco se detectaron variables de entorno de proxy. |
| Caché local de Pub | No se encontraron `sqflite_common_ffi` ni `sqlite3` en la caché consultada. |

El resultado es consistente con la restricción de conexiones salientes del entorno de ejecución de Codex. Descargar la dependencia desde esta terminal requiere acceso TCP saliente por el puerto 443 al registro oficial y a los servidores de descarga que indique. La sesión no puede solicitar una excepción de red para comandos. Se utilizaron Flutter 3.50.1 y Dart 3.14.0 en una copia temporal con su caché, sin alterar la configuración de red o de certificados.

Se reforzó la prueba de `AUTOINCREMENT`. Después de eliminar el registro con el mayor identificador, la prueba comprueba que la siguiente inserción recibe un valor superior. La suite FFI conserva `sqfliteFfiInit()`, inyecta `databaseFactoryFfi`, abre una base en memoria para cada caso y registra `db.close` con `addTearDown`.

La comprobación directa en una base en memoria con SQLite 3.40.1 aprobó la creación de `equipos`, la asignación y no reutilización de identificadores, y el rechazo de códigos duplicados. Confirmó `NOT NULL` y el rechazo de cadenas en blanco para código, nombre, categoría y ubicación. También confirmó los tres estados permitidos, `Disponible` por defecto, el rechazo de estados inválidos o nulos y la aceptación de una descripción nula o vacía. Esta comprobación ejecutó el SQL extraído de `DatabaseHelper` y cerró su conexión al finalizar.

| Verificación final en Windows | Resultado |
| --- | --- |
| `flutter pub get` | Código de salida 69. Error de socket al resolver `sqflite_common_ffi` desde `https://pub.dev`. |
| `flutter pub get --offline` | Código de salida 69. Pub confirmó que la dependencia faltaba en caché. |
| `flutter analyze` | Código de salida 69. Se detuvo durante la resolución de dependencias. |
| `flutter test` | Código de salida 69. Se detuvo durante la resolución de dependencias antes de cargar las pruebas. |
| Análisis parcial | `flutter analyze --no-pub lib test/equipo_test.dart test/widget_test.dart` terminó sin incidencias en una copia temporal con las dependencias disponibles. |
| Pruebas parciales | `flutter test --no-pub test/equipo_test.dart test/widget_test.dart` aprobó seis casos en la misma copia temporal. |

Los cuatro casos aprobados del modelo verificaron `toMap()` sin ID para un equipo nuevo, `fromMap()` con ID y descripción nula, el rechazo de datos incompatibles y `copyWith()` con conservación del ID y limpieza de la descripción. Los dos casos de interfaz verificaron la pantalla de bienvenida y el acceso al botón en una pantalla compacta.

**Estado final.** El modelo, el esquema de versión 1 y la apertura de `DatabaseHelper` constituyen la base para las operaciones de alta, consulta, actualización y eliminación. La validación integral sigue pendiente. Falta resolver `sqflite_common_ffi`, regenerar `pubspec.lock` y `.dart_tool/package_config.json`, y repetir el análisis completo y las nueve pruebas FFI. Estas pruebas cubren la creación y versión de la tabla, el autoincremento, la conversión fila-modelo, la apertura compartida, los cuatro campos obligatorios, la unicidad del código y la validación y el valor por defecto del estado. La verificación SQL directa no acredita la apertura compartida ni el ciclo de vida de la conexión a través de FFI.

## Etapa 3: Implementación de las operaciones CRUD

### Objetivo

Implementar la creación, consulta, actualización y eliminación de equipos en el archivo local `labcontrol.db`. Las operaciones residen en `DatabaseHelper` y reutilizan la tabla `equipos` del esquema de versión 1 y las conversiones del modelo `Equipo`.

### Métodos y consultas SQLite

| Método asíncrono | SQL equivalente | Resultado |
| --- | --- | --- |
| `insertarEquipo(Equipo equipo)` | `INSERT OR ABORT INTO equipos (codigo, nombre, categoria, estado, ubicacion, descripcion) VALUES (?, ?, ?, ?, ?, ?)` | Devuelve el ID autoincremental asignado por SQLite. |
| `obtenerEquipos()` | `SELECT * FROM equipos ORDER BY id ASC` | Devuelve una lista de objetos `Equipo` ordenada por ID. Si la tabla está vacía, devuelve una lista vacía. |
| `obtenerEquipoPorId(int id)` | `SELECT * FROM equipos WHERE id = ?` | Devuelve el `Equipo` correspondiente o `null` si el ID no existe. |
| `actualizarEquipo(Equipo equipo)` | `UPDATE OR ABORT equipos SET codigo = ?, nombre = ?, categoria = ?, estado = ?, ubicacion = ?, descripcion = ? WHERE id = ?` | Devuelve la cantidad de filas afectadas. Conserva el ID original y devuelve cero si el registro no existe. |
| `eliminarEquipo(int id)` | `DELETE FROM equipos WHERE id = ?` | Devuelve la cantidad de filas eliminadas. Devuelve cero si el registro no existe. |

Las escrituras convierten el equipo mediante `toMap()` y retiran la clave `id` del conjunto de valores. En el alta, esta exclusión permite que SQLite asigne el identificador. En la actualización, el ID identifica la fila mediante `whereArgs` y queda fuera de las columnas que se modifican. La consulta individual y la eliminación también enlazan el ID mediante `whereArgs`. Las lecturas convierten cada fila con `Equipo.fromMap()`.

### Validaciones y manejo de excepciones

SQLite aplica `UNIQUE` al código. Las restricciones `NOT NULL` y `CHECK` protegen el código, nombre, categoría y ubicación y rechazan valores vacíos o compuestos únicamente por separadores ASCII comunes. El estado admite `Disponible`, `Prestado` y `Mantenimiento`. La descripción admite `NULL` y se puede limpiar al actualizar.

El alta y la actualización usan `ConflictAlgorithm.abort`. Ante un código duplicado u otra infracción de restricciones, SQLite cancela la sentencia y `sqflite` propaga una `DatabaseException`. El código duplicado se puede identificar con `isUniqueConstraintError('equipos.codigo')`. Una actualización de un equipo con ID nulo produce `ArgumentError` antes de abrir la base de datos.

### Pruebas automatizadas

`test/equipos_crud_test.dart` emplea `sqflite_common_ffi`. Los casos de CRUD usan bases aisladas en memoria. El caso de persistencia usa un archivo en un directorio temporal, cierra la conexión, abre el mismo archivo desde una nueva instancia de `DatabaseHelper` y verifica que se conservaron el alta, la actualización y la eliminación. La prueba cierra la segunda conexión y limpia el directorio temporal.

La suite cubre la generación de IDs, el listado vacío y ordenado, la consulta por ID, la actualización de todos los campos editables y del estado por separado, y la eliminación selectiva. También cubre IDs inexistentes, la actualización sin ID y el rechazo de códigos duplicados, estados inválidos y campos obligatorios en blanco. Los casos de errores comprueban que los registros almacenados conservan sus valores.

| Comando | Resultado en Windows |
| --- | --- |
| `flutter pub get` | Dependencias resueltas correctamente. `pubspec.lock` conservó su contenido. |
| `flutter analyze` | Análisis estático completado sin incidencias. |
| `flutter test` | 28 pruebas aprobadas, 15 de las etapas anteriores y 13 nuevas de CRUD y persistencia. |

### Problemas encontrados y soluciones aplicadas

El SDK instalado requería acceso de escritura al archivo de bloqueo de la caché, fuera de los permisos de la sesión. La verificación se completó con copias temporales del mismo SDK y de la caché de Pub en un directorio con permisos de escritura. Las pruebas FFI utilizaron exclusivamente bases de datos de prueba.

## Etapa 4 — Implementación de la interfaz gráfica y conexión con SQLite

### Objetivo

Permitir que el usuario consulte y administre el inventario de equipos desde la interfaz móvil de LabControl. Las pantallas consumen las operaciones de `DatabaseHelper` y conservan el modelo `Equipo` y el esquema SQLite de versión 1.

### Diseño visual

El tema centraliza los estilos de Material Design 3 para encabezados, botones, campos y tarjetas. Los márgenes, el desplazamiento y los límites de ancho permiten usar las pantallas en distintos tamaños. Los estados incluyen una etiqueta y un icono para que se distingan con independencia del color. Las acciones de eliminación incluyen texto o una descripción accesible y se resaltan con el color de error del tema.

| Color | Código | Aplicación |
| --- | --- | --- |
| Celeste principal | `#00AEEF` | Encabezado de inicio, barras superiores y acciones principales. |
| Blanco | `#FFFFFF` | Tarjetas y superficies de campos. |
| Celeste suave | `#E6F7FF` | Tarjeta de bienvenida, fondos de iconos e indicador de disponibilidad. |
| Azul oscuro | `#173E58` | Textos, iconos principales y bordes de campos enfocados. |
| Gris claro | `#F5F7FA` | Fondo de las pantallas y superficies secundarias. |

### Pantallas y navegación

| Pantalla | Comportamiento |
| --- | --- |
| Inicio | Presenta LabControl, el mensaje de bienvenida, el total y los conteos por estado. **Explorar inventario** abre el listado. El resumen se vuelve a consultar al regresar. |
| Inventario | Presenta tarjetas con código, nombre, categoría, ubicación y estado. La búsqueda compara código y nombre sin distinguir mayúsculas y se combina con el filtro por estado. **Registrar** abre el formulario. La tarjeta permite consultar, editar o solicitar la eliminación. |
| Registrar equipo | Presenta los campos en blanco y el estado inicial **Disponible**. **Guardar equipo** valida los datos y registra el equipo. |
| Editar equipo | Usa el mismo formulario con los datos precargados. **Actualizar equipo** conserva el ID y guarda los cambios en la fila original. |
| Detalle del equipo | Consulta la fila por ID y muestra la descripción y los demás datos en tarjetas. Permite editar o eliminar. Si la fila ya no existe, muestra un mensaje con una opción para volver al inventario. |

El inventario vuelve a consultar SQLite cuando se cierra el formulario o el detalle. Al editar desde el detalle, la aplicación vuelve a esa misma pantalla y carga los datos actualizados. El diálogo compartido de eliminación solicita confirmación y la aplicación comprueba las filas afectadas. Después de eliminar desde el detalle, la ruta se cierra y el inventario se actualiza.

### Componentes reutilizables e integración con SQLite

- `WelcomeCard` presenta la bienvenida y recibe la acción de navegación. `SummaryCard` calcula los totales a partir de los equipos recuperados.
- `EquipmentCard` reúne los datos y las acciones del listado. `EquipmentIcon` representa la categoría y `StatusBadge` muestra el estado en el listado y en el detalle.
- `EmptyState` presenta estados vacíos, errores y acciones de reintento. `confirmarEliminacion` centraliza el diálogo y la baja desde el listado y el detalle.
- `EquipmentFormScreen` implementa el alta y la edición con un `Form`, una `GlobalKey<FormState>`, campos de texto, selectores y controladores que se liberan al cerrar la pantalla.

`LabControlApp` usa `DatabaseHelper.instance` en Android y admite la inyección de un helper para pruebas. Inicio e inventario consultan `obtenerEquipos`. El detalle llama a `obtenerEquipoPorId`. El formulario llama a `insertarEquipo` o `actualizarEquipo` según el modo, y el diálogo confirmado llama a `eliminarEquipo`. Los widgets filtran y presentan los objetos recuperados. La persistencia y las restricciones se resuelven en SQLite.

### Validaciones y manejo de errores

El formulario exige código, nombre, categoría, ubicación y un estado válido. Los campos obligatorios se validan después de retirar espacios iniciales y finales. La descripción vacía se guarda como `NULL`. Al editar, una categoría histórica que no está entre las sugeridas sigue disponible. La restricción `UNIQUE` detecta códigos duplicados en altas y ediciones y el formulario muestra el mensaje junto al campo correspondiente.

Las consultas muestran un indicador durante la carga y permiten reintentar si fallan. El formulario y el diálogo bloquean las acciones repetidas mientras una escritura está en curso. Las operaciones exitosas muestran un `SnackBar`. Los errores de escritura mantienen la pantalla o el diálogo disponible para corregir o reintentar. Las operaciones asíncronas comprueban que la pantalla siga montada antes de cambiar el estado o navegar.

### Pruebas automatizadas

Las pruebas de widgets inyectan un `DatabaseHelper` conectado a SQLite en memoria mediante `sqflite_common_ffi`. Verifican el resumen, la pantalla compacta, la navegación, el listado y su estado vacío, la búsqueda, los filtros, la validación, el alta, la edición con conservación del ID, el detalle de un equipo inexistente, la baja confirmada, la cancelación y la recuperación tras errores.

| Comando | Resultado en Windows |
| --- | --- |
| `flutter pub get` | Dependencias resueltas correctamente. El contenido de `pubspec.lock` se conservó. |
| `flutter analyze` | Análisis estático completado sin incidencias. |
| `flutter test` | 43 pruebas aprobadas. Se conservaron las 28 pruebas anteriores, se adaptaron las dos de bienvenida al botón habilitado y se añadieron 15 casos de interfaz. |
| `flutter build apk --debug` | Compilación interrumpida durante la descarga de `android-arm-profile/windows-x64.zip` desde `storage.googleapis.com`. Windows devolvió el error de socket 10057. |

### Problemas encontrados y soluciones

- Las pruebas iniciales bloqueaban la carga cuando la conexión SQLite se abría fuera de la zona asíncrona de la prueba de widgets. Cada prueba abre y cierra su propia conexión dentro de esa zona y usa la fábrica FFI sin aislamiento adicional.
- La primera implementación de recarga devolvía un `Future` desde la función que recibe `setState`. Las consultas se iniciaron antes de llamar a `setState`, que ahora solo asigna el resultado pendiente para que `FutureBuilder` actualice la vista.
- Las verificaciones de Flutter usaron la copia temporal del SDK y la caché de Pub por el bloqueo de escritura del SDK instalado. El artefacto Android requerido por el motor estaba ausente de ambas cachés. La generación del APK y la verificación en un teléfono Android quedan pendientes.

El 24 de noviembre de 2026 se repitió `flutter build apk --debug`. La descarga volvió a fallar con el error de socket 10057 y una comprobación HTTPS independiente tampoco pudo establecer la conexión con `storage.googleapis.com:443`. El servidor ADB local respondió con una lista vacía de dispositivos.

### Capturas para evidenciar el desarrollo

| Evidencia | Pantalla o resultado que se debe capturar |
| --- | --- |
| Inicio | Identidad de LabControl y resumen de equipos por estado. |
| Inventario | Listado con equipos reales y un filtro aplicado. |
| Alta | Formulario de registro y confirmación visible al regresar al inventario. |
| Detalle y edición | Datos del equipo, formulario precargado y detalle actualizado. |
| Baja | Diálogo de confirmación y listado tras eliminar el equipo. |
| Verificación | Salida final del análisis, de las pruebas y de la compilación de Android cuando se complete. |
