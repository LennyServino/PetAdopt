//
//  RequestCardView.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Componentes compartidos de las listas de solicitudes:
//  tarjeta azul (como en el prototipo) y Picker de filtro por estado.
//

import SwiftUI

struct RequestCardView: View {
    let request: AdoptionRequest
    let subtitle: String

    var body: some View {
        HStack(spacing: 14) {
            PetImageView(base64: request.petPhotoBase64, type: request.petType, emojiSize: 30)
                .frame(width: 72, height: 72)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            VStack(alignment: .leading, spacing: 6) {
                Text(request.petName)
                    .font(.headline)
                    .foregroundColor(.white)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.85))
                    .lineLimit(1)
                RequestStatusBadge(status: request.status)
            }

            Spacer(minLength: 0)

            Image(systemName: "chevron.right")
                .foregroundColor(.white.opacity(0.7))
        }
        .padding(12)
        .background(Theme.primary)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: .black.opacity(0.12), radius: 6, x: 0, y: 3)
        .accessibilityElement(children: .combine)
    }
}

/// Picker segmentado: Todas / Pendientes / Aprobadas / Rechazadas.
struct RequestFilterPicker: View {
    @Binding var selection: RequestStatus?

    init(selection: Binding<RequestStatus?>) {
        _selection = selection
    }

    var body: some View {
        Picker("Estado", selection: $selection) {
            Text("Todas").tag(RequestStatus?.none)
            ForEach(RequestStatus.allCases) { status in
                Text(status.pluralName).tag(RequestStatus?.some(status))
            }
        }
        .pickerStyle(.segmented)
    }
}
