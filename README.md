# Imprenta Fuentes

Aplicación multiplataforma desarrollada en **Flutter** para la gestión operativa interna de **Imprenta Fuentes**. Centraliza la autenticación del personal, la administración de usuarios y permisos por rol, el control de asistencia con soporte sin conexión y el seguimiento de órdenes de trabajo.

---

## Tabla de contenidos

- [Características principales](#características-principales)
- [Stack tecnológico](#stack-tecnológico)
- [Arquitectura del proyecto](#arquitectura-del-proyecto)
- [Estructura de directorios](#estructura-de-directorios)
- [Requisitos previos](#requisitos-previos)
- [Instalación y ejecución](#instalación-y-ejecución)
- [Configuración de Firebase y recursos](#configuración-de-firebase-y-recursos)
- [Plataformas soportadas](#plataformas-soportadas)

---

## Características principales

### 1. Autenticación y control de sesión (`auth`)
- Inicio de sesión y registro de usuarios con integración a **Firebase Auth**.
- Recuperación de contraseña mediante caso de uso dedicado (`SendPasswordResetUseCase`).
- Enrutamiento inicial automático según estado de sesión (`AuthWrapper`) y escucha en tiempo real de cambios de permisos (`auth_listener.dart`).

### 2. Gestión de personal y auditoría (`users` y `profile`)
- Creación, edición, desactivación y eliminación de perfiles de usuario (`UserProfile`).
- Validación de **RUT chileno** (`rut_validator.dart`) y contraseña (`password_validator.dart`).
- Registro de auditoría en **Cloud Firestore** (`AuditFirestoreDatasource`) para trazabilidad de modificaciones y eliminaciones.
- Vista de perfil personal (`MyProfilePage`) y panel de administración (`GestionUsuariosPage`, `AdminProfilePage`).

### 3. Seguridad y permisos por rol (`security`)
- Matriz interactiva de permisos CRUD (`canCreate`, `canRead`, `canUpdate`, `canDelete`) por rol y módulo (`PermissionMatrixTable`).
- Validación de conflictos de seguridad (`hasSecurityConflict`) para restringir el acceso de roles operativos a módulos sensibles (`Gestión de Personal`, `Reportabilidad`, `Administración/Facturas` y `Seguridad y Permisos`).

### 4. Control de asistencia (`attendance`)
- Registro de marcaciones de **entrada** y **salida** (`MarkType.entrada`, `MarkType.salida`).
- Persistencia local mediante `SharedPreferences` y verificación de conectividad (`connectivity_plus`) para soportar marcaciones offline y su posterior sincronización con Firestore.

### 5. Órdenes de trabajo (`work_orders`)
- Creación, listado, detalle y actualización de estado de órdenes de trabajo (`pendiente`, `enProceso`, `detenida`, `finalizada`).
- Gestión de prioridades (`baja`, `media`, `alta`), asignación a trabajador por RUT, fecha de entrega, control de versión e historial de cambios de estado (`WorkOrderHistoryItem`).

---

## Stack tecnológico

| Categoría | Tecnología / Paquete | Versión |
| :--- | :--- | :--- |
| **Framework** | Flutter (Material 3) | Dart SDK `^3.11.1` |
| **Estado** | `provider` | `^6.1.1` |
| **Backend / BaaS** | `firebase_core`, `firebase_auth`, `cloud_firestore` | `^4.8.0` / `6.5.0` / `6.4.0` |
| **Persistencia local** | `shared_preferences` | `^2.5.5` |
| **Conectividad** | `connectivity_plus` | `^6.0.3` |
| **Utilidades** | `intl`, `logger`, `cupertino_icons` | `^0.19.0` / `^2.7.0` / `^1.0.8` |
| **Calidad e íconos** | `flutter_lints`, `flutter_launcher_icons` | `^6.0.0` / `^0.13.1` |

---

## Arquitectura del proyecto

El proyecto sigue una organización **feature-first** inspirada en **Clean Architecture** con patrón **MVVM**:

- **`domain/`**: Entidades de negocio, contratos de repositorios y casos de uso.
- **`data/`**: Modelos/DTOs, datasources remotos (Firestore / Firebase Auth) y locales (`SharedPreferences`), e implementaciones de repositorios.
- **`presentation/`**: Páginas, widgets reutilizables y `ViewModel`s basados en `ChangeNotifier` inyectados mediante `MultiProvider` en `lib/main.dart`.
- **`core/`**: Utilidades transversales (validadores de RUT y contraseña, detección de red y excepciones personalizadas).

---

## Estructura de directorios

```text
Imprenta-Fuentes/
├── assets/
│   └── images/                  # Logotipos e ícono de la aplicación
├── lib/
│   ├── app/                     # Configuración base de la aplicación
│   ├── core/
│   │   ├── errors/              # Excepciones de asistencia y órdenes de trabajo
│   │   ├── network/             # Verificación de conectividad (NetworkInfo)
│   │   └── utils/               # Validadores de RUT y contraseña
│   ├── features/
│   │   ├── attendance/          # Marcación de entrada/salida y sincronización
│   │   ├── auth/                # Login, registro, wrapper y listener de permisos
│   │   ├── profile/             # Perfil del usuario autenticado
│   │   ├── security/            # Matriz de permisos por rol y módulo
│   │   ├── users/               # CRUD de personal y auditoría en Firestore
│   │   └── work_orders/         # Gestión e historial de órdenes de trabajo
│   ├── firebase_options.dart    # Opciones generadas por FlutterFire
│   └── main.dart                # Punto de entrada, DI con MultiProvider y rutas
├── firebase.json                # Configuración de plataformas Firebase
├── analysis_options.yaml        # Reglas de análisis estático (flutter_lints)
└── pubspec.yaml                 # Dependencias y configuración de assets/íconos
```

---

## Requisitos previos

- **Flutter SDK** compatible con Dart `^3.11.1`.
- **Android Studio / Xcode / Visual Studio** (según la plataforma objetivo).
- Acceso al proyecto de **Firebase** (`imprenta-fuentes`) si se requiere regenerar credenciales o modificar reglas/índices.

---

## Instalación y ejecución

1. **Clonar el repositorio:**
   ```bash
   git clone <url-del-repositorio>
   cd Imprenta-Fuentes
   ```

2. **Instalar dependencias:**
   ```bash
   flutter pub get
   ```

3. **Verificar el análisis estático:**
   ```bash
   flutter analyze
   ```

4. **Ejecutar la aplicación:**
   ```bash
   flutter run
   ```
   Para especificar una plataforma concreta (por ejemplo, Windows, Chrome o un dispositivo Android):
   ```bash
   flutter run -d windows
   flutter run -d chrome
   ```

---

## Configuración de Firebase y recursos

- **Firebase:** El proyecto ya incluye `firebase.json` y `lib/firebase_options.dart` configurados para el proyecto `imprenta-fuentes` (Android, iOS, macOS, Web y Windows). En Android requiere el archivo `android/app/google-services.json`.
- **Íconos de la aplicación:** Configurados con `flutter_launcher_icons` en `pubspec.yaml` a partir de `assets/images/ImprentaFuentes_icon.png`. Para regenerarlos:
  ```bash
  dart run flutter_launcher_icons
  ```

---

## Plataformas soportadas

El repositorio cuenta con soporte configurado para:
- **Android**
- **iOS**
- **Web**
- **Windows**
- **macOS**
- **Linux**
