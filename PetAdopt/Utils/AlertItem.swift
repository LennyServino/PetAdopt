//
//  AlertItem.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Modelo de alerta que publican los ViewModels y que las vistas
//  muestran con el modificador `.appAlert(_:)`.
//

import SwiftUI

struct AlertItem: Identifiable {
    let id = UUID()
    let title: String
    let message: String

    static func error(_ error: Error) -> AlertItem {
        AlertItem(title: "Ocurrió un error", message: ErrorMapper.message(for: error))
    }

    static func warning(_ message: String) -> AlertItem {
        AlertItem(title: "Revisa la información", message: message)
    }

    static func success(_ message: String, title: String = "¡Listo!") -> AlertItem {
        AlertItem(title: title, message: message)
    }
}

extension View {
    /// Muestra una alerta cada vez que `item` deja de ser nil.
    func appAlert(_ item: Binding<AlertItem?>) -> some View {
        alert(
            item.wrappedValue?.title ?? "",
            isPresented: Binding(
                get: { item.wrappedValue != nil },
                set: { isPresented in
                    if !isPresented { item.wrappedValue = nil }
                }
            ),
            presenting: item.wrappedValue
        ) { _ in
            Button("Aceptar", role: .cancel) {}
        } message: { alert in
            Text(alert.message)
        }
    }
}
