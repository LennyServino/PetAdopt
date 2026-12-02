//
//  AdoptionFormView.swift
//  PetAdopt
//  Created by Lenny Servino on 11/09/1405 AP.
//  Formulario de adopción (basado en el prototipo): encabezado con la
//  mascota, datos personales, evaluación y compromiso.
//

import SwiftUI

struct AdoptionFormView: View {
    @StateObject private var viewModel: AdoptionFormViewModel
    @Environment(\.dismiss) private var dismiss
    private let onSubmitted: () -> Void

    init(pet: Pet, user: AppUser, onSubmitted: @escaping () -> Void = {}) {
        _viewModel = StateObject(wrappedValue: AdoptionFormViewModel(pet: pet, user: user))
        self.onSubmitted = onSubmitted
    }

    private var pet: Pet { viewModel.pet }

    var body: some View {
        NavigationStack {
            Form {
                petHeader
                personalSection
                evaluationSection
                commitmentSection
                submitSection
            }
            .navigationTitle("Formulario de adopción")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                        .disabled(viewModel.isSubmitting)
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .interactiveDismissDisabled(viewModel.isSubmitting)
            .appAlert($viewModel.alert)
        }
    }

    // MARK: - Secciones

    private var petHeader: some View {
        Section {
            HStack(spacing: 16) {
                PetImageView(base64: pet.photoBase64, type: pet.type, emojiSize: 36)
                    .frame(width: 84, height: 84)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                VStack(alignment: .leading, spacing: 4) {
                    Text(pet.name)
                        .font(.title3.bold())
                    Text("Edad: \(pet.ageText)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text("Raza: \(pet.displayBreed)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.vertical, 4)
        }
    }

    private var personalSection: some View {
        Section {
            HStack {
                TextField("Nombre *", text: $viewModel.firstName)
                    .textInputAutocapitalization(.words)
                Divider()
                TextField("Apellido *", text: $viewModel.lastName)
                    .textInputAutocapitalization(.words)
            }
            FieldError(viewModel.firstNameError ?? viewModel.lastNameError)

            TextField("Dirección *", text: $viewModel.address, axis: .vertical)
                .lineLimit(1...3)
            FieldError(viewModel.addressError)

            TextField("Teléfono *", text: $viewModel.phone)
                .keyboardType(.phonePad)
            FieldError(viewModel.phoneError)
        } header: {
            Text("Datos personales")
        } footer: {
            Text("Precargamos los datos de tu perfil; puedes modificarlos.")
        }
    }

    private var evaluationSection: some View {
        Section {
            Picker("Tipo de vivienda", selection: $viewModel.housingType) {
                ForEach(HousingType.allCases) { type in
                    Text(type.displayName).tag(type)
                }
            }

            Toggle("¿Tienes otras mascotas?", isOn: $viewModel.hasOtherPets)

            TextField("Experiencia con mascotas *", text: $viewModel.experience, axis: .vertical)
                .lineLimit(3...6)
            FieldError(viewModel.experienceError)

            TextField("¿Por qué deseas adoptar a \(pet.name)? *", text: $viewModel.reason, axis: .vertical)
                .lineLimit(3...6)
            FieldError(viewModel.reasonError)
        } header: {
            Text("Evaluación")
        }
    }

    private var commitmentSection: some View {
        Section {
            Toggle(isOn: $viewModel.acceptsCommitment) {
                Text("Me comprometo a brindarle alimentación, atención veterinaria y un hogar seguro.")
                    .font(.subheadline)
            }
            FieldError(viewModel.commitmentError)
        }
    }

    private var submitSection: some View {
        Section {
            PrimaryButton(title: "Enviar solicitud",
                          systemImage: "paperplane.fill",
                          isLoading: viewModel.isSubmitting) {
                Task {
                    if await viewModel.submit() {
                        onSubmitted()
                        dismiss()
                    }
                }
            }
        }
        .listRowBackground(Color.clear)
        .listRowInsets(EdgeInsets())
    }
}
