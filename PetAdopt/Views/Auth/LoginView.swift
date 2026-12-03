//
//  LoginView.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Pantalla de inicio de sesión basada en el prototipo:
//  encabezado con degradado y tarjeta con el formulario.
//

import SwiftUI

struct LoginView: View {
    @StateObject private var viewModel = LoginViewModel()
    @State private var showResetAlert = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    header
                    formCard
                        .padding(.horizontal, 20)
                        .padding(.top, -40)
                        .padding(.bottom, 24)
                }
            }
            .ignoresSafeArea(edges: .top)
            .background(Theme.background.ignoresSafeArea())
            .scrollDismissesKeyboard(.interactively)
            .toolbar(.hidden, for: .navigationBar)
            .alert("Recuperar contraseña", isPresented: $showResetAlert) {
                TextField("Correo electrónico", text: $viewModel.resetEmail)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                Button("Cancelar", role: .cancel) {}
                Button("Enviar") {
                    Task { await viewModel.sendPasswordReset() }
                }
            } message: {
                Text("Te enviaremos un enlace para restablecer tu contraseña.")
            }
        }
        .appAlert($viewModel.alert)
    }

    // MARK: - Secciones

    private var header: some View {
        ZStack {
            Theme.headerGradient

            // Huellas decorativas
            Image(systemName: "pawprint.fill")
                .font(.system(size: 120))
                .foregroundColor(.white.opacity(0.08))
                .rotationEffect(.degrees(-20))
                .offset(x: -120, y: -40)
            Image(systemName: "pawprint.fill")
                .font(.system(size: 80))
                .foregroundColor(.white.opacity(0.08))
                .rotationEffect(.degrees(25))
                .offset(x: 130, y: 50)

            VStack(spacing: 8) {
                Image(systemName: "pawprint.circle.fill")
                    .font(.system(size: 72))
                    .foregroundColor(.white)
                Text("PetAdopt")
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text("Encuentra tu compañero ideal")
                    .font(.title3)
                    .italic()
                    .foregroundColor(.white.opacity(0.9))
            }
            .padding(.top, 40)
        }
        .frame(height: 340)
    }

    private var formCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("¡Bienvenido!")
                .font(.title.bold())
                .foregroundColor(Theme.primary)
                .frame(maxWidth: .infinity)

            FormTextField(
                title: "Correo electrónico",
                placeholder: "Ingresa tu correo",
                text: $viewModel.email,
                systemImage: "envelope",
                keyboard: .emailAddress,
                autocapitalization: .never,
                error: viewModel.emailError
            )
            .submitLabel(.next)

            FormTextField(
                title: "Contraseña",
                placeholder: "Ingresa tu contraseña",
                text: $viewModel.password,
                systemImage: "lock",
                isSecure: true,
                error: viewModel.passwordError
            )
            .submitLabel(.go)
            .onSubmit { Task { await viewModel.login() } }

            PrimaryButton(title: "Iniciar sesión",
                          systemImage: "arrow.right.circle.fill",
                          isLoading: viewModel.isLoading) {
                Task { await viewModel.login() }
            }
            .padding(.top, 4)

            Button("¿Olvidaste tu contraseña?") {
                viewModel.resetEmail = viewModel.email
                showResetAlert = true
            }
            .font(.footnote)
            .foregroundColor(.secondary)
            .frame(maxWidth: .infinity, alignment: .trailing)

            Divider()

            HStack(spacing: 4) {
                Text("¿No tienes cuenta?")
                    .foregroundColor(.secondary)
                NavigationLink("Regístrate") {
                    RegisterView()
                }
                .fontWeight(.semibold)
            }
            .font(.subheadline)
            .frame(maxWidth: .infinity)
        }
        .padding(24)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .shadow(color: .black.opacity(0.12), radius: 12, x: 0, y: 6)
    }
}

struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        LoginView()
    }
}
