//
//  PetDetailView.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Detalle de la mascota. Muestra acciones distintas según el rol:
//  - Adoptante: botón "Solicitar adopción".
//  - Rescatista dueño: gestión de la publicación.
//

import SwiftUI

struct PetDetailView: View {
    let user: AppUser
    @StateObject private var viewModel: PetDetailViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showComingSoon = false
    @State private var showEditForm = false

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
                    Button("Editar") { showEditForm = true }
                }
            }
        }
        .sheet(isPresented: $showEditForm) {
            PetFormView(rescuer: user, pet: pet)
        }
        .onAppear { viewModel.start() }
        .onChange(of: viewModel.wasDeleted) { deleted in
            if deleted { dismiss() }
        }
        .appAlert($viewModel.alert)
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
            Text("Gestión de la publicación")
                .font(.title3.bold())

            Label("\(pet.applicants.count) solicitud(es) de adopción recibidas",
                  systemImage: "person.2.fill")
                .foregroundColor(.secondary)

            PrimaryButton(
                title: pet.status == .available ? "Marcar como adoptado" : "Volver a publicar como disponible",
                systemImage: pet.status == .available ? "checkmark.circle.fill" : "arrow.uturn.backward.circle.fill",
                isLoading: viewModel.isProcessing,
                color: pet.status == .available ? .green : Theme.primary
            ) {
                Task { await viewModel.toggleStatus() }
            }
        }
    }

    /// Adoptante.
    @ViewBuilder
    private var adopterSection: some View {
        if pet.status == .adopted {
            Label("Esta mascota ya encontró un hogar 💙", systemImage: "heart.fill")
                .foregroundColor(Theme.primary)
                .frame(maxWidth: .infinity)
                .padding()
                .cardStyle()
        } else {
            PrimaryButton(title: "Solicitar adopción", systemImage: "heart.fill") {
                showComingSoon = true
            }
            .alert("Próximamente", isPresented: $showComingSoon) {
                Button("Aceptar", role: .cancel) {}
            } message: {
                Text("El formulario de adopción se agrega en la Fase 5.")
            }
        }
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
