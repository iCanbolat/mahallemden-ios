import Foundation
import Observation

@Observable @MainActor
final class SignUpViewModel {
    let phoneNumber: String
    let otp: String
    var displayName: String = ""
    var isLoading: Bool = false
    var errorMessage: String?

    init(phoneNumber: String, otp: String) {
        self.phoneNumber = phoneNumber
        self.otp = otp
    }

    var isFormValid: Bool {
        Validators.isValidDisplayName(displayName)
    }

    /// Completes registration. Returns true on success,
    /// false on failure (errorMessage is set).
    func register(authManager: AuthManager) async -> Bool {
        guard isFormValid else { return false }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            // Batch 05: mock path reuses the login endpoint to establish a session.
            try await authManager.login(phoneNumber: phoneNumber, otp: otp)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}
