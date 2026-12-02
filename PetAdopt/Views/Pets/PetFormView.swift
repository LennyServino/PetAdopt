//
//  PetFormView.swift
//  PetAdopt
//  Created by Lenny Servino on 11/09/1405 AP.
//  Formulario (Form + Section) para dar de alta o editar una mascota.
//  Incluye selección de foto con PhotosPicker.
//

import SwiftUI
import PhotosUI

struct PetFormView: View {
    @StateObject private var viewModel: PetFormViewModel
    @State private var photoItem: PhotosPickerItem?
    @Environment(\.dismiss) private var dismiss

    init(rescuer: AppUser, pet: Pet? = nil) {
        _viewModel = StateObject(wrappedValue: PetFormViewModel(rescuer: rescuer, pet: pet))
    }

    var body: some View {
        NavigationStack {
            Form {
                photoSection

                Section {
                    TextField("Nombre *", text: $viewModel.name)
                        .textInputAutocapitalization(.words)
                    FieldError(viewModel.nameError)

                    Picker("Tipo", selection: $viewModel.type) {
                        ForEach(PetType.allCases) { type in
                            Text("\(type.emoji) \(type.displayName)").tag(type)
                        }
                    }

                    TextField("Raza (opcional)", text: $viewModel.breed)
                        .textInputAutocapitalization(.words)

                    Picker("Sexo", selection: $viewModel.sex) {
                        ForEach(PetSex.allCases) { sex in
                            Text(sex.displayName).tag(sex)
                        }
                    }
                    .pickerStyle(.segmented)

                    Picker("Tamaño", selection: $viewModel.size) {
                        ForEach(PetSize.allCases) { size in
                            Text(size.displayName).tag(size)
                        }
                    }
                } header: {
                    Text("Información básica")
                }

                Section {
                    Stepper("Años: \(viewModel.years)", value: $viewModel.years, in: 0...30)
                    Stepper("Meses: \(viewModel.months)", value: $viewModel.months, in: 0...11)
                } header: {
                    Text("Edad aproximada *")
                } footer: {
                    FieldError(viewModel.ageError)
                }

                Section("Salud") {
                    Toggle("Vacunado", isOn: $viewModel.isVaccinated)
                    Toggle("Esterilizado", isOn: $viewModel.isSterilized)
                }

                Section {
                    TextField("Cómo fue rescatada, su carácter, cuidados especiales...",
                              text: $viewModel.story,
                              axis: .vertical)
                        .lineLimit(4...10)
                } header: {
                    Text("Historia *")
                } footer: {
                    FieldError(viewModel.storyError)
                }

                if viewModel.isEditing {
                    Section {
                        Picker("Estado", selection: $viewModel.status) {
                            ForEach(PetStatus.allCases) { status in
                                Text(status.displayName).tag(status)
                            }
                        }
                        .pickerStyle(.segmented)
                    } header: {
                        Text("Estado de la publicación")
                    } footer: {
                        Text("Las mascotas adoptadas no aparecen en el catálogo.")
                    }
                }
            }
            .navigationTitle(viewModel.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                        .disabled(viewModel.isSaving)
                }
                ToolbarItem(placement: .confirmationAction) {
                    if viewModel.isSaving {
                        ProgressView()
                    } else {
                        Button("Guardar") {
                            Task {
                                if await viewModel.save() { dismiss() }
                            }
                        }
                        .fontWeight(.semibold)
                        .disabled(viewModel.isProcessingPhoto)
                    }
                }
            }
            .onChange(of: photoItem) { item in
                Task { await viewModel.processPhoto(item) }
            }
            .interactiveDismissDisabled(viewModel.isSaving)
            .appAlert($viewModel.alert)
        }
    }

    // MARK: - Foto

    private var photoSection: some View {
        Section {
            HStack {
                Spacer()
                PetImageView(base64: viewModel.photoBase64, type: viewModel.type, emojiSize: 64)
                    .frame(width: 180, height: 180)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .overlay {
                        if viewModel.isProcessingPhoto {
                            ProgressView()
                                .padding()
                                .background(.ultraThinMaterial)
                                .clipShape(Circle())
                        }
                    }
                Spacer()
            }
            .listRowBackground(Color.clear)

            PhotosPicker(selection: $photoItem, matching: .images) {
                Label(viewModel.photoBase64 == nil ? "Seleccionar foto" : "Cambiar foto",
                      systemImage: "photo.on.rectangle.angled")
            }

            if viewModel.photoBase64 != nil {
                Button(role: .destructive) {
                    viewModel.removePhoto()
                    photoItem = nil
                } label: {
                    Label("Quitar foto", systemImage: "trash")
                }
            }
        } header: {
            Text("Foto")
        } footer: {
            Text("Opcional. La foto se comprime antes de guardarse.")
        }
    }
}
