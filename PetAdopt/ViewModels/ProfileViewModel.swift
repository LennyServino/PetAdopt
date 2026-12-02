//
//  ProfileViewModel.swift
//  PetAdopt
//  Created by Lenny Servino on 11/09/1405 AP.
//  Edición del perfil: nombre, teléfono y dirección.
//  El correo y el rol no se pueden modificar.
//

import Foundation

final class ProfileViewModel: ObservableObject {
    @Published var name: String
    @Published var phone: String
    @Published var address: String
    @Published private(set) var isSaving = false
    @Published private(set) var showValidation = false
    @Published var alert: AlertItem?

    /// Última versión guardada, para saber si hay cambios pendientes.
    private var original: AppUser
    private let userService: UserService

    init(user: AppUser, userService: UserService = .shared) {
        self.original = user
        self.userService = userService
        self.name = user.name
        self.phone = user.phone
        self.address = user.address
    }

    var hasChanges: Bool {
        name.trimmed != original.name
            || phone.trimmed != original.phone
            || address.trimmed != original.address
    }

    // MARK: - Validación

    var nameError: String? {
        guard showValidation else { return nil }
        if Validator.isBlank(name) { return "El nombre es obligatorio." }
        if name.trimmed.count < 3 { return "Ingresa tu nombre completo." }
        return nil
    }

    var phoneError: String? {
        showValidation ? Validator.phoneError(phone) : nil
    }

    /// La dirección es opcional, pero si se escribe debe ser completa.
    var addressError: String? {
        guard showValidation, !Validator.isBlank(address) else { return nil }
        return address.trimmed.count < 10 ? "Ingresa una dirección más completa." : nil
    }

    private var isValid: Bool {
        nameError == nil && phoneError == nil && addressError == nil
    }

    // MARK: - Acciones

    /// Si el perfil cambia desde Firestore y no hay ediciones pendientes,
    /// se actualizan los campos.
    func sync(with user: AppUser) {
        guard !hasChanges else { return }
        original = user
        name = user.name
        phone = user.phone
        address = user.address
    }

    @MainActor
    func save() async {
        showValidation = true
        guard isValid else {
            alert = .warning("Corrige los campos marcados en rojo.")
            return
        }
        guard hasChanges else { return }

        isSaving = true
        defer { isSaving = false }

        var updated = original
        updated.name = name.trimmed
        updated.phone = phone.trimmed
        updated.address = address.trimmed
        let nameChanged = updated.name != original.name

        do {
            try await userService.updateProfile(updated, nameChanged: nameChanged)
            original = updated
            name = updated.name
            phone = updated.phone
            address = updated.address
            showValidation = false
            alert = .success("Tus datos se actualizaron correctamente.", title: "Perfil actualizado")
        } catch {
            alert = .error(error)
        }
    }
}
