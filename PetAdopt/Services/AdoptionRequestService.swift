//
//  AdoptionRequestService.swift
//  PetAdopt
//  Created by Lenny Servino on 11/09/1405 AP.
//  Solicitudes de adopción (colección `adoptionRequests`).
//  Las operaciones que tocan varios documentos usan batch para que
//  sean atómicas: se aplican todas o ninguna.
//

import Foundation
import FirebaseFirestore

final class AdoptionRequestService {
    static let shared = AdoptionRequestService()

    private let db = Firestore.firestore()
    private var requests: CollectionReference { db.collection(FirestoreCollection.adoptionRequests) }
    private var pets: CollectionReference { db.collection(FirestoreCollection.pets) }

    private init() {}

    // MARK: - Lectura en tiempo real

    /// Solicitudes enviadas por un adoptante.
    func listenRequests(adopterId: String,
                        onChange: @escaping (Result<[AdoptionRequest], Error>) -> Void) -> ListenerRegistration {
        listen(to: requests.whereField("adopterId", isEqualTo: adopterId), onChange: onChange)
    }

    /// Solicitudes recibidas por un rescatista (todas sus mascotas).
    func listenRequests(rescuerId: String,
                        onChange: @escaping (Result<[AdoptionRequest], Error>) -> Void) -> ListenerRegistration {
        listen(to: requests.whereField("rescuerId", isEqualTo: rescuerId), onChange: onChange)
    }

    /// Interesados en una mascota concreta (vista del rescatista dueño).
    func listenRequests(rescuerId: String, petId: String,
                        onChange: @escaping (Result<[AdoptionRequest], Error>) -> Void) -> ListenerRegistration {
        let query = requests
            .whereField("rescuerId", isEqualTo: rescuerId)
            .whereField("petId", isEqualTo: petId)
        return listen(to: query, onChange: onChange)
    }

    /// La solicitud de un adoptante para una mascota (nil si no ha enviado).
    func listenRequest(adopterId: String, petId: String,
                       onChange: @escaping (Result<AdoptionRequest?, Error>) -> Void) -> ListenerRegistration {
        let query = requests
            .whereField("adopterId", isEqualTo: adopterId)
            .whereField("petId", isEqualTo: petId)
        return listen(to: query) { result in
            onChange(result.map { $0.first })
        }
    }

    /// Una solicitud por ID. Entrega nil si fue eliminada.
    func listenRequest(id: String,
                       onChange: @escaping (Result<AdoptionRequest?, Error>) -> Void) -> ListenerRegistration {
        requests.document(id).addSnapshotListener { snapshot, error in
            if let error {
                // Si el documento se eliminó, las reglas ya no permiten leerlo:
                // se trata igual que "no existe".
                let code = FirestoreErrorCode.Code(rawValue: (error as NSError).code)
                if code == .permissionDenied {
                    onChange(.success(nil))
                } else if AuthService.shared.isSignedIn {
                    onChange(.failure(error))
                }
                return
            }
            guard let snapshot, snapshot.exists, let data = snapshot.data() else {
                onChange(.success(nil))
                return
            }
            onChange(.success(AdoptionRequest(id: snapshot.documentID, data: data)))
        }
    }

    // MARK: - Escritura

    /// Crea la solicitud y agrega al adoptante al array `applicants` de la mascota.
    func submit(_ request: AdoptionRequest) async throws {
        let batch = db.batch()
        batch.setData(request.firestoreData, forDocument: requests.document())
        batch.updateData(["applicants": FieldValue.arrayUnion([request.adopterId])],
                         forDocument: pets.document(request.petId))
        try await batch.commit()
    }

    /// El adoptante cancela su solicitud pendiente.
    func cancel(_ request: AdoptionRequest) async throws {
        let batch = db.batch()
        batch.deleteDocument(requests.document(request.id))
        batch.updateData(["applicants": FieldValue.arrayRemove([request.adopterId])],
                         forDocument: pets.document(request.petId))
        try await batch.commit()
    }

    /// Aprueba la solicitud, marca la mascota como adoptada y rechaza
    /// automáticamente las demás solicitudes pendientes de esa mascota.
    func approve(_ request: AdoptionRequest) async throws {
        let siblings = try await requests
            .whereField("rescuerId", isEqualTo: request.rescuerId)
            .whereField("petId", isEqualTo: request.petId)
            .getDocuments()

        let now = Timestamp(date: Date())
        let batch = db.batch()

        for document in siblings.documents where document.documentID != request.id {
            let status = document.data()["status"] as? String
            if status == RequestStatus.pending.rawValue {
                batch.updateData(["status": RequestStatus.rejected.rawValue, "updatedAt": now],
                                 forDocument: document.reference)
            }
        }

        batch.updateData(["status": RequestStatus.approved.rawValue, "updatedAt": now],
                         forDocument: requests.document(request.id))
        batch.updateData(["status": PetStatus.adopted.rawValue, "adoptedBy": request.adopterId],
                         forDocument: pets.document(request.petId))

        try await batch.commit()
    }

    func reject(_ request: AdoptionRequest) async throws {
        try await requests.document(request.id).updateData([
            "status": RequestStatus.rejected.rawValue,
            "updatedAt": Timestamp(date: Date())
        ])
    }

    // MARK: - Helpers

    private func listen(to query: Query,
                        onChange: @escaping (Result<[AdoptionRequest], Error>) -> Void) -> ListenerRegistration {
        query.addSnapshotListener { snapshot, error in
            if let error {
                // Error esperado al cerrar sesión: no se muestra.
                if AuthService.shared.isSignedIn { onChange(.failure(error)) }
                return
            }
            let items = snapshot?.documents.compactMap {
                AdoptionRequest(id: $0.documentID, data: $0.data())
            } ?? []
            // Orden en el cliente (más recientes primero) para no requerir índices compuestos.
            onChange(.success(items.sorted { $0.createdAt > $1.createdAt }))
        }
    }
}
