//
//  AdoptionRequest.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Solicitud de adopción guardada en la colección `adoptionRequests`.
//  Relaciona: pets/{petId}, users/{adopterId} y users/{rescuerId}.
//

import Foundation
import FirebaseFirestore

enum RequestStatus: String, CaseIterable, Identifiable {
    case pending, approved, rejected

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .pending: return "Pendiente"
        case .approved: return "Aprobada"
        case .rejected: return "Rechazada"
        }
    }

    var pluralName: String {
        switch self {
        case .pending: return "Pendientes"
        case .approved: return "Aprobadas"
        case .rejected: return "Rechazadas"
        }
    }

    var systemImage: String {
        switch self {
        case .pending: return "clock"
        case .approved: return "checkmark"
        case .rejected: return "nosign"
        }
    }

    /// Mensaje que ve el adoptante según el estado.
    var adopterMessage: String {
        switch self {
        case .pending:
            return "El rescatista está revisando tu solicitud."
        case .approved:
            return "¡Felicidades! Tu solicitud fue aprobada. El rescatista se pondrá en contacto contigo."
        case .rejected:
            return "Esta solicitud no fue aprobada. ¡Sigue buscando a tu compañero ideal!"
        }
    }
}

enum HousingType: String, CaseIterable, Identifiable {
    case house, apartment, other

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .house: return "Casa"
        case .apartment: return "Apartamento"
        case .other: return "Otro"
        }
    }
}

struct AdoptionRequest: Identifiable, Equatable {
    let id: String
    // Mascota (datos desnormalizados para la lista de solicitudes)
    var petId: String
    var petName: String
    var petType: PetType
    var petPhotoBase64: String?
    // Participantes
    var adopterId: String
    var adopterEmail: String
    var rescuerId: String
    // Datos del formulario
    var firstName: String
    var lastName: String
    var address: String
    var phone: String
    var housingType: HousingType
    var hasOtherPets: Bool
    var experience: String
    var reason: String
    // Seguimiento
    var status: RequestStatus
    var createdAt: Date
    var updatedAt: Date

    init(id: String = "",
         petId: String,
         petName: String,
         petType: PetType,
         petPhotoBase64: String?,
         adopterId: String,
         adopterEmail: String,
         rescuerId: String,
         firstName: String,
         lastName: String,
         address: String,
         phone: String,
         housingType: HousingType,
         hasOtherPets: Bool,
         experience: String,
         reason: String,
         status: RequestStatus = .pending,
         createdAt: Date = Date(),
         updatedAt: Date = Date()) {
        self.id = id
        self.petId = petId
        self.petName = petName
        self.petType = petType
        self.petPhotoBase64 = petPhotoBase64
        self.adopterId = adopterId
        self.adopterEmail = adopterEmail
        self.rescuerId = rescuerId
        self.firstName = firstName
        self.lastName = lastName
        self.address = address
        self.phone = phone
        self.housingType = housingType
        self.hasOtherPets = hasOtherPets
        self.experience = experience
        self.reason = reason
        self.status = status
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    init?(id: String, data: [String: Any]) {
        guard let petId = data["petId"] as? String,
              let adopterId = data["adopterId"] as? String,
              let rescuerId = data["rescuerId"] as? String,
              let statusValue = data["status"] as? String,
              let status = RequestStatus(rawValue: statusValue) else { return nil }

        self.id = id
        self.petId = petId
        self.petName = data["petName"] as? String ?? ""
        self.petType = PetType(rawValue: data["petType"] as? String ?? "") ?? .other
        self.petPhotoBase64 = data["petPhotoBase64"] as? String
        self.adopterId = adopterId
        self.adopterEmail = data["adopterEmail"] as? String ?? ""
        self.rescuerId = rescuerId
        self.firstName = data["firstName"] as? String ?? ""
        self.lastName = data["lastName"] as? String ?? ""
        self.address = data["address"] as? String ?? ""
        self.phone = data["phone"] as? String ?? ""
        self.housingType = HousingType(rawValue: data["housingType"] as? String ?? "") ?? .other
        self.hasOtherPets = data["hasOtherPets"] as? Bool ?? false
        self.experience = data["experience"] as? String ?? ""
        self.reason = data["reason"] as? String ?? ""
        self.status = status
        self.createdAt = (data["createdAt"] as? Timestamp)?.dateValue() ?? Date()
        self.updatedAt = (data["updatedAt"] as? Timestamp)?.dateValue() ?? Date()
    }

    var firestoreData: [String: Any] {
        var data: [String: Any] = [
            "petId": petId,
            "petName": petName,
            "petType": petType.rawValue,
            "adopterId": adopterId,
            "adopterEmail": adopterEmail,
            "rescuerId": rescuerId,
            "firstName": firstName,
            "lastName": lastName,
            "address": address,
            "phone": phone,
            "housingType": housingType.rawValue,
            "hasOtherPets": hasOtherPets,
            "experience": experience,
            "reason": reason,
            "status": status.rawValue,
            "createdAt": Timestamp(date: createdAt),
            "updatedAt": Timestamp(date: updatedAt)
        ]
        if let petPhotoBase64 { data["petPhotoBase64"] = petPhotoBase64 }
        return data
    }

    var fullName: String { "\(firstName) \(lastName)" }
}
