//
//  LoginViewModel.swift
//  Created by Lenny Servino on 10/09/1405 AP.
//  PetAdopt
//

import Foundation

final class LoginViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var resetEmail = ""
    @Published private(set) var isLoading = false
    @Published var alert: AlertItem?
    /// Los errores en línea solo se muestran después del primer intento.
    @Published private(set) var showValidation = false

    private let authService: AuthService

    init(authService: AuthService = .shared) {
        self.authService = authService
    }

    // MARK: - Validación

    var emailError: String? {
        showValidation ? Validator.emailError(email) : nil
    }

    var passwordError: String? {
        guard showValidation else { return nil }
        return password.isEmpty ? "La contraseña es obligatoria." : nil
    }

    private var isFormValid: Bool {
        Validator.emailError(email) == nil && !password.isEmpty
    }

    // MARK: - Acciones

    @MainActor
    func login() async {
        showValidation = true
        guard isFormValid else { return }

        isLoading = true
        defer { isLoading = false }

        do {
            try await authService.signIn(email: email.trimmed, password: password)
            // SessionViewModel detecta el cambio de sesión y cambia de pantalla.
        } catch {
            alert = .error(error)
        }
    }

    @MainActor
    func sendPasswordReset() async {
        if let error = Validator.emailError(resetEmail) {
            alert = .warning(error)
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            try await authService.sendPasswordReset(to: resetEmail.trimmed)
            alert = .success("Te enviamos un correo a \(resetEmail.trimmed) para restablecer tu contraseña.",
                             title: "Correo enviado")
        } catch {
            alert = .error(error)
        }
    }
}
