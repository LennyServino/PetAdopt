//
//  ManagementView.swift
//  PetAdopt
//  Created by Lenny Servino on 11/09/1405 AP.
//  Exclusiva para rescatistas: CRUD de sus mascotas.
//  - Crear: botón "+" (PetFormView).
//  - Editar / Eliminar: deslizar la fila a la izquierda o mantener presionado.
//  - Cambiar estado: deslizar la fila a la derecha.
//

import SwiftUI

/// Hoja que se presenta: crear o editar.
private enum PetFormSheet: Identifiable {
    case create
    case edit(Pet)

    var id: String {
        switch self {
        case .create: return "create"
        case .edit(let pet): return pet.id
        }
    }
}

struct ManagementView: View {
    let user: AppUser
    @StateObject private var viewModel = ManagementViewModel()
    @State private var activeSheet: PetFormSheet?
    @State private var petToDelete: Pet?

    init(user: AppUser) {
        self.user = user
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    summary
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())

                Section {
                    Picker("Estado", selection: $viewModel.filter) {
                        ForEach(PetStatus.allCases) { status in
                            Text("\(status.pluralName) (\(viewModel.count(for: status)))").tag(status)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())

                Section {
                    petRows
                } footer: {
                    if !viewModel.filteredPets.isEmpty {
                        Text("Desliza una mascota para editarla, eliminarla o cambiar su estado.")
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Gestión")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        activeSheet = .create
                    } label: {
                        Label("Nueva mascota", systemImage: "plus.circle.fill")
                    }
                }
            }
            .sheet(item: $activeSheet) { sheet in
                switch sheet {
                case .create:
                    PetFormView(rescuer: user)
                case .edit(let pet):
                    PetFormView(rescuer: user, pet: pet)
                }
            }
            .confirmationDialog("¿Eliminar mascota?",
                                isPresented: isDeleteDialogPresented,
                                titleVisibility: .visible,
                                presenting: petToDelete) { pet in
                Button("Eliminar a \(pet.name)", role: .destructive) {
                    Task { await viewModel.delete(pet) }
                }
                Button("Cancelar", role: .cancel) {}
            } message: { _ in
                Text("También se eliminarán sus solicitudes de adopción. Esta acción no se puede deshacer.")
            }
            .onAppear { viewModel.start(rescuerId: user.id) }
            .appAlert($viewModel.alert)
        }
    }

    private var isDeleteDialogPresented: Binding<Bool> {
        Binding(
            get: { petToDelete != nil },
            set: { if !$0 { petToDelete = nil } }
        )
    }

    // MARK: - Secciones

    private var summary: some View {
        HStack(spacing: 12) {
            StatCard(value: viewModel.pets.count, title: "Publicadas", systemImage: "pawprint.fill")
            StatCard(value: viewModel.count(for: .adopted), title: "Adoptadas", systemImage: "house.fill")
            StatCard(value: viewModel.totalApplicants, title: "Solicitudes", systemImage: "person.2.fill")
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private var petRows: some View {
        if viewModel.isLoading && viewModel.pets.isEmpty {
            HStack {
                Spacer()
                ProgressView("Cargando...")
                Spacer()
            }
            .padding()
        } else if viewModel.filteredPets.isEmpty {
            if viewModel.filter == .available {
                VStack(spacing: 12) {
                    EmptyStateView(systemImage: "plus.circle",
                                   title: "Sin mascotas disponibles",
                                   message: "Publica una mascota para que los adoptantes puedan verla.")
                    Button {
                        activeSheet = .create
                    } label: {
                        Label("Publicar mascota", systemImage: "plus")
                    }
                    .buttonStyle(.borderedProminent)
                    .padding(.bottom, 12)
                }
            } else {
                EmptyStateView(systemImage: "heart",
                               title: "Aún no hay adopciones",
                               message: "Aquí aparecerán las mascotas que encuentren un hogar.")
            }
        } else {
            ForEach(viewModel.filteredPets) { pet in
                NavigationLink {
                    PetDetailView(pet: pet, user: user)
                } label: {
                    ManagementPetRow(pet: pet, isProcessing: viewModel.processingPetId == pet.id)
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    Button {
                        petToDelete = pet
                    } label: {
                        Label("Eliminar", systemImage: "trash")
                    }
                    .tint(.red)

                    Button {
                        activeSheet = .edit(pet)
                    } label: {
                        Label("Editar", systemImage: "pencil")
                    }
                    .tint(Theme.primary)
                }
                .swipeActions(edge: .leading) {
                    Button {
                        Task { await viewModel.toggleStatus(pet) }
                    } label: {
                        statusActionLabel(for: pet)
                    }
                    .tint(pet.status == .available ? .green : .orange)
                }
                .contextMenu {
                    Button {
                        activeSheet = .edit(pet)
                    } label: {
                        Label("Editar", systemImage: "pencil")
                    }
                    Button {
                        Task { await viewModel.toggleStatus(pet) }
                    } label: {
                        statusActionLabel(for: pet)
                    }
                    Button(role: .destructive) {
                        petToDelete = pet
                    } label: {
                        Label("Eliminar", systemImage: "trash")
                    }
                }
            }
        }
    }

    private func statusActionLabel(for pet: Pet) -> some View {
        pet.status == .available
            ? Label("Marcar adoptado", systemImage: "checkmark.circle")
            : Label("Marcar disponible", systemImage: "arrow.uturn.backward")
    }
}

// MARK: - Componentes de la vista

private struct ManagementPetRow: View {
    let pet: Pet
    let isProcessing: Bool

    var body: some View {
        HStack(spacing: 12) {
            PetImageView(base64: pet.photoBase64, type: pet.type, emojiSize: 28)
                .frame(width: 64, height: 64)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text(pet.name)
                    .font(.headline)
                Text("\(pet.type.displayName) · \(pet.ageText)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Label("\(pet.applicants.count) solicitud(es)", systemImage: "person.2")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            if isProcessing {
                ProgressView()
            } else {
                PetStatusBadge(status: pet.status)
            }
        }
        .padding(.vertical, 4)
    }
}

private struct StatCard: View {
    let value: Int
    let title: String
    let systemImage: String

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: systemImage)
                .foregroundColor(Theme.primary)
            Text("\(value)")
                .font(.title2.bold())
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .cardStyle()
    }
}
