# PetAdopt 🐾

Plataforma de adopción de mascotas que conecta **rescatistas** (publican mascotas y gestionan solicitudes) con **adoptantes** (exploran el catálogo y solicitan adopciones).

- SwiftUI + arquitectura **MVVM** (`ObservableObject`, `@Published`, `@StateObject`, `@EnvironmentObject`)
- **Firebase Auth** (correo/contraseña) y **Cloud Firestore** en tiempo real (`addSnapshotListener`) con `async/await`
- Entorno: macOS Monterey, **Xcode 14.2**, iOS 16.2+

## Funcionalidades por rol

| Funcionalidad | Rescatista | Adoptante |
|---|:-:|:-:|
| Registro e inicio de sesión con rol, recuperación de contraseña | ✅ | ✅ |
| Catálogo en grid con filtro por tipo (Picker) y búsqueda | ✅ | ✅ |
| Detalle de mascota en tiempo real | ✅ | ✅ |
| Publicar, editar y eliminar mascotas con foto (Gestión) | ✅ | — |
| Marcar mascota como adoptada / disponible | ✅ | — |
| Ver interesados y aprobar / rechazar solicitudes | ✅ | — |
| Enviar solicitud de adopción con formulario de evaluación | — | ✅ |
| Ver estado de sus solicitudes y cancelarlas si están pendientes | — | ✅ |
| Editar perfil (nombre, teléfono, dirección) | ✅ | ✅ |

## Arquitectura

```
View (SwiftUI)  ──acciones──▶  ViewModel (ObservableObject)  ──▶  Service  ──▶  Firebase
      ▲                               │ @Published                    │
      └──────── se redibuja ◀─────────┘ ◀──── snapshot listener ◀─────┘
```

- **Views**: solo presentan datos y envían acciones; no conocen Firebase.
- **ViewModels**: estado de pantalla (`@Published`), validaciones, estados de carga (`isLoading`) y alertas (`AlertItem`).
- **Services**: única capa que habla con Firebase (`AuthService`, `UserService`, `PetService`, `AdoptionRequestService`).
- **SessionViewModel**: estado global inyectado con `@EnvironmentObject`; escucha la sesión de Auth y el perfil del usuario para decidir qué pantalla mostrar (Splash → Login → MainTabView).

```
PetAdopt/
├── PetAdoptApp.swift           Punto de entrada, FirebaseApp.configure()
├── ContentView.swift           Vista raíz según el estado de la sesión
├── Models/                     AppUser, Pet, AdoptionRequest (+ enums)
├── Services/                   AuthService, UserService, PetService, AdoptionRequestService
├── ViewModels/                 Session, Login, Register, Home, PetDetail, PetForm,
│                               Management, AdoptionForm, Requests, RequestDetail, Profile
├── Views/
│   ├── Auth/                   SplashView, LoginView, RegisterView
│   ├── Main/                   MainTabView (pestañas según el rol)
│   ├── Home/                   HomeView (grid), PetCardView
│   ├── Pets/                   PetDetailView, PetFormView, ManagementView
│   ├── Requests/               AdoptionFormView, RequestsView, RequestDetailView, RequestCardView
│   ├── Profile/                ProfileView
│   └── Components/             FormTextField, PrimaryButton, PetImageView, StatusBadge, ...
└── Utils/                      Theme, Validator, ErrorMapper, AlertItem, ImageProcessor, SampleData
firestore.rules                 Reglas de seguridad de Firestore
```

## Modelo de datos (Firestore)

| Colección | Campos principales | Relaciones |
|---|---|---|
| `users/{uid}` | name, email, phone, address, role (`rescuer` / `adopter`), createdAt (Timestamp) | id = UID de Firebase Auth |
| `pets/{petId}` | name, type (`dog`/`cat`/`bird`/`other`), breed, sex, size, ageInMonths (Int), story, isVaccinated, isSterilized, photoBase64, status (`available`/`adopted`), createdAt | `rescuerId` → users, `rescuerName` (copia), `applicants` [IDs de adoptantes], `adoptedBy` → users |
| `adoptionRequests/{id}` | firstName, lastName, address, phone, housingType, hasOtherPets, experience, reason, status (`pending`/`approved`/`rejected`), createdAt, updatedAt | `petId` → pets, `adopterId` / `rescuerId` → users; petName, petType y petPhotoBase64 (copias) |

Los enums de Swift (`UserRole`, `PetType`, `PetStatus`, `RequestStatus`, …) se guardan como `String` (rawValue) y las fechas como `Timestamp`.

## Flujos principales

1. **Registro**: valida campos → crea la cuenta en Auth → crea `users/{uid}` con el rol. Si falla el perfil, se elimina la cuenta para no dejar usuarios sin perfil.
2. **Publicar mascota**: el rescatista llena el formulario → la foto se comprime → se crea `pets/{id}` con `status = available` → aparece al instante en el catálogo de todos (listener).
3. **Solicitar adopción**: el adoptante llena el formulario → *batch*: crea la solicitud `pending` + agrega su ID a `pets.applicants` (`arrayUnion`).
4. **Aprobar**: *batch*: solicitud → `approved`; mascota → `adopted` + `adoptedBy`; las demás solicitudes pendientes de esa mascota → `rejected`. La mascota sale del catálogo.
5. **Cancelar solicitud**: *batch*: borra la solicitud + quita el ID de `applicants` (`arrayRemove`).
6. **Eliminar mascota**: *batch*: borra la mascota y todas sus solicitudes.

## Decisiones técnicas

- **Tiempo real**: todas las listas usan `addSnapshotListener`; los listeners se eliminan en `deinit` y antes de cerrar sesión.
- **Operaciones atómicas** con `WriteBatch` cuando se modifican varios documentos.
- **Seguridad en el servidor**: `firestore.rules` valida el rol (solo rescatistas publican; solo adoptantes solicitan; solo el dueño aprueba).
- **Sin índices compuestos**: las consultas usan solo filtros de igualdad y el orden se aplica en el cliente.
- **Fotos en Base64** (JPEG 600 px, calidad 0.5, ~40–80 KB) dentro del documento, porque Firebase Storage exige el plan Blaze. La compresión se hace en segundo plano (`Task.detached`).
- **Datos desnormalizados** (`rescuerName`, `petName`, foto en la solicitud) para mostrar listas sin consultas extra. Al cambiar el nombre en el perfil, `rescuerName` se actualiza en las mascotas del rescatista.
- **Errores en español**: `ErrorMapper` traduce los códigos de Firebase Auth y Firestore.
- **Firebase 10.24.0 y nanopb 2.30909** fijados por compatibilidad con Xcode 14.2.

## Configuración de Firebase (una sola vez)

1. En [console.firebase.google.com](https://console.firebase.google.com), crea el proyecto y registra una **app iOS** con el bundle ID `LennyServino.PetAdopt`.
2. Descarga **`GoogleService-Info.plist`** y cópialo en `PetAdopt/PetAdopt/` (el proyecto ya lo referencia). Por seguridad, este archivo **no se incluye en el repositorio** (está en `.gitignore`) y se entrega por separado.
3. **Authentication** → Sign-in method → habilita **Correo electrónico/contraseña**.
4. **Firestore Database** → crea la base `(default)` en modo producción.
5. **Firestore → Reglas**: pega el contenido de [`firestore.rules`](firestore.rules) y publica.

## Abrir y ejecutar

1. Abre `PetAdopt.xcodeproj` en Xcode 14.2 y espera a que se descarguen los paquetes.
2. Selecciona un simulador (iPhone 14 Pro) y ejecuta con **⌘R**.
3. Registra un **rescatista** y pulsa *Cargar mascotas de ejemplo* en el Inicio, o publica desde *Gestión*.
4. Registra uno o más **adoptantes** para enviar solicitudes.
