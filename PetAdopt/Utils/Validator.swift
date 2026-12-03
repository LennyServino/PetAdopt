//
//  Validator.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Validaciones reutilizables para los formularios.
//  Cada función devuelve el mensaje de error o nil si el valor es válido.
//

import Foundation

enum Validator {
    static let minimumPasswordLength = 6

    static func isBlank(_ value: String) -> Bool {
        value.trimmed.isEmpty
    }

    static func isValidEmail(_ value: String) -> Bool {
        let pattern = #"^[A-Z0-9a-z._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$"#
        return value.trimmed.range(of: pattern, options: .regularExpression) != nil
    }

    static func isValidPhone(_ value: String) -> Bool {
        let digits = value.filter(\.isNumber)
        return (8...15).contains(digits.count)
    }

    // MARK: - Mensajes de error

    static func requiredError(_ value: String) -> String? {
        isBlank(value) ? "Este campo es obligatorio." : nil
    }

    static func emailError(_ value: String) -> String? {
        if isBlank(value) { return "El correo es obligatorio." }
        if !isValidEmail(value) { return "Ingresa un correo válido (ej. nombre@correo.com)." }
        return nil
    }

    static func passwordError(_ value: String) -> String? {
        if value.isEmpty { return "La contraseña es obligatoria." }
        if value.count < minimumPasswordLength {
            return "La contraseña debe tener al menos \(minimumPasswordLength) caracteres."
        }
        return nil
    }

    static func phoneError(_ value: String) -> String? {
        if isBlank(value) { return "El teléfono es obligatorio." }
        if !isValidPhone(value) { return "Ingresa un teléfono válido (mínimo 8 dígitos)." }
        return nil
    }
}

extension String {
    var trimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
