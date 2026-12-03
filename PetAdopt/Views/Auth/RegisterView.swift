//
//  RegisterView.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Registro con selección de rol (Rescatista / Adoptante).
//

import SwiftUI

struct RegisterView: View {
    @EnvironmentObject private var session: SessionViewModel
    @StateObject private var viewModel = RegisterViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Crea tu cuenta")
                        .font(.largeTitle.bold())
                    Text("Únete a la comunidad PetAdopt")
                        .foregroundColor(.secondary)
                }

                Text("¿Cómo usarás PetAdopt?")
                    .font(.headline)
                    .padding(.top, 4)

                HStack(spacing: 12) {
                    ForEach(UserRole.allCases) { role in
                        RoleCard(role: role, isSelected: viewModel.role == role) {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                viewModel.role = role
                            }
                        }
                    }
                }

                FormTextField(
                    title: "Nombre completo",
                    placeholder: "Ej. Ana López",
                    text: $viewModel.name,
                    systemImage: "person",
                    autocapitalization: .words,
                    error: viewModel.nameError
                )

                FormTextField(
                    title: "Correo electrónico",
                    placeholder: "nombre@correo.com",
                    text: $viewModel.email,
                    systemImage: "envelope",
                    keyboard: .emailAddress,
                    autocapitalization: .never,
                    error: viewModel.emailError
                )

                FormTextField(
                    title: "Teléfono",
                    placeholder: "Ej. 7777-7777",
                    text: $viewModel.phone,
                    systemImage: "phone",
                    keyboard: .phonePad,
                    error: viewModel.phoneError
                )

                FormTextField(
                    title: "Contraseña",
                    placeholder: "Mínimo 6 caracteres",
                    text: $viewModel.password,
                    systemImage: "lock",
                    isSecure: true,
                    error: viewModel.passwordError
                )

                FormTextField(
                    title: "Confirmar contraseña",
                    placeholder: "Repite tu contraseña",
                    text: $viewModel.confirmPassword,
                    systemImage: "lock.rotation",
                    isSecure: true,
                    error: viewModel.confirmPasswordError
                )

                PrimaryButton(title: "Crear cuenta",
                              systemImage: "person.badge.plus",
                              isLoading: viewModel.isLoading) {
                    Task { await viewModel.register(session: session) }
                }
                .padding(.top, 8)
            }
            .padding(24)
        }
        .background(Theme.background.ignoresSafeArea())
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle("Registro")
        .navigationBarTitleDisplayMode(.inline)
        .appAlert($viewModel.alert)
    }
}

/// Tarjeta seleccionable para elegir el rol.
private struct RoleCard: View {
    let role: UserRole
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: role.systemImage)
                    .font(.title2)
                Text(role.displayName)
                    .font(.subheadline.bold())
                Text(role.subtitle)
                    .font(.caption2)
                    .multilineTextAlignment(.center)
                    .foregroundColor(isSelected ? .white.opacity(0.9) : .secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity)
            .padding(12)
            .foregroundColor(isSelected ? .white : .primary)
            .background(isSelected ? Theme.primary : Theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(isSelected ? Theme.primary : Color(.separator), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

struct RegisterView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            RegisterView()
        }
        .environmentObject(SessionViewModel())
    }
}
