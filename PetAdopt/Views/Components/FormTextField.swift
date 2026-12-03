//
//  FormTextField.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Campo de texto con etiqueta, ícono y mensaje de validación,
//  con el estilo del prototipo.
//

import SwiftUI

struct FormTextField: View {
    let title: String
    var placeholder: String = ""
    @Binding var text: String
    var systemImage: String? = nil
    var keyboard: UIKeyboardType = .default
    var isSecure = false
    var autocapitalization: TextInputAutocapitalization = .sentences
    var error: String? = nil

    @State private var isRevealed = false

    init(title: String,
         placeholder: String = "",
         text: Binding<String>,
         systemImage: String? = nil,
         keyboard: UIKeyboardType = .default,
         isSecure: Bool = false,
         autocapitalization: TextInputAutocapitalization = .sentences,
         error: String? = nil) {
        self.title = title
        self.placeholder = placeholder
        self._text = text
        self.systemImage = systemImage
        self.keyboard = keyboard
        self.isSecure = isSecure
        self.autocapitalization = autocapitalization
        self.error = error
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.footnote.weight(.semibold))
                .foregroundColor(Theme.primary)

            HStack(spacing: 10) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .foregroundColor(.secondary)
                        .frame(width: 20)
                }

                Group {
                    if isSecure && !isRevealed {
                        SecureField(placeholder, text: $text)
                    } else {
                        TextField(placeholder, text: $text)
                    }
                }
                .keyboardType(keyboard)
                .textInputAutocapitalization(isSecure ? .never : autocapitalization)
                .autocorrectionDisabled(isSecure || keyboard == .emailAddress)

                if isSecure {
                    Button {
                        isRevealed.toggle()
                    } label: {
                        Image(systemName: isRevealed ? "eye.slash" : "eye")
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(isRevealed ? "Ocultar contraseña" : "Mostrar contraseña")
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(error == nil ? Color.clear : Color.red, lineWidth: 1)
            )

            if let error {
                Label(error, systemImage: "exclamationmark.circle")
                    .font(.caption)
                    .foregroundColor(.red)
            }
        }
    }
}
