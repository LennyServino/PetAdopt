//
//  SessionViewModel.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Estado global de la sesión. Escucha Firebase Auth y, cuando hay un
//  usuario autenticado, escucha su perfil (users/{uid}) en tiempo real.
//  Se inyecta en toda la app como @EnvironmentObject.
//

import Foundation
import FirebaseAuth
import FirebaseFirestore

final class SessionViewModel: ObservableObject {

    enum State: Equatable {
        case loading     // Comprobando sesión o cargando el perfil
        case signedOut   // Sin sesión -> LoginView
        case signedIn    // Sesión y perfil listos -> MainTabView
    }

    @Published private(set) var state: State = .loading
    @Published private(set) var currentUser: AppUser?
    @Published var alert: AlertItem?

    private let authService: AuthService
    private let userService: UserService
    private var authHandle: AuthStateDidChangeListenerHandle?
    private var profileListener: ListenerRegistration?

    init(authService: AuthService = .shared, userService: UserService = .shared) {
        self.authService = authService
        self.userService = userService

        // Firebase invoca este closure en el hilo principal.
        authHandle = authService.addStateListener { [weak self] uid in
            self?.handleAuthChange(uid: uid)
        }
    }

    deinit {
        if let authHandle { authService.removeStateListener(authHandle) }
        profileListener?.remove()
    }

    /// Hay una cuenta autenticada en Firebase (aunque el perfil aún no cargue).
    var hasAuthenticatedUser: Bool { authService.currentUserId != nil }

    private func handleAuthChange(uid: String?) {
        profileListener?.remove()
        profileListener = nil

        guard let uid else {
            currentUser = nil
            state = .signedOut
            return
        }

        state = .loading
        profileListener = userService.listenUser(id: uid) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let user):
                // nil = el perfil todavía no existe (registro en curso).
                if let user {
                    self.currentUser = user
                    self.state = .signedIn
                }
            case .failure(let error):
                self.alert = .error(error)
            }
        }
    }

    func signOut() {
        // Se detiene el listener ANTES de cerrar sesión: sin token, las reglas
        // de Firestore lo rechazarían y se mostraría un error de permisos.
        profileListener?.remove()
        profileListener = nil
        do {
            try authService.signOut()
        } catch {
            alert = .error(error)
        }
    }
}
