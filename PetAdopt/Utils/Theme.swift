//
//  Theme.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Colores y estilos compartidos, basados en el prototipo (tono azul acero).
//

import SwiftUI

enum Theme {
    static let primary = Color(red: 0.404, green: 0.588, blue: 0.690)      // #6796B0
    static let primaryDark = Color(red: 0.255, green: 0.431, blue: 0.537)  // #416E89
    static let background = Color(.systemGroupedBackground)
    static let card = Color(.secondarySystemGroupedBackground)
    static let cornerRadius: CGFloat = 16

    static let headerGradient = LinearGradient(
        colors: [primary, primaryDark],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// MARK: - Estilo de tarjeta

struct CardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Theme.card)
            .clipShape(RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous))
            .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 4)
    }
}

extension View {
    func cardStyle() -> some View {
        modifier(CardStyle())
    }
}

// MARK: - Colores de estados (badges)

extension RequestStatus {
    var badgeBackground: Color {
        switch self {
        case .pending: return Color(red: 1.00, green: 0.90, blue: 0.55)
        case .approved: return Color(red: 0.72, green: 0.89, blue: 0.62)
        case .rejected: return Color(red: 0.95, green: 0.55, blue: 0.55)
        }
    }

    var badgeForeground: Color {
        switch self {
        case .pending: return Color(red: 0.55, green: 0.42, blue: 0.00)
        case .approved: return Color(red: 0.13, green: 0.40, blue: 0.10)
        case .rejected: return Color(red: 0.50, green: 0.05, blue: 0.05)
        }
    }
}

extension PetStatus {
    var color: Color {
        switch self {
        case .available: return .green
        case .adopted: return .gray
        }
    }
}
