import Foundation
import Observation

@Observable @MainActor
final class OTPVerifyViewModel {
    let phoneNumber: String
    var otpCode: String = ""
    var isLoading: Bool = false
    var errorMessage: String?

    init(phoneNumber: String) {
        self.phoneNumber = phoneNumber
    }

    var isOTPComplete: Bool {
        Validators.isValidOTP(otpCode, length: 6)
    }

    /// Verifies OTP via AuthManager.login. Returns true on success,
    /// false on failure (errorMessage is set).
    func verify(authManager: AuthManager) async -> Bool {
        guard isOTPComplete else { return false }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            try await authManager.login(phoneNumber: phoneNumber, otp: otpCode)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    /// Re-sends OTP to the same phone number.
    func resendOTP(authManager: AuthManager) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            try await authManager.sendOTP(phoneNumber: phoneNumber)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
