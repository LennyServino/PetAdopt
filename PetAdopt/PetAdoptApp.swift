//
//  PetAdoptApp.swift
//  PetAdopt
//
//  Created by Lenny Servino on 10/09/1405 AP.
//

import SwiftUI
import FirebaseCore

@main
struct PetAdoptApp: App {
    /// Estado de sesión compartido por toda la app.
    @StateObject private var session: SessionViewModel

    init() {
        // Lee GoogleService-Info.plist e inicializa el SDK de Firebase.
        // Debe ejecutarse antes de crear cualquier servicio de Firebase.
        FirebaseApp.configure()
        _session = StateObject(wrappedValue: SessionViewModel())
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(session)
        }
    }
}
