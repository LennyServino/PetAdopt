//
//  MainTabView.swift
//  PetAdopt
//
//  Contenedor principal una vez iniciada la sesión.
//  Fase 2: pestaña temporal con los datos del usuario y cierre de sesión.
//  En las siguientes fases se agregan Inicio, Gestión, Solicitudes y Perfil.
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
            NavigationStack {
                VStack(spacing: 20) {
                    Text(user.initials)
                        .font(.largeTitle.bold())
                        .foregroundColor(.white)
                        .frame(width: 96, height: 96)
                        .background(Circle().fill(Theme.headerGradient))

                    VStack(spacing: 6) {
                        Text("Hola, \(user.firstName) 👋")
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

                    Text("El catálogo de mascotas llegará en la Fase 3.")
                        .font(.footnote)
                        .foregroundColor(.secondary)

                    Button(role: .destructive) {
                        session.signOut()
                    } label: {
                        Label("Cerrar sesión", systemImage: "rectangle.portrait.and.arrow.right")
                    }
                    .buttonStyle(.bordered)
                }
                .padding()
                .navigationTitle("Inicio")
            }
            .tabItem { Label("Inicio", systemImage: "house.fill") }
        }
        .tint(Theme.primary)
    }
}
