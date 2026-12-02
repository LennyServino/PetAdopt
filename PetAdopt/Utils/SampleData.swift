//
//  SampleData.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Mascotas de ejemplo para poblar el catálogo durante las pruebas.
//  Se publican a nombre del rescatista que pulsa el botón.
//

import Foundation

enum SampleData {
    static func pets(for rescuer: AppUser) -> [Pet] {
        let now = Date()
        return [
            Pet(name: "Max", type: .dog, breed: "Beagle", sex: .male, size: .medium,
                ageInMonths: 30,
                story: "Lo encontramos deambulando cerca de un mercado. Es juguetón, cariñoso y se lleva muy bien con niños.",
                isVaccinated: true, isSterilized: true,
                rescuerId: rescuer.id, rescuerName: rescuer.name,
                createdAt: now),
            Pet(name: "Luna", type: .cat, breed: "Atigrada", sex: .female, size: .small,
                ageInMonths: 8,
                story: "Rescatada de una caja junto a sus hermanos. Es tranquila, curiosa y le encanta dormir al sol.",
                isVaccinated: true, isSterilized: false,
                rescuerId: rescuer.id, rescuerName: rescuer.name,
                createdAt: now.addingTimeInterval(-60)),
            Pet(name: "Rocky", type: .dog, breed: "Pastor australiano", sex: .male, size: .large,
                ageInMonths: 14,
                story: "Llegó con una patita lastimada que ya sanó por completo. Tiene mucha energía y necesita un patio para correr.",
                isVaccinated: true, isSterilized: true,
                rescuerId: rescuer.id, rescuerName: rescuer.name,
                createdAt: now.addingTimeInterval(-120)),
            Pet(name: "Kiwi", type: .bird, breed: "Perico australiano", sex: .female, size: .small,
                ageInMonths: 12,
                story: "Fue entregada por una familia que se mudó al extranjero. Es muy sociable y silba cuando escucha música.",
                isVaccinated: false, isSterilized: false,
                rescuerId: rescuer.id, rescuerName: rescuer.name,
                createdAt: now.addingTimeInterval(-180)),
            Pet(name: "Copito", type: .other, breed: "Conejo enano", sex: .male, size: .small,
                ageInMonths: 6,
                story: "Lo rescatamos de un parque. Es dócil, come verduras frescas y busca un hogar tranquilo.",
                isVaccinated: false, isSterilized: false,
                rescuerId: rescuer.id, rescuerName: rescuer.name,
                createdAt: now.addingTimeInterval(-240))
        ]
    }
}
