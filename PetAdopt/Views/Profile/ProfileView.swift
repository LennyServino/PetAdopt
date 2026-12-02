//
//  ProfileView.swift
//  PetAdopt
//  Created by Lenny Servino on 11/09/1405 AP.
//  Perfil del usuario: editar datos personales y cerrar sesión.
//

import SwiftUI

struct ProfileView: View {
    let user: AppUser
    @EnvironmentObject private var session: SessionViewModel
    @StateObject private var viewModel: ProfileViewModel
    @State private var showSignOutConfirm = false

    init(user: AppUser) {
        self.user = user
        _viewModel = StateObject(wrappedValue: ProfileViewModel(user: user))
    }

    var body: some View {
        NavigationStack {
            Form {
                headerSection
                personalSection
                saveSection
                accountSection
                signOutSection
            }
            .navigationTitle("Mi perfil")
            .scrollDismissesKeyboard(.interactively)
            .confirmationDialog("¿Cerrar sesión?",
                                isPresented: $showSignOutConfirm,
                                titleVisibility: .visible) {
                Button("Cerrar sesión", role: .destructive) {
                    session.signOut()
                }
                Button("Cancelar", role: .cancel) {}
            }
            .onChange(of: user) { updatedUser in
                viewModel.sync(with: updatedUser)
            }
            .appAlert($viewModel.alert)
        }
    }

    // MARK: - Secciones

    private var headerSection: some View {
        Section {
            HStack(spacing: 16) {
                Text(user.initials)
                    .font(.title.bold())
                    .foregroundColor(.white)
                    .frame(width: 72, height: 72)
                    .background(Circle().fill(Theme.headerGradient))

                VStack(alignment: .leading, spacing: 6) {
                    Text(user.name)
                        .font(.title3.bold())
                    Text(user.email)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Label(user.role.displayName, systemImage: user.role.systemImage)
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Theme.primary.opacity(0.15))
                        .foregroundColor(Theme.primary)
                        .clipShape(Capsule())
                }
            }
            .padding(.vertical, 6)
        }
    }

    private var personalSection: some View {
        Section {
            TextField("Nombre completo", text: $viewModel.name)
                .textInputAutocapitalization(.words)
            FieldError(viewModel.nameError)

            TextField("Teléfono", text: $viewModel.phone)
                .keyboardType(.phonePad)
            FieldError(viewModel.phoneError)

            TextField("Dirección (opcional)", text: $viewModel.address, axis: .vertical)
                .lineLimit(1...3)
            FieldError(viewModel.addressError)
        } header: {
            Text("Datos personales")
        } footer: {
            Text(user.isRescuer
                 ? "Tu nombre aparece en las mascotas que publicas."
                 : "Tu teléfono y dirección se usan para precargar el formulario de adopción.")
        }
    }

    private var saveSection: some View {
        Section {
            PrimaryButton(title: "Guardar cambios",
                          systemImage: "checkmark.circle.fill",
                          isLoading: viewModel.isSaving,
                          isDisabled: !viewModel.hasChanges) {
                Task { await viewModel.save() }
            }
        }
        .listRowBackground(Color.clear)
        .listRowInsets(EdgeInsets())
    }

    private var accountSection: some View {
        Section {
            LabeledContent("Correo", value: user.email)
            LabeledContent("Rol", value: user.role.displayName)
            LabeledContent("Miembro desde",
                           value: user.createdAt.formatted(date: .long, time: .omitted))
        } header: {
            Text("Cuenta")
        } footer: {
            Text("El correo y el rol no se pueden modificar.")
        }
    }

    private var signOutSection: some View {
        Section {
            Button(role: .destructive) {
                showSignOutConfirm = true
            } label: {
                Label("Cerrar sesión", systemImage: "rectangle.portrait.and.arrow.right")
            }
        }
    }
}
