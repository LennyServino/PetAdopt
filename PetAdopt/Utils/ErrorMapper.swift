//
//  ErrorMapper.swift
//  PetAdopt
//  Created by Lenny Servino on 10/09/1405 AP.
//  Convierte los errores de Firebase en mensajes claros en español.
//

import Foundation
import FirebaseAuth
import FirebaseFirestore

/// Errores propios de la app.
enum AppError: LocalizedError {
    case imageProcessingFailed
    case alreadyApplied
    case petNotAvailable

    var errorDescription: String? {
        switch self {
        case .imageProcessingFailed:
            return "No se pudo procesar la imagen seleccionada. Intenta con otra foto."
        case .alreadyApplied:
            return "Ya enviaste una solicitud para esta mascota."
        case .petNotAvailable:
            return "Esta mascota ya no está disponible para adopción."
        }
    }
}

enum ErrorMapper {
    static func message(for error: Error) -> String {
        if let appError = error as? AppError {
            return appError.errorDescription ?? appError.localizedDescription
        }

        let nsError = error as NSError

        // Errores de Firebase Auth (login / registro)
        if nsError.domain == AuthErrorDomain,
           let code = AuthErrorCode.Code(rawValue: nsError.code) {
            switch code {
            case .invalidEmail:
                return "El formato del correo no es válido."
            case .emailAlreadyInUse:
                return "Ya existe una cuenta registrada con este correo."
            case .weakPassword:
                return "La contraseña es muy débil. Usa al menos 6 caracteres."
            case .wrongPassword, .userNotFound, .invalidCredential:
                return "Correo o contraseña incorrectos."
            case .userDisabled:
                return "Esta cuenta fue deshabilitada."
            case .tooManyRequests:
                return "Demasiados intentos. Espera unos minutos e inténtalo de nuevo."
            case .networkError:
                return "Sin conexión a internet. Verifica tu red e inténtalo de nuevo."
            case .internalError where nsError.localizedDescription.contains("INVALID_LOGIN_CREDENTIALS"):
                // Con la protección contra enumeración de correos activa,
                // Firebase devuelve este error genérico.
                return "Correo o contraseña incorrectos."
            default:
                break
            }
        }

        // Errores de Firestore
        if nsError.domain == FirestoreErrorDomain,
           let code = FirestoreErrorCode.Code(rawValue: nsError.code) {
            switch code {
            case .permissionDenied:
                return "No tienes permisos para realizar esta acción. Revisa las reglas de Firestore."
            case .unavailable:
                return "El servicio no está disponible. Revisa tu conexión."
            case .notFound:
                return "El registro ya no existe."
            default:
                break
            }
        }

        return nsError.localizedDescription
    }
}
