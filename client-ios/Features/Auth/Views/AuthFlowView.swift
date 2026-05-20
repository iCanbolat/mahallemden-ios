import SwiftUI

// MARK: - AuthFlowView
// NavigationStack–based phone auth flow coordinator.
// Shown when the user chooses "Telefon ile devam et" in AuthMethodSheet.
// Routes: SignInView → OTPVerifyView → (SignUpView for new users).
struct AuthFlowView: View {
    @Environment(RootCoordinator.self) private var coordinator
    @State private var path: [AuthRoute] = []

    var body: some View {
        NavigationStack(path: $path) {
            SignInView { phoneNumber in
                path.append(.otpVerify(phoneNumber: phoneNumber))
            }
            .navigationDestination(for: AuthRoute.self) { route in
                switch route {
                case .otpVerify(let phone):
                    OTPVerifyView(
                        phoneNumber: phone,
                        onSuccess: { coordinator.completeAuth() },
                        onNewUser: { otp in
                            path.append(.signUp(phoneNumber: phone, otp: otp))
                        }
                    )

                case .signUp(let phone, let otp):
                    SignUpView(phoneNumber: phone, otp: otp) {
                        coordinator.completeAuth()
                    }
                }
            }
        }
    }
}

#Preview {
    PreviewContainer {
        AuthFlowView()
            .environment(RootCoordinator())
    }
}

