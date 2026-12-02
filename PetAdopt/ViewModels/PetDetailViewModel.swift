//
//  PetDetailViewModel.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Detalle de una mascota escuchado en tiempo real: si el rescatista
//  la edita o cambia su estado, la vista se actualiza sola.
//

import Foundation
import FirebaseFirestore

final class PetDetailViewModel: ObservableObject {
    @Published private(set) var pet: Pet
    @Published private(set) var wasDeleted = false
    @Published private(set) var isProcessing = false
    @Published var alert: AlertItem?

    private let petService: PetService
    private var listener: ListenerRegistration?

    init(pet: Pet, petService: PetService = .shared) {
        self.pet = pet
        self.petService = petService
    }

    deinit {
        listener?.remove()
    }

    func start() {
        guard listener == nil else { return }
        listener = petService.listenPet(id: pet.id) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let pet):
                if let pet {
                    self.pet = pet
                } else {
                    self.wasDeleted = true
                }
            case .failure(let error):
                self.alert = .error(error)
            }
        }
    }

    /// Solo para el rescatista dueño: disponible <-> adoptado.
    @MainActor
    func toggleStatus() async {
        let newStatus: PetStatus = pet.status == .available ? .adopted : .available
        isProcessing = true
        defer { isProcessing = false }

        do {
            try await petService.updateStatus(petId: pet.id, status: newStatus)
        } catch {
            alert = .error(error)
        }
    }
}
