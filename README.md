# LabControl

Aplicación móvil de Tecsup para gestionar equipos de laboratorio. Permite consultar el inventario, buscar por nombre o código, filtrar por estado y administrar equipos, préstamos y mantenimiento desde Android.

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
```

Desde la carpeta que contiene `pubspec.yaml`, inicia la API y deja la terminal abierta.

```bash
dart run server/main.dart
```

En otra terminal, conecta un teléfono con depuración USB o inicia un emulador, y ejecuta:

```bash
adb -s ID_DEL_DISPOSITIVO reverse tcp:8080 tcp:8080
flutter run -d ID_DEL_DISPOSITIVO
```

Usa el ID devuelto por `flutter devices`. En un emulador también puedes usar `flutter run -d ID_DEL_DISPOSITIVO --dart-define=LABCONTROL_API_URL=http://10.0.2.2:8080/` en lugar de configurar `adb reverse`. Para una API alojada, configura su URL HTTPS con la misma variable.

## Operaciones del inventario

| Operación | Cómo usarla |
| --- | --- |
| Crear | En **Inventario**, pulsa **Registrar**, completa el formulario y guarda. El código debe ser único. |
| Consultar | Busca por código o nombre, usa el filtro de estado o abre **Ver detalles** desde una tarjeta. |
| Actualizar | Pulsa **Editar** en el inventario o en el detalle, realiza los cambios y selecciona **Actualizar equipo**. |
| Eliminar | Pulsa **Eliminar** en el inventario o en el detalle y confirma la baja en el diálogo. |
| Préstamos | Desde el detalle, pulsa **Registrar préstamo** en un equipo disponible y **Registrar devolución** al recibirlo. |
| Mantenimiento | Desde el detalle, pulsa **Enviar a mantenimiento** en un equipo disponible y **Finalizar mantenimiento** cuando vuelva al inventario. |

## API y persistencia

La API escucha en `127.0.0.1:8080` y guarda los equipos en `data/labcontrol.db`. Puedes seleccionar otro puerto y archivo con `dart run server/main.dart 8081 data/otro.db`. Conserva ese archivo para mantener los datos entre reinicios.

| Método | Ruta | Operación |
| --- | --- | --- |
| GET | `/equipos` | Listar equipos |
| POST | `/equipos` | Registrar un equipo |
| GET | `/equipos/{id}` | Consultar un equipo |
| PUT | `/equipos/{id}` | Actualizar la ficha |
| PATCH | `/equipos/{id}` | Cambiar estado con `anterior` y `estado` |
| DELETE | `/equipos/{id}` | Dar de baja un equipo |

Para abrir el inventario SQLite de una instalación anterior en ese mismo dispositivo, ejecuta con `--dart-define=LABCONTROL_API_URL=`. Este modo usa la base privada de Android. La API usa su propio archivo de datos y requiere una importación explícita si se desea trasladar esos registros.
