import Foundation
import LocalAuthentication

/// Prepares Face ID / Touch ID / device passcode protection for the personal Wallet archive.
enum BiometricAuthService {
    static var biometryLabel: String {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            return "Passcode"
        }
        switch context.biometryType {
        case .faceID: return "Face ID"
        case .touchID: return "Touch ID"
        case .opticID: return "Optic ID"
        default: return "Passcode"
        }
    }

    static var biometrySymbolName: String {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            return "lock.shield"
        }
        switch context.biometryType {
        case .faceID: return "faceid"
        case .touchID: return "touchid"
        case .opticID: return "opticid"
        default: return "lock.shield"
        }
    }

    static func authenticate(reason: String) async -> (succeeded: Bool, errorMessage: String?) {
        let context = LAContext()
        var authError: NSError?

        let policy: LAPolicy = context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &authError)
            ? .deviceOwnerAuthentication
            : .deviceOwnerAuthenticationWithBiometrics

        guard context.canEvaluatePolicy(policy, error: &authError) else {
            return (false, authError?.localizedDescription ?? "Device authentication is not configured on this device.")
        }

        do {
            let success = try await context.evaluatePolicy(policy, localizedReason: reason)
            return (success, nil)
        } catch {
            return (false, error.localizedDescription)
        }
    }
}
