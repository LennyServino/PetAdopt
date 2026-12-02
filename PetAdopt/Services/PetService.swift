//
//  PetService.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Lectura y escritura de mascotas en la colección `pets`.
//

import Foundation
import FirebaseFirestore

final class PetService {
    static let shared = PetService()

    private let db = Firestore.firestore()
    private var pets: CollectionReference { db.collection(FirestoreCollection.pets) }

    private init() {}

    // MARK: - Lectura en tiempo real

    /// Mascotas con estado `available`. Al marcar una como adoptada,
    /// el listener la quita automáticamente de la lista.
    func listenAvailablePets(onChange: @escaping (Result<[Pet], Error>) -> Void) -> ListenerRegistration {
        pets.whereField("status", isEqualTo: PetStatus.available.rawValue)
            .addSnapshotListener { snapshot, error in
                // Error esperado al cerrar sesión: no se muestra.
                if error != nil && !AuthService.shared.isSignedIn { return }
                onChange(Self.mapPets(snapshot: snapshot, error: error))
            }
    }

    /// Escucha una sola mascota. Entrega nil si el documento fue eliminado.
    func listenPet(id: String, onChange: @escaping (Result<Pet?, Error>) -> Void) -> ListenerRegistration {
        pets.document(id).addSnapshotListener { snapshot, error in
            if let error {
                // Error esperado al cerrar sesión: no se muestra.
                if AuthService.shared.isSignedIn { onChange(.failure(error)) }
                return
            }
            guard let snapshot, snapshot.exists, let data = snapshot.data() else {
                onChange(.success(nil))
                return
            }
            onChange(.success(Pet(id: snapshot.documentID, data: data)))
        }
    }

    // MARK: - Escritura

    /// Crea la mascota con un ID generado por Firestore.
    func createPet(_ pet: Pet) async throws {
        try await pets.document().setData(pet.firestoreData)
    }

    func updateStatus(petId: String, status: PetStatus) async throws {
        var data: [String: Any] = ["status": status.rawValue]
        if status == .available {
            data["adoptedBy"] = FieldValue.delete()
        }
        try await pets.document(petId).updateData(data)
    }

    // MARK: - Helpers

    /// Convierte el snapshot en modelos y ordena de la más reciente a la más antigua.
    /// El orden se hace en el cliente para no requerir índices compuestos.
    private static func mapPets(snapshot: QuerySnapshot?, error: Error?) -> Result<[Pet], Error> {
        if let error { return .failure(error) }
        let items = snapshot?.documents.compactMap { Pet(id: $0.documentID, data: $0.data()) } ?? []
        return .success(items.sorted { $0.createdAt > $1.createdAt })
    }
}
