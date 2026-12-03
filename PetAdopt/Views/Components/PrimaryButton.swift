//
//  PrimaryButton.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Botón principal en forma de cápsula. Muestra un spinner mientras
//  `isLoading` es true y se deshabilita para evitar doble envío.
//

import SwiftUI

struct PrimaryButton: View {
    let title: String
    var systemImage: String? = nil
    var isLoading = false
    var isDisabled = false
    var color: Color = Theme.primary
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                } else if let systemImage {
                    Image(systemName: systemImage)
                }
                Text(isLoading ? "Procesando..." : title)
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .foregroundColor(.white)
            .background(color.opacity(isLoading || isDisabled ? 0.6 : 1))
            .clipShape(Capsule())
        }
        .disabled(isLoading || isDisabled)
    }
}
