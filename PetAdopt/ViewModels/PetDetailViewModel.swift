//
//  PetDetailViewModel.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Detalle de una mascota escuchado en tiempo real: si el rescatista
//  la edita o cambia su estado, la vista se actualiza sola.
//  Además escucha las solicitudes según el rol:
//  - Rescatista dueño: lista de interesados.
//  - Adoptante: su propia solicitud (si ya la envió).
//

import Foundation
import FirebaseFirestore

final class PetDetailViewModel: ObservableObject {
    @Published private(set) var pet: Pet
    @Published private(set) var interestedRequests: [AdoptionRequest] = []
    @Published private(set) var myRequest: AdoptionRequest?
    @Published private(set) var wasDeleted = false
    @Published private(set) var isProcessing = false
    @Published var alert: AlertItem?

    private let petService: PetService
    private let requestService: AdoptionRequestService
    private var listeners: [ListenerRegistration] = []

    init(pet: Pet,
         petService: PetService = .shared,
         requestService: AdoptionRequestService = .shared) {
        self.pet = pet
        self.petService = petService
        self.requestService = requestService
    }

    deinit {
        listeners.forEach { $0.remove() }
    }

    func start(for user: AppUser) {
        guard listeners.isEmpty else { return }

        listeners.append(petService.listenPet(id: pet.id) { [weak self] result in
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
        })

        if pet.rescuerId == user.id {
            listeners.append(requestService.listenRequests(rescuerId: user.id, petId: pet.id) { [weak self] result in
                guard let self else { return }
                switch result {
                case .success(let requests): self.interestedRequests = requests
                case .failure(let error): self.alert = .error(error)
                }
            })
        } else if user.role == .adopter {
            listeners.append(requestService.listenRequest(adopterId: user.id, petId: pet.id) { [weak self] result in
                guard let self else { return }
                switch result {
                case .success(let request): self.myRequest = request
                case .failure(let error): self.alert = .error(error)
                }
            })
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
