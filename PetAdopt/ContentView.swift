//
//  ContentView.swift
//  PetAdopt
//
//  Created by Lenny Servino on 10/09/1405 AP.
//
//  Vista raíz: decide qué pantalla mostrar según el estado de la sesión.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var session: SessionViewModel

    var body: some View {
        ZStack {
            switch session.state {
            case .loading:
                SplashView()
                    .transition(.opacity)
            case .signedOut:
                LoginView()
                    .transition(.opacity)
            case .signedIn:
                if let user = session.currentUser {
                    MainTabView(user: user)
                        .transition(.opacity)
                } else {
                    SplashView()
                }
            }
        }
        .animation(.easeInOut, value: session.state)
        .appAlert($session.alert)
    }
}
