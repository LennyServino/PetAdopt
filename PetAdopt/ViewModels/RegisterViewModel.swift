//
//  RegisterViewModel.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//

import Foundation

final class RegisterViewModel: ObservableObject {
    @Published var name = ""
    @Published var email = ""
    @Published var phone = ""
    @Published var password = ""
    @Published var confirmPassword = ""
    @Published var role: UserRole = .adopter
    @Published private(set) var isLoading = false
    @Published var alert: AlertItem?
    @Published private(set) var showValidation = false

    private let authService: AuthService
    private let userService: UserService

    init(authService: AuthService = .shared, userService: UserService = .shared) {
        self.authService = authService
        self.userService = userService
    }

    // MARK: - Validación

    var nameError: String? {
        guard showValidation else { return nil }
        if Validator.isBlank(name) { return "El nombre es obligatorio." }
        if name.trimmed.count < 3 { return "Ingresa tu nombre completo." }
        return nil
    }

    var emailError: String? {
        showValidation ? Validator.emailError(email) : nil
    }

    var phoneError: String? {
        showValidation ? Validator.phoneError(phone) : nil
    }

    var passwordError: String? {
        showValidation ? Validator.passwordError(password) : nil
    }

    var confirmPasswordError: String? {
        guard showValidation else { return nil }
        if confirmPassword.isEmpty { return "Confirma tu contraseña." }
        if confirmPassword != password { return "Las contraseñas no coinciden." }
        return nil
    }

    private var isFormValid: Bool {
        nameError == nil && emailError == nil && phoneError == nil
            && passwordError == nil && confirmPasswordError == nil
    }

    // MARK: - Registro

    /// 1) Crea la cuenta en Firebase Auth. 2) Guarda el perfil en users/{uid}.
    /// Si falla el paso 2, borra la cuenta para no dejar usuarios sin perfil.
    @MainActor
    func register(session: SessionViewModel) async {
        showValidation = true
        guard isFormValid else {
            alert = .warning("Corrige los campos marcados en rojo.")
            return
        }

        isLoading = true
        defer { isLoading = false }

        var createdAccount = false
        do {
            let uid = try await authService.signUp(email: email.trimmed, password: password)
            createdAccount = true

            let user = AppUser(
                id: uid,
                name: name.trimmed,
                email: email.trimmed.lowercased(),
                phone: phone.trimmed,
                role: role
            )
            try await userService.createProfile(user)

            session.alert = .success(
                "Tu cuenta de \(role.displayName.lowercased()) fue creada correctamente. ¡Bienvenido a PetAdopt!",
                title: "¡Registro exitoso!"
            )
        } catch {
            if createdAccount {
                // La pantalla de registro ya no está visible (la sesión cambió),
                // por eso el error se muestra a nivel de sesión.
                try? await authService.deleteCurrentUser()
                session.alert = .error(error)
            } else {
                alert = .error(error)
            }
        }
    }
}
