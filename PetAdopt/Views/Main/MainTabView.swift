//
//  MainTabView.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Contenedor principal una vez iniciada la sesión.
//  Las pestañas dependen del rol:
//  - Rescatista: Inicio, Gestión, Solicitudes, Cuenta.
//  - Adoptante: Inicio, Mis solicitudes, Cuenta.
//  En la Fase 6, Cuenta se reemplaza por Perfil.
//

import SwiftUI

struct MainTabView: View {
    let user: AppUser
    @EnvironmentObject private var session: SessionViewModel

    init(user: AppUser) {
        self.user = user
    }

    var body: some View {
        TabView {
            HomeView(user: user)
                .tabItem { Label("Inicio", systemImage: "house.fill") }

            if user.isRescuer {
                ManagementView(user: user)
                    .tabItem { Label("Gestión", systemImage: "square.grid.2x2.fill") }

                RequestsView(user: user)
                    .tabItem { Label("Solicitudes", systemImage: "tray.full.fill") }
            } else {
                RequestsView(user: user)
                    .tabItem { Label("Mis solicitudes", systemImage: "doc.text.fill") }
            }

            accountTab
                .tabItem { Label("Cuenta", systemImage: "person.crop.circle.fill") }
        }
        .tint(Theme.primary)
    }

    /// Temporal: se reemplaza por ProfileView en la Fase 6.
    private var accountTab: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text(user.initials)
                    .font(.largeTitle.bold())
                    .foregroundColor(.white)
                    .frame(width: 96, height: 96)
                    .background(Circle().fill(Theme.headerGradient))

                VStack(spacing: 6) {
                    Text(user.name)
                        .font(.title2.bold())
                    Text(user.email)
                        .foregroundColor(.secondary)
                    Label(user.role.displayName, systemImage: user.role.systemImage)
                        .font(.subheadline.weight(.semibold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Theme.primary.opacity(0.15))
                        .foregroundColor(Theme.primary)
                        .clipShape(Capsule())
                }

                Button(role: .destructive) {
                    session.signOut()
                } label: {
                    Label("Cerrar sesión", systemImage: "rectangle.portrait.and.arrow.right")
                }
                .buttonStyle(.bordered)
            }
            .padding()
            .navigationTitle("Cuenta")
        }
    }
}
