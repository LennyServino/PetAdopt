//
//  RequestsViewModel.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Lista de solicitudes en tiempo real:
//  - Adoptante: las que envió.
//  - Rescatista: las que recibió para sus mascotas.
//

import Foundation
import FirebaseFirestore

final class RequestsViewModel: ObservableObject {
    enum Mode {
        case adopter
        case rescuer
    }

    @Published private(set) var requests: [AdoptionRequest] = []
    /// nil = "Todas".
    @Published var statusFilter: RequestStatus?
    @Published private(set) var isLoading = false
    @Published var alert: AlertItem?

    let mode: Mode
    private let userId: String
    private let requestService: AdoptionRequestService
    private var listener: ListenerRegistration?

    init(mode: Mode, userId: String, requestService: AdoptionRequestService = .shared) {
        self.mode = mode
        self.userId = userId
        self.requestService = requestService
    }

    deinit {
        listener?.remove()
    }

    var filteredRequests: [AdoptionRequest] {
        guard let statusFilter else { return requests }
        return requests.filter { $0.status == statusFilter }
    }

    func count(for status: RequestStatus) -> Int {
        requests.filter { $0.status == status }.count
    }

    func start() {
        guard listener == nil else { return }
        isLoading = true

        let handler: (Result<[AdoptionRequest], Error>) -> Void = { [weak self] result in
            guard let self else { return }
            self.isLoading = false
            switch result {
            case .success(let requests):
                self.requests = requests
            case .failure(let error):
                self.alert = .error(error)
            }
        }

        switch mode {
        case .adopter:
            listener = requestService.listenRequests(adopterId: userId, onChange: handler)
        case .rescuer:
            listener = requestService.listenRequests(rescuerId: userId, onChange: handler)
        }
    }
}
