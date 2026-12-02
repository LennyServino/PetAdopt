//
//  PetFormViewModel.swift
//  PetAdopt
//  Created by Lenny Servino on 11/09/1405 AP.
//  Estado y validación del formulario para crear o editar una mascota.
//  Si recibe una mascota, el formulario funciona en modo edición.
//

import SwiftUI
import PhotosUI

final class PetFormViewModel: ObservableObject {
    // Campos del formulario
    @Published var name = ""
    @Published var type: PetType = .dog
    @Published var breed = ""
    @Published var sex: PetSex = .male
    @Published var size: PetSize = .medium
    @Published var years = 0
    @Published var months = 0
    @Published var story = ""
    @Published var isVaccinated = false
    @Published var isSterilized = false
    @Published var status: PetStatus = .available
    @Published private(set) var photoBase64: String?

    // Estado de la vista
    @Published private(set) var isProcessingPhoto = false
    @Published private(set) var isSaving = false
    @Published private(set) var showValidation = false
    @Published var alert: AlertItem?

    private let editingPet: Pet?
    private let rescuer: AppUser
    private let petService: PetService

    init(rescuer: AppUser, pet: Pet? = nil, petService: PetService = .shared) {
        self.rescuer = rescuer
        self.editingPet = pet
        self.petService = petService

        // Modo edición: precargar los datos actuales.
        if let pet {
            name = pet.name
            type = pet.type
            breed = pet.breed
            sex = pet.sex
            size = pet.size
            years = pet.ageInMonths / 12
            months = pet.ageInMonths % 12
            story = pet.story
            isVaccinated = pet.isVaccinated
            isSterilized = pet.isSterilized
            status = pet.status
            photoBase64 = pet.photoBase64
        }
    }

    var isEditing: Bool { editingPet != nil }
    var title: String { isEditing ? "Editar mascota" : "Nueva mascota" }

    // MARK: - Validación

    var nameError: String? {
        guard showValidation else { return nil }
        if Validator.isBlank(name) { return "El nombre es obligatorio." }
        if name.trimmed.count > 30 { return "El nombre no puede superar 30 caracteres." }
        return nil
    }

    var ageError: String? {
        guard showValidation else { return nil }
        return years == 0 && months == 0 ? "Indica la edad aproximada (al menos 1 mes)." : nil
    }

    var storyError: String? {
        guard showValidation else { return nil }
        if Validator.isBlank(story) { return "Cuenta la historia de la mascota." }
        if story.trimmed.count < 20 { return "La historia debe tener al menos 20 caracteres." }
        return nil
    }

    private var isValid: Bool {
        nameError == nil && ageError == nil && storyError == nil
    }

    // MARK: - Foto

    /// Carga la imagen elegida en PhotosPicker y la comprime en segundo plano.
    @MainActor
    func processPhoto(_ item: PhotosPickerItem?) async {
        guard let item else { return }
        isProcessingPhoto = true
        defer { isProcessingPhoto = false }

        do {
            guard let data = try await item.loadTransferable(type: Data.self) else {
                throw AppError.imageProcessingFailed
            }
            let base64 = await Task.detached(priority: .userInitiated) {
                ImageProcessor.compressedBase64(from: data)
            }.value
            guard let base64 else { throw AppError.imageProcessingFailed }
            photoBase64 = base64
        } catch {
            alert = .error(error)
        }
    }

    func removePhoto() {
        photoBase64 = nil
    }

    // MARK: - Guardar

    /// Devuelve true si se guardó correctamente (la vista se cierra).
    @MainActor
    func save() async -> Bool {
        showValidation = true
        guard isValid else {
            alert = .warning("Completa los campos marcados en rojo.")
            return false
        }

        isSaving = true
        defer { isSaving = false }

        do {
            if var pet = editingPet {
                pet.name = name.trimmed
                pet.type = type
                pet.breed = breed.trimmed
                pet.sex = sex
                pet.size = size
                pet.ageInMonths = years * 12 + months
                pet.story = story.trimmed
                pet.isVaccinated = isVaccinated
                pet.isSterilized = isSterilized
                pet.photoBase64 = photoBase64
                pet.status = status
                try await petService.updatePet(pet)
            } else {
                let pet = Pet(
                    name: name.trimmed,
                    type: type,
                    breed: breed.trimmed,
                    sex: sex,
                    size: size,
                    ageInMonths: years * 12 + months,
                    story: story.trimmed,
                    isVaccinated: isVaccinated,
                    isSterilized: isSterilized,
                    photoBase64: photoBase64,
                    rescuerId: rescuer.id,
                    rescuerName: rescuer.name
                )
                try await petService.createPet(pet)
            }
            return true
        } catch {
            alert = .error(error)
            return false
        }
    }
}
