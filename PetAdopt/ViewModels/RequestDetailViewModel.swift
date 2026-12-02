//
//  RequestDetailViewModel.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Detalle de una solicitud en tiempo real y sus acciones:
//  aprobar / rechazar (rescatista) o cancelar (adoptante).
//

import Foundation
import FirebaseFirestore

final class RequestDetailViewModel: ObservableObject {
    @Published private(set) var request: AdoptionRequest
    @Published private(set) var wasDeleted = false
    @Published private(set) var isProcessing = false
    @Published var alert: AlertItem?

    private let requestService: AdoptionRequestService
    private var listener: ListenerRegistration?

    init(request: AdoptionRequest, requestService: AdoptionRequestService = .shared) {
        self.request = request
        self.requestService = requestService
    }

    deinit {
        listener?.remove()
    }

    func start() {
        guard listener == nil else { return }
        listener = requestService.listenRequest(id: request.id) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let request):
                if let request {
                    self.request = request
                } else {
                    self.wasDeleted = true
                }
            case .failure(let error):
                self.alert = .error(error)
            }
        }
    }

    @MainActor
    func approve() async {
        isProcessing = true
        defer { isProcessing = false }

        do {
            try await requestService.approve(request)
            alert = .success(
                "\(request.petName) fue marcada como adoptada y las demás solicitudes pendientes se rechazaron automáticamente.",
                title: "Solicitud aprobada"
            )
        } catch {
            alert = .error(error)
        }
    }

    @MainActor
    func reject() async {
        isProcessing = true
        defer { isProcessing = false }

        do {
            try await requestService.reject(request)
        } catch {
            alert = .error(error)
        }
    }

    @MainActor
    func cancel() async {
        isProcessing = true
        defer { isProcessing = false }

        // Se detiene el listener antes de borrar el documento.
        listener?.remove()
        listener = nil

        do {
            try await requestService.cancel(request)
            wasDeleted = true
        } catch {
            alert = .error(error)
            start()
        }
    }
}
