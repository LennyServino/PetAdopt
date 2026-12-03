//
//  AppUser.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Modelo del perfil de usuario guardado en la colección `users`.
//  El ID del documento es el mismo UID de Firebase Auth.
//

import Foundation
import FirebaseFirestore

/// Rol del usuario dentro de la plataforma.
/// Se guarda en Firestore como String (rawValue).
enum UserRole: String, CaseIterable, Identifiable {
    case rescuer   // Rescatista: publica mascotas y gestiona solicitudes
    case adopter   // Adoptante: explora mascotas y envía solicitudes

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .rescuer: return "Rescatista"
        case .adopter: return "Adoptante"
        }
    }

    var subtitle: String {
        switch self {
        case .rescuer: return "Publico mascotas y reviso solicitudes"
        case .adopter: return "Busco una mascota para adoptar"
        }
    }

    var systemImage: String {
        switch self {
        case .rescuer: return "heart.circle.fill"
        case .adopter: return "house.fill"
        }
    }
}

struct AppUser: Identifiable, Equatable {
    let id: String          // UID de Firebase Auth
    var name: String
    var email: String
    var phone: String
    var address: String
    var role: UserRole
    var createdAt: Date

    init(id: String,
         name: String,
         email: String,
         phone: String,
         address: String = "",
         role: UserRole,
         createdAt: Date = Date()) {
        self.id = id
        self.name = name
        self.email = email
        self.phone = phone
        self.address = address
        self.role = role
        self.createdAt = createdAt
    }

    /// Construye el modelo a partir de un documento de Firestore.
    /// Devuelve nil si faltan campos obligatorios.
    init?(id: String, data: [String: Any]) {
        guard let name = data["name"] as? String,
              let email = data["email"] as? String,
              let roleValue = data["role"] as? String,
              let role = UserRole(rawValue: roleValue) else { return nil }

        self.id = id
        self.name = name
        self.email = email
        self.phone = data["phone"] as? String ?? ""
        self.address = data["address"] as? String ?? ""
        self.role = role
        self.createdAt = (data["createdAt"] as? Timestamp)?.dateValue() ?? Date()
    }

    /// Diccionario que se escribe en Firestore.
    var firestoreData: [String: Any] {
        [
            "name": name,
            "email": email,
            "phone": phone,
            "address": address,
            "role": role.rawValue,
            "createdAt": Timestamp(date: createdAt)
        ]
    }

    var isRescuer: Bool { role == .rescuer }

    var firstName: String {
        name.split(separator: " ").first.map(String.init) ?? name
    }

    var initials: String {
        name.split(separator: " ")
            .prefix(2)
            .compactMap { $0.first.map(String.init) }
            .joined()
            .uppercased()
    }
}
