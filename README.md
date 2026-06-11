# GymTracker — iOS Workout App

> Aplicación nativa para iPhone para registrar entrenamientos, hacer seguimiento de volumen muscular semanal, controlar el peso corporal y mucho más.

Desarrollada en **SwiftUI** con persistencia en **UserDefaults** (sin dependencias externas). Compatible con iOS 17+.

---

## Funcionalidades principales

### Rutinas
- Crea y edita rutinas con ejercicios personalizados
- Asigna **grupo muscular** a cada ejercicio (auto-detección inteligente por nombre)
- Reordena ejercicios arrastrando
- Biblioteca de ejercicios con más de 60 movimientos catalogados por músculo

### Entrenamiento en vivo
- Inicia cualquier rutina y registra series, peso y repeticiones
- **Contador de series por grupo muscular** en tiempo real (espalda ×8, pecho ×6, etc.)
- **Volumen total** de la sesión en kg (peso × reps de todas las series completadas)
- **Temporizador de descanso** con cuenta atrás y chips de 1 → 5 minutos
- La serie completa activa el descanso automáticamente con vibración
- **Superseries**: vincula ejercicios consecutivos con conector visual
- **Récord personal** detectado en el momento (🏆 ¡Nuevo récord personal!)
- Borrador automático: si cierras la app sin guardar, recupera la sesión al volver
- Añade ejercicios durante el entrenamiento desde la biblioteca o con nombre personalizado

### Historial
- Lista de todos los entrenamientos guardados, con búsqueda por rutina o gimnasio
- Vista de calendario mensual con días de entrenamiento marcados
- **Ciclo menstrual**: fases codificadas por color (rojo = regla, verde = semana fuerte, naranja = semana débil)
- Detalle de cada sesión con series, pesos y reps

### Progreso / Volumen semanal
- Navegación semana a semana (ISO 8601)
- **Series directas por grupo muscular** de la semana (Espalda, Pecho, Pierna, Hombro, Bíceps, Tríceps, Glúteos, Gemelo, Core)
- Tarjetas expandibles: pulsa un grupo para ver qué ejercicios hiciste y cuántas series de cada uno
- Escala de color: 🟢 ≥10 series / 🟠 6–9 / 🔴 <6
- **Gráfica de progreso** por ejercicio con detección de PR histórico
- **Registro de peso corporal** con gráfica de evolución y historial

### Gimnasios
- Gestiona múltiples gimnasios
- Filtra historial y estadísticas por instalación
- Selector de gimnasio al empezar cada entrenamiento

### Ajustes
- Descanso predeterminado (1 min → 5 min)
- Exportar todos los datos en JSON
- **Apple Health**: sincronización automática de entrenamientos y peso corporal
- Recordatorio diario configurable

---

## Arquitectura

```
GymTracker/
├── Models.swift              # Tipos de datos: Rutina, EjercicioEntrenamiento, Serie, PesoRegistro…
├── DataStore.swift           # ObservableObject central. Toda la persistencia en UserDefaults.
├── Theme.swift               # Colores adaptativos (dark/light mode) y estilos globales
├── SharedComponents.swift    # Componentes reutilizables: InputRow, Chip, Haptic, etc.
│
├── GymTrackerApp.swift       # Punto de entrada. Navegación por tabs. AjustesView.
├── RutinasView.swift         # Tab "Rutinas" — lista y creación de rutinas
├── DetalleRutinaView.swift   # Ejercicios de una rutina + edición con grupo muscular
│
├── EntrenarView.swift        # Pantalla de entrenamiento en vivo (timer, resumen grupos)
├── EjercicioCard.swift       # Tarjeta de ejercicio: series, badge de grupo, PR detection
├── SerieRow.swift            # Fila de serie individual con checkmark y recordPersonal badge
├── SwipeToDelete.swift       # Componente genérico drag-to-delete para filas de series
├── GymSelectorSheet.swift    # Sheet para elegir gimnasio al iniciar sesión
│
├── EjercicioLibrary.swift    # Biblioteca de 60+ ejercicios + detección automática de grupo
│                             # + EjercicioLibrarySheet con búsqueda y opción personalizada
│
├── HistorialView.swift       # Historial, calendario y seguimiento de ciclo menstrual
├── ProgresoView.swift        # Volumen semanal, gráficas, peso corporal
│
├── NotificationService.swift # UNUserNotificationCenter: timer de descanso + streak reminders
├── HealthKitService.swift    # HKWorkout + HKQuantityType bodyMass → Apple Health
├── OnboardingView.swift      # Onboarding de 3 pantallas (se muestra solo la primera vez)
├── ExportView.swift          # Exporta todos los datos como JSON (ShareSheet)
│
└── GymTracker.entitlements   # HealthKit entitlements
```

### Patrones de diseño

| Patrón | Uso |
|--------|-----|
| `ObservableObject` + `@Published` | `DataStore` — fuente única de verdad |
| `@EnvironmentObject` | Inyección de `DataStore` en todo el árbol de vistas |
| `@AppStorage` | Preferencias del usuario (descanso, fecha última regla, onboarding…) |
| `UserDefaults` + JSON | Persistencia de entrenamientos, rutinas, peso, gimnasios |
| `Codable` con `decodeIfPresent` | Compatibilidad hacia atrás al añadir nuevos campos a modelos |

### Detección automática de grupo muscular

`BibliotecaEjercicios.detectarGrupo()` usa 3 niveles en cascada:
1. **Coincidencia exacta** con la biblioteca de ejercicios
2. **Coincidencia parcial** (el nombre del ejercicio contiene o está contenido en uno de la biblioteca)
3. **Palabras clave** con orden de prioridad (piernas *antes* que tríceps para que "Extensión de cuádriceps" no se clasifique incorrectamente)

---

## Grupos musculares

| Grupo | rawValue (storage) | Display |
|-------|--------------------|---------|
| Espalda | `"Espalda"` | Espalda |
| Pierna | `"Piernas"` | Pierna |
| Pecho | `"Pecho"` | Pecho |
| Hombro | `"Hombros"` | Hombro |
| Tríceps | `"Tríceps"` | Tríceps |
| Bíceps | `"Bíceps"` | Bíceps |
| Core | `"Core"` | Core |
| Glúteos | `"Glúteos"` | Glúteos |
| Gemelo | `"Gemelo"` | Gemelo |

> Los rawValues de Piernas/Hombros se mantienen por compatibilidad con datos ya guardados en UserDefaults. La UI usa siempre `displayNombre`.

---

## Requisitos

- **Xcode 15+**
- **iOS 17+**
- HealthKit capability activada en Signing & Capabilities (necesaria para sincronizar con Apple Health)

## Cómo compilar

1. Clona el repositorio
2. Abre `GymTracker.xcodeproj` en Xcode
3. Selecciona tu iPhone como destino (o un simulador)
4. En *Signing & Capabilities*, añade el capability **HealthKit** con tu cuenta de desarrollador
5. `Cmd+R` para compilar y ejecutar

---

## Distribuir a amigos (sin App Store)

Para instalar en iPhones de otras personas sin publicar en la App Store, las opciones son:

- **TestFlight** (recomendado): sube la app a App Store Connect → crea un grupo de prueba → tus amigos reciben un enlace y la instalan desde TestFlight. Requiere Apple Developer Program (99 €/año).
- **AltStore / Sideloadly**: instala el `.ipa` directamente mediante cable USB sin cuenta de pago. La app expira cada 7 días con cuenta gratuita.
- **Cuenta de Desarrollador Enterprise**: para organizaciones, permite distribución directa sin App Store.

---

## Licencia

Proyecto personal. Uso libre.
