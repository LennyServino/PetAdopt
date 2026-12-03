//
//  Pet.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Modelo de mascota guardado en la colección `pets`.
//  Relación con el rescatista mediante `rescuerId` y con los
//  adoptantes interesados mediante el array `applicants` (IDs).
//

import Foundation
import FirebaseFirestore

enum PetType: String, CaseIterable, Identifiable {
    case dog, cat, bird, other

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .dog: return "Perro"
        case .cat: return "Gato"
        case .bird: return "Ave"
        case .other: return "Otro"
        }
    }

    var pluralName: String {
        switch self {
        case .dog: return "Perros"
        case .cat: return "Gatos"
        case .bird: return "Aves"
        case .other: return "Otros"
        }
    }

    var emoji: String {
        switch self {
        case .dog: return "🐶"
        case .cat: return "🐱"
        case .bird: return "🐦"
        case .other: return "🐾"
        }
    }
}

enum PetSize: String, CaseIterable, Identifiable {
    case small, medium, large

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .small: return "Pequeño"
        case .medium: return "Mediano"
        case .large: return "Grande"
        }
    }
}

enum PetSex: String, CaseIterable, Identifiable {
    case male, female

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .male: return "Macho"
        case .female: return "Hembra"
        }
    }
}

/// Estado de publicación. Al pasar a `adopted` la mascota
/// desaparece del listado general (HomeView).
enum PetStatus: String, CaseIterable, Identifiable {
    case available, adopted

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .available: return "Disponible"
        case .adopted: return "Adoptado"
        }
    }

    var pluralName: String {
        switch self {
        case .available: return "Disponibles"
        case .adopted: return "Adoptados"
        }
    }
}

struct Pet: Identifiable, Equatable {
    let id: String
    var name: String
    var type: PetType
    var breed: String
    var sex: PetSex
    var size: PetSize
    var ageInMonths: Int            // Edad aproximada en meses
    var story: String
    var isVaccinated: Bool
    var isSterilized: Bool
    var photoBase64: String?        // Foto comprimida (JPEG en Base64)
    var rescuerId: String           // Relación -> users/{rescuerId}
    var rescuerName: String         // Dato desnormalizado para mostrarlo sin otra consulta
    var status: PetStatus
    var applicants: [String]        // IDs de adoptantes que enviaron solicitud
    var adoptedBy: String?          // ID del adoptante aprobado
    var createdAt: Date

    init(id: String = "",
         name: String,
         type: PetType,
         breed: String,
         sex: PetSex,
         size: PetSize,
         ageInMonths: Int,
         story: String,
         isVaccinated: Bool,
         isSterilized: Bool,
         photoBase64: String? = nil,
         rescuerId: String,
         rescuerName: String,
         status: PetStatus = .available,
         applicants: [String] = [],
         adoptedBy: String? = nil,
         createdAt: Date = Date()) {
        self.id = id
        self.name = name
        self.type = type
        self.breed = breed
        self.sex = sex
        self.size = size
        self.ageInMonths = ageInMonths
        self.story = story
        self.isVaccinated = isVaccinated
        self.isSterilized = isSterilized
        self.photoBase64 = photoBase64
        self.rescuerId = rescuerId
        self.rescuerName = rescuerName
        self.status = status
        self.applicants = applicants
        self.adoptedBy = adoptedBy
        self.createdAt = createdAt
    }

    init?(id: String, data: [String: Any]) {
        guard let name = data["name"] as? String,
              let typeValue = data["type"] as? String,
              let type = PetType(rawValue: typeValue),
              let rescuerId = data["rescuerId"] as? String else { return nil }

        self.id = id
        self.name = name
        self.type = type
        self.breed = data["breed"] as? String ?? ""
        self.sex = PetSex(rawValue: data["sex"] as? String ?? "") ?? .male
        self.size = PetSize(rawValue: data["size"] as? String ?? "") ?? .medium
        self.ageInMonths = data["ageInMonths"] as? Int ?? 0
        self.story = data["story"] as? String ?? ""
        self.isVaccinated = data["isVaccinated"] as? Bool ?? false
        self.isSterilized = data["isSterilized"] as? Bool ?? false
        self.photoBase64 = data["photoBase64"] as? String
        self.rescuerId = rescuerId
        self.rescuerName = data["rescuerName"] as? String ?? ""
        self.status = PetStatus(rawValue: data["status"] as? String ?? "") ?? .available
        self.applicants = data["applicants"] as? [String] ?? []
        self.adoptedBy = data["adoptedBy"] as? String
        self.createdAt = (data["createdAt"] as? Timestamp)?.dateValue() ?? Date()
    }

    /// Datos completos para crear el documento.
    var firestoreData: [String: Any] {
        var data: [String: Any] = [
            "name": name,
            "type": type.rawValue,
            "breed": breed,
            "sex": sex.rawValue,
            "size": size.rawValue,
            "ageInMonths": ageInMonths,
            "story": story,
            "isVaccinated": isVaccinated,
            "isSterilized": isSterilized,
            "rescuerId": rescuerId,
            "rescuerName": rescuerName,
            "status": status.rawValue,
            "applicants": applicants,
            "createdAt": Timestamp(date: createdAt)
        ]
        if let photoBase64 { data["photoBase64"] = photoBase64 }
        if let adoptedBy { data["adoptedBy"] = adoptedBy }
        return data
    }

    /// Solo los campos que el rescatista puede editar desde el formulario.
    /// No incluye `applicants` para no sobrescribir solicitudes nuevas.
    var editableData: [String: Any] {
        [
            "name": name,
            "type": type.rawValue,
            "breed": breed,
            "sex": sex.rawValue,
            "size": size.rawValue,
            "ageInMonths": ageInMonths,
            "story": story,
            "isVaccinated": isVaccinated,
            "isSterilized": isSterilized,
            "status": status.rawValue,
            "photoBase64": photoBase64 ?? FieldValue.delete()
        ]
    }

    var ageText: String {
        let years = ageInMonths / 12
        let months = ageInMonths % 12
        let monthsText = months == 1 ? "1 mes" : "\(months) meses"
        guard years > 0 else { return monthsText }
        let yearsText = years == 1 ? "1 año" : "\(years) años"
        return months == 0 ? yearsText : "\(yearsText) y \(monthsText)"
    }

    var displayBreed: String {
        breed.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Mestizo" : breed
    }
}
