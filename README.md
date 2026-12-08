# Placa-App 🚗🔎

App Flutter (MVP) para **consultar un vehículo por su placa**: escribes o
escaneas la matrícula y la app muestra la ficha del vehículo, los datos del
conductor, el estado de vigencia de su brevete y sus deudas pendientes.

> ⚠️ **Los datos son simulados** (mock local). No se conecta a RUAT, SEGIP ni a
> ninguna base oficial: esa información no es de acceso público y su uso
> requeriría convenios institucionales. La arquitectura está preparada para
> conectar una API real el día que exista.

---

## ✨ Funcionalidades

- **Escaneo por cámara** con OCR on-device (Google ML Kit) que lee la placa de la foto.
- **Entrada manual** por placa / póliza / placa anterior / copo.
- **Resultado completo**: vehículo, conductor, estado del brevete
  (vigente / por vencer / vencido) y **deudas pendientes** con total.
- **Flash** y **Galería** en el escáner (la galería también pasa por OCR).
- Manejo de errores: permiso de cámara, placa no reconocida y placa no registrada.
- Tema oscuro azulado y animaciones fluidas.

## 🧱 Stack

- **Flutter 3.47.5 / Dart 3.13.4** (Material 3).
- **camera** — previsualización y captura.
- **google_mlkit_text_recognition** — OCR on-device (script Latin).
- **image_picker** — elegir foto de la galería.
- Arquitectura por capas: `data` (modelos, repositorios y servicios) y
  `presentation` (pantallas y widgets).

## ✅ Requisitos

- Flutter 3.47.5 (stable) / Dart 3.13.4 — comprobar con `flutter --version`.
- Para cámara y OCR: **dispositivo o emulador Android**.
  ML Kit **no** corre en Windows/escritorio ni en web.
- Android SDK configurado.

## 🚀 Puesta en marcha

```bash
git clone https://github.com/MoDz7Dev/Placa-App.git
cd Placa_App            # carpeta que contiene pubspec.yaml
flutter pub get         # obligatorio la primera vez
flutter run             # en un dispositivo/emulador Android
```

> El primer build de Android descarga las dependencias nativas de ML Kit
> (el APK crece unos MB) y puede tardar más de lo normal.

## 🧭 Flujo de la app

`HomeScreen` (onboarding) → `OptionsScreen`:

- **ESCANEAR PLACA** → `ScanScreen` (cámara + OCR) → `CarInfoScreen`
- **BUSCAR POR INFORMACIÓN** → `PlateEntryScreen` (manual) → `CarInfoScreen`

## 🔑 Datos de prueba

Los datos viven en **`assets/data/vehiculos.json`** (editables sin recompilar) y
los carga `VehiculoRepositoryMock`. Trae 3 vehículos; búscalos por su placa
(o por póliza / placa anterior / copo):

| Placa    | Conductor            | Brevete            | Deudas              |
|----------|----------------------|--------------------|---------------------|
| `ABC123` | Juan Pérez Mamani    | 🔴 Vencido         | Bs 595.50 (3)       |
| `XYZ456` | María Gómez Rojas    | 🟢 Vigente         | Sin deudas          |
| `JKL789` | Carlos Quispe Flores | 🟡 Por vencer      | Sin pendientes      |

**Para probar el OCR real:** apunta la cámara (o elige desde **Galería**) a una
**foto nítida con el texto `ABC123`** — una captura de pantalla sirve. El OCR
leerá la placa y mostrará el resultado completo. Cualquier otra placa real
mostrará *"Placa detectada: … no figura en la base de prueba"*.

## 🗂️ Estructura del proyecto

```
lib/
  main.dart
  config/theme/app_theme.dart
  data/
    models/consulta_vehiculo.dart      # Vehiculo, Conductor, Brevete, Deuda
    repositories/
      vehiculo_repository.dart         # contrato (interfaz)
      vehiculo_repository_mock.dart    # implementación mock
    services/plate_ocr_service.dart    # OCR con ML Kit
  presentation/
    screens/  home, botones, scan, placa_entry, car_info
    widgets/  botones, tarjetas, carrusel, etc.
```

## 🧪 Calidad

- `flutter analyze` sin issues.
- Unit tests de **modelos** (`Brevete`, `ConsultaVehiculo`) y del **parser de
  placa** (`PlateParser`) en `test/`. Ejecutar con `flutter test`.

## 🗺️ Roadmap / ideas

- Conectar una API real (si algún día hay convenio con RUAT/SEGIP).
- Historial de consultas guardadas.
- Compartir / exportar el resultado.
- Tests automáticos y CI.

## 🎬 Guion sugerido para el video demo (60–90 s)

1. Abre la app → onboarding → **Comenzar**.
2. **ESCANEAR PLACA** → muestra la cámara (menciona: OCR on-device).
3. Apunta a una foto/texto **`ABC123`** → pulsa **capturar** → se ven los 3
   pasos (analizando imagen · leyendo placa · consultando información) →
   **pantalla de resultado**: vehículo, conductor, **brevete VENCIDO** y
   **deudas** con total.
4. Vuelve → **BUSCAR POR INFORMACIÓN** → escribe `XYZ456` → **Buscar** →
   resultado con brevete **VIGENTE** y **sin deudas**.
5. Cierra aclarando: datos **simulados**, OCR **on-device** y arquitectura
   lista para una API real.

## 🧷 Checklist de pruebas en celular

- [ ] Permite el permiso de cámara y muestra la vista previa.
- [ ] **Flash** enciende/apaga (si el equipo lo soporta).
- [ ] Captura con la placa `ABC123` a la vista → aparece el resultado completo.
- [ ] **Galería** → elegir una foto con `ABC123` → mismo resultado.
- [ ] Captura de una placa que no esté en el mock → mensaje "no figura".
- [ ] Rotar/volver atrás desde el resultado reinicia el escáner sin colgarse.
- [ ] Sin crashes al cambiar de app y volver (reanuda la cámara).

## 🌿 Git (resumen)

- Ramas `feature/...` → merge a `develop` (no directo a `main`).
- `pubspec.lock` **sí** se versiona; `.dart_tool/`, `build/` **no**.
- Antes de commitear: `flutter analyze` limpio.

## 📚 Recursos

- Flutter: <https://docs.flutter.dev>
- ML Kit Text Recognition: <https://pub.dev/packages/google_mlkit_text_recognition>
- image_picker: <https://pub.dev/packages/image_picker>

