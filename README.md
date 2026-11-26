# LabControl

Aplicación móvil de Tecsup para gestionar equipos de laboratorio. Permite consultar el inventario, buscar por nombre o código, filtrar por estado y administrar cada equipo desde Android.

## Tecnologías

- Flutter 3.50.1 y Dart 3.14.0, versiones verificadas en el proyecto.
- Material Design 3 para la interfaz.
- SQLite mediante `sqflite` 2.4.6 en Android. Las pruebas usan `flutter_test` y `sqflite_common_ffi` 2.4.7 con bases aisladas.

## Requisitos para Android

- Git y Flutter en el `PATH`. Dart viene incluido en Flutter.
- Android Studio con el SDK de Android. Con la versión de Flutter indicada, el proyecto usa Android SDK API 36 y NDK `28.2.13676358`. Instala también Android SDK Build-Tools, Command-line Tools y Platform-Tools desde el SDK Manager.
- Un JDK compatible con Android Gradle Plugin 9.3.1 y Gradle 9.5.0. La configuración se ha revisado con Java 21. El proyecto incluye el Gradle Wrapper.
- Un emulador Android iniciado o un teléfono conectado con un cable de datos. En el teléfono, activa la depuración USB y acepta la autorización de la computadora.
- Conexión a Internet y espacio libre para las descargas iniciales y los archivos que genera la compilación.

Comprueba el entorno y acepta las licencias de Android cuando Flutter lo solicite.

```bash
flutter doctor -v
flutter doctor --android-licenses
```

## Clonar y ejecutar

Una vez publicado el repositorio en GitHub, clónalo con los comandos siguientes. Si es privado, inicia sesión con una cuenta que tenga acceso.

```bash
git clone https://github.com/SHEILA-DIAZ/LabControl-Flutter.git
cd LabControl-Flutter
flutter pub get
flutter analyze
flutter test
flutter devices
flutter run
```

Ejecuta los comandos desde la carpeta que contiene `pubspec.yaml`. Usa un teléfono o emulador Android para la presentación. Flutter Web queda fuera de este flujo. Si hay varios dispositivos, selecciona el Android con `flutter run -d ID_DEL_DISPOSITIVO`, usando el ID mostrado por `flutter devices`. Cuando detecte el dispositivo autorizado, `flutter run` instalará e iniciará la app automáticamente. Flutter genera `android/local.properties` con las rutas del SDK de cada computadora.

## Operaciones del inventario

| Operación | Cómo usarla |
| --- | --- |
| Crear | En **Inventario**, pulsa **Registrar**, completa el formulario y guarda. El código debe ser único. |
| Consultar | Busca por código o nombre, usa el filtro de estado o abre **Ver detalles** desde una tarjeta. |
| Actualizar | Pulsa **Editar** en el inventario o en el detalle, realiza los cambios y selecciona **Actualizar equipo**. |
| Eliminar | Pulsa **Eliminar** en el inventario o en el detalle y confirma la baja en el diálogo. |

## Almacenamiento local

`DatabaseHelper` abre `labcontrol.db` en el directorio privado de bases de datos de la aplicación en Android, obtenido con `getDatabasesPath()`. SQLite crea la tabla `equipos` la primera vez que se abre la base. Los registros se conservan al cerrar y volver a abrir LabControl.

**Cada instalación tiene su propia base SQLite.** GitHub comparte el código y la configuración del proyecto. Los registros de una instalación permanecen en ese dispositivo.

Consulta el [informe técnico](docs/INFORME_LABCONTROL.md) para ver la arquitectura, las validaciones y los resultados de las pruebas.
