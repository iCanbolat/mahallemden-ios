import Foundation

// MARK: - Validators
// Pure-function validators. No side effects; consumed by ViewModels and views
// to drive enabled/disabled states and inline error messages.
enum Validators {

    // MARK: - Phone
    /// Accepts Turkish mobile numbers in any normalised form:
    /// 5XXXXXXXXX (10 digits), 05XXXXXXXXX (11), 905XXXXXXXXX (12)
    static func isValidTurkishPhone(_ value: String) -> Bool {
        let d = value.filter(\.isNumber)
        switch d.count {
        case 10: return d.hasPrefix("5")
        case 11: return d.hasPrefix("05")
        case 12: return d.hasPrefix("90") && d.dropFirst(2).hasPrefix("5")
        default: return false
        }
    }

    /// Returns the number in E.164 format, e.g. "+905551234567"
    static func normalizedTurkishPhone(_ value: String) -> String {
        let d = value.filter(\.isNumber)
        switch d.count {
        case 10 where d.hasPrefix("5"):
            return "+90\(d)"
        case 11 where d.hasPrefix("0"):
            return "+90\(d.dropFirst())"
        case 12 where d.hasPrefix("90"):
            return "+\(d)"
        default:
            return value
        }
    }

    // MARK: - OTP
    static func isValidOTP(_ value: String, length: Int = 6) -> Bool {
        value.filter(\.isNumber).count == length
    }

    // MARK: - Display Name
    static func isValidDisplayName(_ value: String) -> Bool {
        let t = value.trimmingCharacters(in: .whitespaces)
        return (2...80).contains(t.count)
    }

    // MARK: - Email (optional)
    static func isValidEmail(_ value: String) -> Bool {
        let pattern = #"^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$"#
        return value.range(of: pattern, options: .regularExpression) != nil
    }

    // MARK: - Password
    static func isValidPassword(_ value: String) -> Bool {
        value.count >= 8
    }
}
