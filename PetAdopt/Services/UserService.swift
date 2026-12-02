//
//  UserService.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Lectura y escritura de perfiles en la colección `users`.
//

import Foundation
import FirebaseFirestore

final class UserService {
    static let shared = UserService()

    private let db = Firestore.firestore()
    private var users: CollectionReference { db.collection(FirestoreCollection.users) }

    private init() {}

    /// Crea el documento users/{uid} después del registro.
    func createProfile(_ user: AppUser) async throws {
        try await users.document(user.id).setData(user.firestoreData)
    }

    func updateProfile(userId: String, name: String, phone: String, address: String) async throws {
        try await users.document(userId).updateData([
            "name": name,
            "phone": phone,
            "address": address
        ])
    }

    /// Escucha el perfil en tiempo real. Entrega nil si el documento aún no existe
    /// (por ejemplo, justo después de crear la cuenta).
    func listenUser(id: String,
                    onChange: @escaping (Result<AppUser?, Error>) -> Void) -> ListenerRegistration {
        users.document(id).addSnapshotListener { snapshot, error in
            if let error {
                // Al cerrar sesión, Firestore rechaza los listeners activos.
                // Ese error es esperado y no se muestra al usuario.
                if AuthService.shared.isSignedIn { onChange(.failure(error)) }
                return
            }
            guard let snapshot, snapshot.exists, let data = snapshot.data() else {
                onChange(.success(nil))
                return
            }
            onChange(.success(AppUser(id: snapshot.documentID, data: data)))
        }
    }
}
