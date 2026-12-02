//
//  ManagementViewModel.swift
//  PetAdopt
//  Created by Lenny Servino on 11/09/1405 AP.
//  Mascotas publicadas por el rescatista autenticado (tiempo real),
//  con acciones para cambiar estado y eliminar.
//

import Foundation
import FirebaseFirestore

final class ManagementViewModel: ObservableObject {
    @Published private(set) var pets: [Pet] = []
    @Published var filter: PetStatus = .available
    @Published private(set) var isLoading = false
    /// Mascota sobre la que se está ejecutando una acción (muestra spinner en su fila).
    @Published private(set) var processingPetId: String?
    @Published var alert: AlertItem?

    private let petService: PetService
    private var listener: ListenerRegistration?

    init(petService: PetService = .shared) {
        self.petService = petService
    }

    deinit {
        listener?.remove()
    }

    // MARK: - Datos derivados

    var filteredPets: [Pet] {
        pets.filter { $0.status == filter }
    }

    func count(for status: PetStatus) -> Int {
        pets.filter { $0.status == status }.count
    }

    var totalApplicants: Int {
        pets.reduce(0) { $0 + $1.applicants.count }
    }

    // MARK: - Acciones

    func start(rescuerId: String) {
        guard listener == nil else { return }
        isLoading = true
        listener = petService.listenPets(rescuerId: rescuerId) { [weak self] result in
            guard let self else { return }
            self.isLoading = false
            switch result {
            case .success(let pets):
                self.pets = pets
            case .failure(let error):
                self.alert = .error(error)
            }
        }
    }

    @MainActor
    func toggleStatus(_ pet: Pet) async {
        let newStatus: PetStatus = pet.status == .available ? .adopted : .available
        processingPetId = pet.id
        defer { processingPetId = nil }

        do {
            try await petService.updateStatus(petId: pet.id, status: newStatus)
        } catch {
            alert = .error(error)
        }
    }

    @MainActor
    func delete(_ pet: Pet) async {
        processingPetId = pet.id
        defer { processingPetId = nil }

        do {
            try await petService.deletePet(pet)
        } catch {
            alert = .error(error)
        }
    }
}
