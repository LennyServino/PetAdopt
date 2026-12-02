//
//  PetCardView.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Tarjeta del grid: foto, nombre, edad y raza (como en el prototipo).
//

import SwiftUI

struct PetCardView: View {
    let pet: Pet

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            PetImageView(base64: pet.photoBase64, type: pet.type)
                .frame(height: 150)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(pet.name)
                        .font(.headline)
                        .foregroundColor(Theme.primary)
                        .lineLimit(1)
                    Spacer(minLength: 4)
                    Text(pet.type.emoji)
                }
                Text("Edad: \(pet.ageText)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                Text("Raza: \(pet.displayBreed)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            .padding(12)
        }
        .cardStyle()
        .accessibilityElement(children: .combine)
    }
}
