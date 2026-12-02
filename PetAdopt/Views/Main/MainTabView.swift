//
//  MainTabView.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Contenedor principal una vez iniciada la sesión.
//  Las pestañas dependen del rol:
//  - Rescatista: Inicio, Gestión, Solicitudes, Perfil.
//  - Adoptante: Inicio, Mis solicitudes, Perfil.
//

import SwiftUI

struct MainTabView: View {
    let user: AppUser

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

            ProfileView(user: user)
                .tabItem { Label("Perfil", systemImage: "person.crop.circle.fill") }
        }
        .tint(Theme.primary)
    }
}
