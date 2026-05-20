import Foundation
import Observation

@Observable @MainActor
final class SignInViewModel {
    var phoneNumber: String = ""
    var isLoading: Bool = false
    var errorMessage: String?

    var isPhoneValid: Bool {
        Validators.isValidTurkishPhone(phoneNumber)
    }

    var normalizedPhone: String {
        Validators.normalizedTurkishPhone(phoneNumber)
    }

    /// Sends an OTP to the phone number. Returns the normalised E.164 phone on success,
    /// nil on failure (errorMessage is set).
    func sendOTP(authManager: AuthManager) async -> String? {
        guard isPhoneValid else { return nil }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        let phone = normalizedPhone
        do {
            try await authManager.sendOTP(phoneNumber: phone)
            return phone
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }
}
