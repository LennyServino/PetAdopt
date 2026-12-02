# PetAdopt 🐾

Plataforma de adopción de mascotas que conecta **rescatistas** (publican mascotas y gestionan solicitudes) con **adoptantes** (exploran y solicitan adopciones).

- SwiftUI + arquitectura **MVVM**
- **Firebase Auth** (correo/contraseña) y **Cloud Firestore** (tiempo real con `addSnapshotListener` y `async/await`)
- Entorno: macOS Monterey, **Xcode 14.2**, iOS 16.2+

## Estructura

```
PetAdopt/
├── PetAdoptApp.swift        Punto de entrada, FirebaseApp.configure()
├── ContentView.swift        Vista raíz
├── Models/                  AppUser, Pet, AdoptionRequest (+ enums)
├── Services/                Acceso a Firebase (Auth / Firestore)
├── ViewModels/              ObservableObject con @Published
├── Views/                   Vistas SwiftUI
└── Utils/                   Theme, Validator
firestore.rules              Reglas de seguridad de Firestore
```

## Modelo de datos (Firestore)

| Colección | Campos principales | Relaciones |
|---|---|---|
| `users/{uid}` | name, email, phone, address, role (`rescuer`/`adopter`), createdAt (Timestamp) | id = UID de Auth |
| `pets/{petId}` | name, type (`dog`/`cat`/`bird`/`other`), breed, sex, size, ageInMonths (Int), story, isVaccinated, isSterilized, photoBase64, status (`available`/`adopted`), createdAt | `rescuerId` → users, `applicants` [IDs de adoptantes], `adoptedBy` → users |
| `adoptionRequests/{id}` | firstName, lastName, address, phone, housingType, hasOtherPets, experience, reason, status (`pending`/`approved`/`rejected`), createdAt, updatedAt | `petId` → pets, `adopterId` / `rescuerId` → users |

## Configuración de Firebase (una sola vez)

1. Entra a [console.firebase.google.com](https://console.firebase.google.com) → **Agregar proyecto** (`PetAdopt`).
2. **Agregar app iOS** con el bundle ID: `LennyServino.PetAdopt`.
3. Descarga **`GoogleService-Info.plist`** y cópialo (desde Finder) dentro de la carpeta `PetAdopt/PetAdopt/`, junto a `ContentView.swift`.
   El proyecto ya tiene la referencia a ese archivo, así que **no** hace falta arrastrarlo a Xcode.
4. **Authentication** → Comenzar → habilitar **Correo electrónico/contraseña**.
5. **Firestore Database** → Crear base de datos (modo producción, región cercana).
6. En **Firestore → Reglas**, pega el contenido de [`firestore.rules`](firestore.rules) y publica.

## Abrir y compilar

1. Abre `PetAdopt.xcodeproj` en Xcode 14.2.
2. Xcode descargará el paquete **firebase-ios-sdk 10.24.0** (fijado a esa versión porque desde la 10.25 Firebase exige Xcode 15.2+).
   Si no lo descarga solo: **File → Packages → Resolve Package Versions**.
3. Selecciona un simulador (iPhone 14) y ejecuta con **⌘R**.

> Las fotos de las mascotas se guardan comprimidas (JPEG ~600px en Base64) dentro del documento de Firestore,
> porque Firebase Storage ahora exige el plan de pago Blaze.
