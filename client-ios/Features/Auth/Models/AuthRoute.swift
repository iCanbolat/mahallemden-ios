// MARK: - AuthRoute
// Typed navigation destinations used by the AuthFlowView NavigationStack.
enum AuthRoute: Hashable {
    case otpVerify(phoneNumber: String)
    case signUp(phoneNumber: String, otp: String)
}
