//
//  RequestDetailView.swift
//  PetAdopt
//  Created by Lenny Servino on 11/09/1405 AP.
//  Detalle de una solicitud con los datos del formulario.
//  - Rescatista: aprobar o rechazar.
//  - Adoptante: ver el estado y cancelar si sigue pendiente.
//

import SwiftUI

/// Acción que requiere confirmación.
private enum RequestAction: Identifiable {
    case approve, reject, cancel

    var id: Self { self }

    var title: String {
        switch self {
        case .approve: return "¿Aprobar solicitud?"
        case .reject: return "¿Rechazar solicitud?"
        case .cancel: return "¿Cancelar solicitud?"
        }
    }

    var confirmTitle: String {
        switch self {
        case .approve: return "Aprobar"
        case .reject: return "Rechazar"
        case .cancel: return "Cancelar solicitud"
        }
    }

    var role: ButtonRole? {
        self == .approve ? nil : .destructive
    }

    func message(petName: String) -> String {
        switch self {
        case .approve:
            return "\(petName) se marcará como adoptada y las demás solicitudes pendientes se rechazarán automáticamente."
        case .reject:
            return "El adoptante verá su solicitud como rechazada."
        case .cancel:
            return "Tu solicitud para \(petName) se eliminará."
        }
    }
}

struct RequestDetailView: View {
    let user: AppUser
    @StateObject private var viewModel: RequestDetailViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var pendingAction: RequestAction?

    init(request: AdoptionRequest, user: AppUser) {
        self.user = user
        _viewModel = StateObject(wrappedValue: RequestDetailViewModel(request: request))
    }

    private var request: AdoptionRequest { viewModel.request }
    private var isRescuer: Bool { request.rescuerId == user.id }

    var body: some View {
        List {
            petSection
            if !isRescuer {
                statusMessageSection
            }
            applicantSection
            evaluationSection
            trackingSection
            if request.status == .pending {
                actionsSection
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Solicitud")
        .navigationBarTitleDisplayMode(.inline)
        .overlay {
            if viewModel.isProcessing {
                processingOverlay
            }
        }
        .confirmationDialog(pendingAction?.title ?? "",
                            isPresented: isDialogPresented,
                            titleVisibility: .visible,
                            presenting: pendingAction) { action in
            Button(action.confirmTitle, role: action.role) {
                Task { await perform(action) }
            }
            Button("Volver", role: .cancel) {}
        } message: { action in
            Text(action.message(petName: request.petName))
        }
        .onAppear { viewModel.start() }
        .onChange(of: viewModel.wasDeleted) { deleted in
            if deleted { dismiss() }
        }
        .appAlert($viewModel.alert)
    }

    private var isDialogPresented: Binding<Bool> {
        Binding(
            get: { pendingAction != nil },
            set: { if !$0 { pendingAction = nil } }
        )
    }

    private func perform(_ action: RequestAction) async {
        switch action {
        case .approve: await viewModel.approve()
        case .reject: await viewModel.reject()
        case .cancel: await viewModel.cancel()
        }
    }

    // MARK: - Secciones

    private var petSection: some View {
        Section {
            HStack(spacing: 14) {
                PetImageView(base64: request.petPhotoBase64, type: request.petType, emojiSize: 28)
                    .frame(width: 64, height: 64)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                VStack(alignment: .leading, spacing: 4) {
                    Text(request.petName)
                        .font(.headline)
                    Text("\(request.petType.emoji) \(request.petType.displayName)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                Spacer()
                RequestStatusBadge(status: request.status)
            }
            .padding(.vertical, 4)
        }
    }

    private var statusMessageSection: some View {
        Section {
            Label(request.status.adopterMessage, systemImage: request.status.systemImage)
                .font(.subheadline)
        }
    }

    private var applicantSection: some View {
        Section("Datos del solicitante") {
            LabeledContent("Nombre", value: request.fullName)
            LabeledContent("Correo", value: request.adopterEmail)
            LabeledContent("Teléfono", value: request.phone)
            LabeledContent("Dirección", value: request.address)
            if isRescuer, let url = phoneURL {
                Link(destination: url) {
                    Label("Llamar al solicitante", systemImage: "phone.fill")
                }
            }
        }
    }

    private var evaluationSection: some View {
        Section("Evaluación") {
            LabeledContent("Vivienda", value: request.housingType.displayName)
            LabeledContent("Otras mascotas", value: request.hasOtherPets ? "Sí" : "No")
            LongTextRow(title: "Experiencia con mascotas", text: request.experience)
            LongTextRow(title: "¿Por qué desea adoptar?", text: request.reason)
        }
    }

    private var trackingSection: some View {
        Section("Seguimiento") {
            LabeledContent("Enviada",
                           value: request.createdAt.formatted(date: .abbreviated, time: .shortened))
            if request.status != .pending {
                LabeledContent("Actualizada",
                               value: request.updatedAt.formatted(date: .abbreviated, time: .shortened))
            }
        }
    }

    @ViewBuilder
    private var actionsSection: some View {
        if isRescuer {
            Section {
                Button {
                    pendingAction = .approve
                } label: {
                    Label("Aprobar solicitud", systemImage: "checkmark.circle.fill")
                }
                .foregroundColor(.green)

                Button(role: .destructive) {
                    pendingAction = .reject
                } label: {
                    Label("Rechazar solicitud", systemImage: "xmark.circle.fill")
                }
            } footer: {
                Text("Al aprobar, la mascota se marca como adoptada y las demás solicitudes pendientes se rechazan automáticamente.")
            }
        } else {
            Section {
                Button(role: .destructive) {
                    pendingAction = .cancel
                } label: {
                    Label("Cancelar solicitud", systemImage: "trash")
                }
            }
        }
    }

    private var processingOverlay: some View {
        ZStack {
            Color.black.opacity(0.15).ignoresSafeArea()
            ProgressView("Procesando...")
                .padding(24)
                .background(.regularMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    private var phoneURL: URL? {
        let digits = request.phone.filter(\.isNumber)
        return digits.isEmpty ? nil : URL(string: "tel:\(digits)")
    }
}

/// Fila con título y texto largo en varias líneas.
private struct LongTextRow: View {
    let title: String
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(text)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 2)
    }
}
