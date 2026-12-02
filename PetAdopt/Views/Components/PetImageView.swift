//
//  PetImageView.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Muestra la foto de la mascota (Base64) o, si no tiene,
//  un fondo degradado con el emoji de su tipo.
//  El tamaño lo define quien la usa con .frame(...).
//

import SwiftUI

struct PetImageView: View {
    let base64: String?
    let type: PetType
    var emojiSize: CGFloat

    @State private var image: UIImage?

    init(base64: String?, type: PetType, emojiSize: CGFloat = 44) {
        self.base64 = base64
        self.type = type
        self.emojiSize = emojiSize
    }

    var body: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [Theme.primary.opacity(0.25), Theme.primary.opacity(0.55)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay {
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                } else {
                    Text(type.emoji)
                        .font(.system(size: emojiSize))
                }
            }
            .clipped()
            .task(id: base64) {
                image = base64.flatMap { ImageProcessor.image(fromBase64: $0) }
            }
            .accessibilityHidden(true)
    }
}
