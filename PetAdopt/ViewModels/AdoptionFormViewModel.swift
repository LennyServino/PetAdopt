//
//  AdoptionFormViewModel.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Formulario de solicitud de adopción: datos personales (precargados
//  del perfil) y preguntas de evaluación.
//

import Foundation

final class AdoptionFormViewModel: ObservableObject {
    // Datos personales
    @Published var firstName = ""
    @Published var lastName = ""
    @Published var address = ""
    @Published var phone = ""
    // Evaluación
    @Published var housingType: HousingType = .house
    @Published var hasOtherPets = false
    @Published var experience = ""
    @Published var reason = ""
    @Published var acceptsCommitment = false
    // Estado de la vista
    @Published private(set) var isSubmitting = false
    @Published private(set) var showValidation = false
    @Published var alert: AlertItem?

    let pet: Pet
    private let user: AppUser
    private let requestService: AdoptionRequestService

    init(pet: Pet, user: AppUser, requestService: AdoptionRequestService = .shared) {
        self.pet = pet
        self.user = user
        self.requestService = requestService

        // Precarga con los datos del perfil.
        let parts = user.name.split(separator: " ", maxSplits: 1).map(String.init)
        firstName = parts.first ?? ""
        lastName = parts.count > 1 ? parts[1] : ""
        address = user.address
        phone = user.phone
    }

    // MARK: - Validación

    var firstNameError: String? {
        showValidation ? Validator.requiredError(firstName).map { _ in "El nombre es obligatorio." } : nil
    }

    var lastNameError: String? {
        showValidation ? Validator.requiredError(lastName).map { _ in "El apellido es obligatorio." } : nil
    }

    var addressError: String? {
        guard showValidation else { return nil }
        if Validator.isBlank(address) { return "La dirección es obligatoria." }
        if address.trimmed.count < 10 { return "Ingresa una dirección más completa." }
        return nil
    }

    var phoneError: String? {
        showValidation ? Validator.phoneError(phone) : nil
    }

    var experienceError: String? {
        guard showValidation else { return nil }
        if Validator.isBlank(experience) { return "Cuéntanos tu experiencia con mascotas." }
        if experience.trimmed.count < 10 { return "Escribe al menos 10 caracteres." }
        return nil
    }

    var reasonError: String? {
        guard showValidation else { return nil }
        if Validator.isBlank(reason) { return "Cuéntanos por qué deseas adoptar." }
        if reason.trimmed.count < 10 { return "Escribe al menos 10 caracteres." }
        return nil
    }

    var commitmentError: String? {
        showValidation && !acceptsCommitment ? "Debes aceptar el compromiso de adopción." : nil
    }

    private var isValid: Bool {
        firstNameError == nil && lastNameError == nil && addressError == nil
            && phoneError == nil && experienceError == nil && reasonError == nil
            && commitmentError == nil
    }

    // MARK: - Enviar

    @MainActor
    func submit() async -> Bool {
        showValidation = true
        guard isValid else {
            alert = .warning("Completa los campos marcados en rojo.")
            return false
        }
        guard pet.status == .available else {
            alert = .error(AppError.petNotAvailable)
            return false
        }
        guard !pet.applicants.contains(user.id) else {
            alert = .error(AppError.alreadyApplied)
            return false
        }

        isSubmitting = true
        defer { isSubmitting = false }

        let request = AdoptionRequest(
            petId: pet.id,
            petName: pet.name,
            petType: pet.type,
            petPhotoBase64: pet.photoBase64,
            adopterId: user.id,
            adopterEmail: user.email,
            rescuerId: pet.rescuerId,
            firstName: firstName.trimmed,
            lastName: lastName.trimmed,
            address: address.trimmed,
            phone: phone.trimmed,
            housingType: housingType,
            hasOtherPets: hasOtherPets,
            experience: experience.trimmed,
            reason: reason.trimmed
        )

        do {
            try await requestService.submit(request)
            return true
        } catch {
            alert = .error(error)
            return false
        }
    }
}
