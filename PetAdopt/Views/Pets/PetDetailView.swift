//
//  PetDetailView.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Detalle de la mascota. Muestra acciones distintas según el rol:
//  - Adoptante: botón "Solicitar adopción" o el estado de su solicitud.
//  - Rescatista dueño: lista de interesados y gestión de la publicación.
//

import SwiftUI

/// Hoja que se presenta desde el detalle (una sola a la vez).
private enum DetailSheet: Identifiable {
    case edit, adopt
    var id: Self { self }
}

struct PetDetailView: View {
    let user: AppUser
    @StateObject private var viewModel: PetDetailViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var activeSheet: DetailSheet?
    @State private var requestJustSent = false

    init(pet: Pet, user: AppUser) {
        self.user = user
        _viewModel = StateObject(wrappedValue: PetDetailViewModel(pet: pet))
    }

    private var pet: Pet { viewModel.pet }
    private var isOwner: Bool { pet.rescuerId == user.id }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                PetImageView(base64: pet.photoBase64, type: pet.type, emojiSize: 96)
                    .frame(height: 300)
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))

                header
                infoChips
                healthTags
                storySection
                rescuerSection
                actionSection
            }
            .padding()
        }
        .background(Theme.background.ignoresSafeArea())
        .navigationTitle(pet.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                if isOwner {
                    Button("Editar") { activeSheet = .edit }
                }
            }
        }
        .sheet(item: $activeSheet, onDismiss: showSubmittedAlertIfNeeded) { sheet in
            switch sheet {
            case .edit:
                PetFormView(rescuer: user, pet: pet)
            case .adopt:
                AdoptionFormView(pet: pet, user: user) {
                    requestJustSent = true
                }
            }
        }
        .onAppear { viewModel.start(for: user) }
        .onChange(of: viewModel.wasDeleted) { deleted in
            if deleted { dismiss() }
        }
        .appAlert($viewModel.alert)
    }

    /// Se ejecuta cuando la hoja termina de cerrarse.
    private func showSubmittedAlertIfNeeded() {
        guard requestJustSent else { return }
        requestJustSent = false
        viewModel.alert = .success(
            "Tu solicitud fue enviada. Aquí verás cuando el rescatista la revise.",
            title: "¡Solicitud enviada!"
        )
    }

    // MARK: - Secciones

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text(pet.name)
                    .font(.largeTitle.bold())
                Text("\(pet.type.emoji) \(pet.type.displayName) · \(pet.displayBreed)")
                    .foregroundColor(.secondary)
            }
            Spacer()
            PetStatusBadge(status: pet.status)
        }
    }

    private var infoChips: some View {
        HStack(spacing: 12) {
            InfoChip(title: "Edad", value: pet.ageText)
            InfoChip(title: "Sexo", value: pet.sex.displayName)
            InfoChip(title: "Tamaño", value: pet.size.displayName)
        }
    }

    private var healthTags: some View {
        HStack(spacing: 10) {
            HealthTag(title: "Vacunado", isOn: pet.isVaccinated)
            HealthTag(title: "Esterilizado", isOn: pet.isSterilized)
        }
    }

    private var storySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Su historia")
                .font(.title3.bold())
            Text(pet.story)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var rescuerSection: some View {
        HStack(spacing: 12) {
            Image(systemName: "heart.circle.fill")
                .font(.largeTitle)
                .foregroundColor(Theme.primary)
            VStack(alignment: .leading, spacing: 2) {
                Text("Rescatado por")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(isOwner ? "\(pet.rescuerName) (tú)" : pet.rescuerName)
                    .font(.headline)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text("Publicado")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(pet.createdAt.formatted(date: .abbreviated, time: .omitted))
                    .font(.subheadline)
            }
        }
        .padding()
        .cardStyle()
    }

    @ViewBuilder
    private var actionSection: some View {
        if isOwner {
            ownerSection
        } else if user.role == .adopter {
            adopterSection
        }
    }

    /// Rescatista dueño de la publicación.
    private var ownerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Interesados (\(viewModel.interestedRequests.count))")
                .font(.title3.bold())

            interestedList

            statusButton
                .padding(.top, 4)
        }
    }

    @ViewBuilder
    private var interestedList: some View {
        if viewModel.interestedRequests.isEmpty {
            Text("Aún no hay solicitudes para esta mascota.")
                .foregroundColor(.secondary)
        } else {
            ForEach(viewModel.interestedRequests) { request in
                NavigationLink {
                    RequestDetailView(request: request, user: user)
                } label: {
                    InterestedRow(request: request)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var statusButton: some View {
        let isAvailable = pet.status == .available
        let title = isAvailable ? "Marcar como adoptado" : "Volver a publicar como disponible"
        let icon = isAvailable ? "checkmark.circle.fill" : "arrow.uturn.backward.circle.fill"
        let color: Color = isAvailable ? .green : Theme.primary

        return PrimaryButton(title: title,
                             systemImage: icon,
                             isLoading: viewModel.isProcessing,
                             color: color) {
            Task { await viewModel.toggleStatus() }
        }
    }

    /// Adoptante.
    @ViewBuilder
    private var adopterSection: some View {
        if let request = viewModel.myRequest {
            MyRequestCard(request: request)
        } else if pet.status == .adopted {
            Label("Esta mascota ya encontró un hogar 💙", systemImage: "heart.fill")
                .foregroundColor(Theme.primary)
                .frame(maxWidth: .infinity)
                .padding()
                .cardStyle()
        } else {
            PrimaryButton(title: "Solicitar adopción", systemImage: "heart.fill") {
                activeSheet = .adopt
            }
        }
    }
}

// MARK: - Solicitudes

/// Fila de un interesado (vista del rescatista dueño).
private struct InterestedRow: View {
    let request: AdoptionRequest

    private var initials: String {
        let first = request.firstName.first.map(String.init) ?? ""
        let last = request.lastName.first.map(String.init) ?? ""
        return (first + last).uppercased()
    }

    var body: some View {
        HStack(spacing: 12) {
            Text(initials)
                .font(.subheadline.bold())
                .foregroundColor(.white)
                .frame(width: 40, height: 40)
                .background(Circle().fill(Theme.primary))

            VStack(alignment: .leading, spacing: 2) {
                Text(request.fullName)
                    .font(.headline)
                Text(request.createdAt.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            RequestStatusBadge(status: request.status)

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(12)
        .cardStyle()
    }
}

/// Estado de la solicitud del adoptante para esta mascota.
private struct MyRequestCard: View {
    let request: AdoptionRequest

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Tu solicitud")
                    .font(.headline)
                Spacer()
                RequestStatusBadge(status: request.status)
            }
            Text(request.status.adopterMessage)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Text("Enviada el \(request.createdAt.formatted(date: .abbreviated, time: .omitted))")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }
}

// MARK: - Componentes de la vista

private struct InfoChip: View {
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(value)
                .font(.subheadline.weight(.semibold))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .padding(.horizontal, 6)
        .background(Theme.primary.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

private struct HealthTag: View {
    let title: String
    let isOn: Bool

    var body: some View {
        Label(title, systemImage: isOn ? "checkmark.seal.fill" : "xmark.seal")
            .font(.subheadline)
            .foregroundColor(isOn ? .green : .secondary)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background((isOn ? Color.green : Color.gray).opacity(0.12))
            .clipShape(Capsule())
    }
}
