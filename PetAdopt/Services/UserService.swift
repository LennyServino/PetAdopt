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

    /// Actualiza el perfil. Si es rescatista y cambió su nombre, también
    /// actualiza `rescuerName` (dato desnormalizado) en todas sus mascotas.
    /// Todo en un batch para que los datos queden consistentes.
    func updateProfile(_ user: AppUser, nameChanged: Bool) async throws {
        let batch = db.batch()
        batch.updateData([
            "name": user.name,
            "phone": user.phone,
            "address": user.address
        ], forDocument: users.document(user.id))

        if user.isRescuer && nameChanged {
            let pets = try await db.collection(FirestoreCollection.pets)
                .whereField("rescuerId", isEqualTo: user.id)
                .getDocuments()
            for pet in pets.documents {
                batch.updateData(["rescuerName": user.name], forDocument: pet.reference)
            }
        }

        try await batch.commit()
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
