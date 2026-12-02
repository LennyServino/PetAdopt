//
//  HomeView.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Grid de mascotas disponibles con filtro por tipo (Picker segmentado)
//  y barra de búsqueda.
//

import SwiftUI

struct HomeView: View {
    let user: AppUser
    @StateObject private var viewModel = HomeViewModel()

    private let columns = [GridItem(.adaptive(minimum: 150), spacing: 16)]

    init(user: AppUser) {
        self.user = user
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    greeting

                    Picker("Tipo de mascota", selection: $viewModel.filter) {
                        ForEach(PetTypeFilter.allCases, id: \.self) { filter in
                            Text(filter.title).tag(filter)
                        }
                    }
                    .pickerStyle(.segmented)

                    content
                }
                .padding()
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("Mascotas")
            .searchable(text: $viewModel.searchText, prompt: "Buscar por nombre o raza")
            .onAppear { viewModel.startListening() }
            .appAlert($viewModel.alert)
        }
    }

    // MARK: - Secciones

    private var greeting: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Hola, \(user.firstName) 👋")
                .font(.title2.bold())
            Text(user.isRescuer
                 ? "Estas son las mascotas que buscan hogar."
                 : "Encuentra a tu compañero ideal.")
                .foregroundColor(.secondary)
        }
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.isLoading && viewModel.pets.isEmpty {
            ProgressView("Cargando mascotas...")
                .frame(maxWidth: .infinity)
                .padding(.top, 60)
        } else if viewModel.filteredPets.isEmpty {
            emptyState
        } else {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(viewModel.filteredPets) { pet in
                    NavigationLink {
                        PetDetailView(pet: pet, user: user)
                    } label: {
                        PetCardView(pet: pet)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    @ViewBuilder
    private var emptyState: some View {
        if viewModel.hasActiveFilters {
            EmptyStateView(
                systemImage: "magnifyingglass",
                title: "Sin resultados",
                message: "No hay mascotas que coincidan con tu búsqueda o filtro."
            )
            .padding(.top, 40)
        } else {
            VStack(spacing: 16) {
                EmptyStateView(
                    systemImage: "pawprint",
                    title: "Aún no hay mascotas",
                    message: user.isRescuer
                        ? "Publica la primera mascota desde la pestaña Gestión, o carga mascotas de ejemplo."
                        : "Vuelve pronto: los rescatistas publicarán nuevas mascotas."
                )

                if user.isRescuer {
                    PrimaryButton(title: "Cargar mascotas de ejemplo",
                                  systemImage: "sparkles",
                                  isLoading: viewModel.isLoadingSamples) {
                        Task { await viewModel.loadSamplePets(for: user) }
                    }
                    .padding(.horizontal, 32)
                }
            }
            .padding(.top, 40)
        }
    }
}
