//
//  RequestsView.swift
//  PetAdopt
//  Created by Lenny Servino on 11/09/1405 AP.
//  Lista de solicitudes. La misma vista sirve para los dos roles:
//  - Adoptante: "Mis solicitudes" (las que envió).
//  - Rescatista: "Solicitudes recibidas" (para sus mascotas).
//

import SwiftUI

struct RequestsView: View {
    let user: AppUser
    @StateObject private var viewModel: RequestsViewModel

    init(user: AppUser) {
        self.user = user
        let mode: RequestsViewModel.Mode = user.isRescuer ? .rescuer : .adopter
        _viewModel = StateObject(wrappedValue: RequestsViewModel(mode: mode, userId: user.id))
    }

    private var isRescuer: Bool { viewModel.mode == .rescuer }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    summary
                    RequestFilterPicker(selection: $viewModel.statusFilter)
                    content
                }
                .padding()
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle(isRescuer ? "Solicitudes recibidas" : "Mis solicitudes")
            .onAppear { viewModel.start() }
            .appAlert($viewModel.alert)
        }
    }

    // MARK: - Secciones

    private var summary: some View {
        let pending = viewModel.count(for: .pending)
        let text: String
        if isRescuer {
            text = pending == 1 ? "Tienes 1 solicitud por revisar." : "Tienes \(pending) solicitudes por revisar."
        } else {
            text = pending == 1 ? "1 solicitud en revisión." : "\(pending) solicitudes en revisión."
        }
        return Label(text, systemImage: "clock")
            .font(.subheadline)
            .foregroundColor(.secondary)
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.isLoading && viewModel.requests.isEmpty {
            ProgressView("Cargando solicitudes...")
                .frame(maxWidth: .infinity)
                .padding(.top, 60)
        } else if viewModel.filteredRequests.isEmpty {
            emptyState
                .padding(.top, 40)
        } else {
            LazyVStack(spacing: 14) {
                ForEach(viewModel.filteredRequests) { request in
                    requestLink(for: request)
                }
            }
        }
    }

    @ViewBuilder
    private var emptyState: some View {
        if viewModel.statusFilter != nil {
            EmptyStateView(systemImage: "line.3.horizontal.decrease.circle",
                           title: "Sin resultados",
                           message: "No hay solicitudes con este estado.")
        } else if isRescuer {
            EmptyStateView(systemImage: "tray",
                           title: "Sin solicitudes",
                           message: "Cuando un adoptante se postule a tus mascotas, aparecerá aquí.")
        } else {
            EmptyStateView(systemImage: "doc.text.magnifyingglass",
                           title: "Aún no has enviado solicitudes",
                           message: "Explora el catálogo y pulsa \"Solicitar adopción\" en la mascota que te guste.")
        }
    }

    private func requestLink(for request: AdoptionRequest) -> some View {
        NavigationLink {
            RequestDetailView(request: request, user: user)
        } label: {
            RequestCardView(request: request, subtitle: subtitle(for: request))
        }
        .buttonStyle(.plain)
    }

    private func subtitle(for request: AdoptionRequest) -> String {
        if isRescuer {
            return "Solicitante: \(request.fullName)"
        }
        return "Enviada el \(request.createdAt.formatted(date: .abbreviated, time: .omitted))"
    }
}
