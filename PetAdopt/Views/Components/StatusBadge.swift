//
//  StatusBadge.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Etiquetas de color para mostrar estados.
//

import SwiftUI

/// Estado de la mascota: Disponible / Adoptado.
struct PetStatusBadge: View {
    let status: PetStatus

    var body: some View {
        Text(status.displayName)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .foregroundColor(.white)
            .background(status.color)
            .clipShape(Capsule())
    }
}

/// Estado de la solicitud: Pendiente / Aprobada / Rechazada.
struct RequestStatusBadge: View {
    let status: RequestStatus

    var body: some View {
        Label(status.displayName, systemImage: status.systemImage)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .foregroundColor(status.badgeForeground)
            .background(status.badgeBackground)
            .clipShape(Capsule())
    }
}
