//
//  HomeViewModel.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Catálogo de mascotas disponibles en tiempo real, con filtro por tipo
//  (Picker) y búsqueda por nombre o raza (.searchable).
//

import Foundation
import FirebaseFirestore

/// Opciones del Picker de filtro: "Todos" + cada tipo de mascota.
enum PetTypeFilter: Hashable {
    case all
    case type(PetType)

    static var allCases: [PetTypeFilter] {
        [.all] + PetType.allCases.map { .type($0) }
    }

    var title: String {
        switch self {
        case .all: return "Todos"
        case .type(let type): return type.pluralName
        }
    }
}

final class HomeViewModel: ObservableObject {
    @Published private(set) var pets: [Pet] = []
    @Published var filter: PetTypeFilter = .all
    @Published var searchText = ""
    @Published private(set) var isLoading = false
    @Published private(set) var isLoadingSamples = false
    @Published var alert: AlertItem?

    private let petService: PetService
    private var listener: ListenerRegistration?

    init(petService: PetService = .shared) {
        self.petService = petService
    }

    deinit {
        listener?.remove()
    }

    // MARK: - Datos filtrados

    var filteredPets: [Pet] {
        let query = searchText.trimmed
        return pets.filter { pet in
            switch filter {
            case .all: break
            case .type(let type): if pet.type != type { return false }
            }
            guard !query.isEmpty else { return true }
            return pet.name.range(of: query, options: [.caseInsensitive, .diacriticInsensitive]) != nil
                || pet.breed.range(of: query, options: [.caseInsensitive, .diacriticInsensitive]) != nil
        }
    }

    var hasActiveFilters: Bool {
        filter != .all || !searchText.trimmed.isEmpty
    }

    // MARK: - Acciones

    /// Inicia el snapshot listener una sola vez; se elimina en deinit.
    func startListening() {
        guard listener == nil else { return }
        isLoading = true
        listener = petService.listenAvailablePets { [weak self] result in
            guard let self else { return }
            self.isLoading = false
            switch result {
            case .success(let pets):
                self.pets = pets
            case .failure(let error):
                self.alert = .error(error)
            }
        }
    }

    @MainActor
    func loadSamplePets(for rescuer: AppUser) async {
        isLoadingSamples = true
        defer { isLoadingSamples = false }

        do {
            for pet in SampleData.pets(for: rescuer) {
                try await petService.createPet(pet)
            }
        } catch {
            alert = .error(error)
        }
    }
}
