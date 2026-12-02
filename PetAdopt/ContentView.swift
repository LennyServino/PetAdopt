//
//  ContentView.swift
//  PetAdopt
//
//  Created by Lenny Servino on 10/09/1405 AP.
//
//  Fase 1: pantalla temporal para comprobar que Firebase se inicializa.
//  En la Fase 2 se reemplaza por el flujo de autenticación.
//

import SwiftUI
import FirebaseCore

struct ContentView: View {
    private var firebaseReady: Bool { FirebaseApp.app() != nil }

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

                Text("Encuentra tu compañero ideal")
                    .font(.title3)
                    .italic()
                    .foregroundColor(.white.opacity(0.9))

                Label(firebaseReady ? "Firebase configurado" : "Firebase no configurado",
                      systemImage: firebaseReady ? "checkmark.circle.fill" : "xmark.octagon.fill")
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Color.white.opacity(0.2))
                    .clipShape(Capsule())
                    .foregroundColor(.white)
                    .padding(.top, 24)
            }
            .padding()
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
