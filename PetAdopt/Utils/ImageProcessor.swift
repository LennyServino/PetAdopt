//
//  ImageProcessor.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Compresión y decodificación de las fotos de mascotas.
//
//  Decisión técnica: las fotos se guardan como JPEG comprimido en Base64
//  dentro del documento de Firestore (Firebase Storage exige el plan Blaze).
//  Al reducirlas a 600 px y calidad 0.5 pesan ~40-80 KB, muy por debajo
//  del límite de 1 MB por documento.
//

import UIKit

enum ImageProcessor {
    private static let cache = NSCache<NSString, UIImage>()

    /// Redimensiona la imagen (lado mayor = maxDimension), la comprime a JPEG
    /// y la devuelve como texto Base64 listo para guardar en Firestore.
    static func compressedBase64(from data: Data,
                                 maxDimension: CGFloat = 600,
                                 quality: CGFloat = 0.5) -> String? {
        guard let image = UIImage(data: data) else { return nil }

        let longestSide = max(image.size.width, image.size.height)
        let scale = min(1, maxDimension / longestSide)
        let targetSize = CGSize(width: (image.size.width * scale).rounded(),
                                height: (image.size.height * scale).rounded())

        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        let resized = UIGraphicsImageRenderer(size: targetSize, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }

        return resized.jpegData(compressionQuality: quality)?.base64EncodedString()
    }

    /// Convierte Base64 a UIImage, con caché en memoria para no decodificar
    /// la misma imagen en cada redibujado del grid.
    static func image(fromBase64 base64: String) -> UIImage? {
        let key = base64 as NSString
        if let cached = cache.object(forKey: key) {
            return cached
        }
        guard let data = Data(base64Encoded: base64),
              let image = UIImage(data: data) else { return nil }
        cache.setObject(image, forKey: key)
        return image
    }
}
