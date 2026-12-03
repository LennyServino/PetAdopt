//
//  AuthService.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Encapsula Firebase Auth. Los ViewModels nunca usan `Auth.auth()`
//  directamente: pasan por este servicio.
//

import Foundation
import FirebaseAuth

final class AuthService {
    static let shared = AuthService()

    private init() {}

    private var auth: Auth { Auth.auth() }

    var currentUserId: String? { auth.currentUser?.uid }

    var isSignedIn: Bool { auth.currentUser != nil }

    /// Notifica cada vez que el usuario inicia o cierra sesión.
    /// Entrega el UID o nil si no hay sesión.
    func addStateListener(_ handler: @escaping (String?) -> Void) -> AuthStateDidChangeListenerHandle {
        auth.addStateDidChangeListener { _, user in
            handler(user?.uid)
        }
    }

    func removeStateListener(_ handle: AuthStateDidChangeListenerHandle) {
        auth.removeStateDidChangeListener(handle)
    }

    func signIn(email: String, password: String) async throws {
        _ = try await auth.signIn(withEmail: email, password: password)
    }

    /// Crea la cuenta en Firebase Auth y devuelve el UID generado.
    func signUp(email: String, password: String) async throws -> String {
        let result = try await auth.createUser(withEmail: email, password: password)
        return result.user.uid
    }

    func sendPasswordReset(to email: String) async throws {
        try await auth.sendPasswordReset(withEmail: email)
    }

    /// Se usa para revertir un registro si no se pudo guardar el perfil.
    func deleteCurrentUser() async throws {
        try await auth.currentUser?.delete()
    }

    func signOut() throws {
        try auth.signOut()
    }
}
