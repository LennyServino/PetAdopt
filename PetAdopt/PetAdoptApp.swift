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

    init() {
        // Lee GoogleService-Info.plist e inicializa el SDK de Firebase.
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
