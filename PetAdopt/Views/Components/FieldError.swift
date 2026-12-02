//
//  FieldError.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Mensaje de validación en rojo para campos dentro de un Form.
//  No muestra nada si el mensaje es nil.
//

import SwiftUI

struct FieldError: View {
    let message: String?

    init(_ message: String?) {
        self.message = message
    }

    var body: some View {
        if let message {
            Label(message, systemImage: "exclamationmark.circle")
                .font(.caption)
                .foregroundColor(.red)
        }
    }
}
