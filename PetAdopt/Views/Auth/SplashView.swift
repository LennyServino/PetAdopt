//
//  SplashView.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Se muestra mientras se comprueba la sesión y se carga el perfil.
//

import SwiftUI

struct SplashView: View {
    @EnvironmentObject private var session: SessionViewModel
    @State private var showSignOut = false

    var body: some View {
        ZStack {
            Theme.headerGradient.ignoresSafeArea()

            VStack(spacing: 16) {
                Image(systemName: "pawprint.circle.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.white)

                Text("PetAdopt")
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .foregroundColor(.white)

                ProgressView()
                    .tint(.white)
                    .padding(.top, 8)

                // Si el perfil tarda demasiado (p. ej. reglas mal configuradas),
                // el usuario puede salir en lugar de quedarse atrapado.
                if showSignOut && session.hasAuthenticatedUser {
                    VStack(spacing: 8) {
                        Text("Estamos cargando tu perfil...")
                            .font(.footnote)
                            .foregroundColor(.white.opacity(0.9))
                        Button("Cerrar sesión") {
                            session.signOut()
                        }
                        .buttonStyle(.bordered)
                        .tint(.white)
                    }
                    .transition(.opacity)
                }
            }
        }
        .task {
            try? await Task.sleep(nanoseconds: 6_000_000_000)
            withAnimation { showSignOut = true }
        }
    }
}
