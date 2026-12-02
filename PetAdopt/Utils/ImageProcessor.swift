//
//  ImageProcessor.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Convierte las fotos guardadas en Base64 a UIImage, con caché en memoria
//  para no decodificar la misma imagen en cada redibujado del grid.
//

import UIKit

enum ImageProcessor {
    private static let cache = NSCache<NSString, UIImage>()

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
