import Foundation

// MARK: - PreviewFixtures
// Shared sample data for SwiftUI previews. Values are intentionally naive
// and cover happy-path display states only.
// Extend each namespace as new features are added.
enum PreviewFixtures {

    enum Auth {
        static let phoneNumber    = "+90 555 000 0000"
        static let email          = "ali@mahallemden.com"
        static let otpCode        = "1234"
    }

    enum Restaurant {
        static let id             = "rest-001"
        static let name           = "Çiftlik Döner"
        static let category       = "Döner & Kebap"
        static let rating         = 4.8
        static let reviewCount    = 312
        static let deliveryTime   = "25–35 dk"
        static let deliveryFee    = "₺12"
        static let minOrder       = "₺50"
        static let imageURL       = "https://example.com/restaurant.jpg"
    }

    enum Product {
        static let id             = "prod-001"
        static let name           = "Karışık Döner"
        static let description    = "Tavuk ve et karışımı döner, patates kızartması ve içecek ile birlikte sunulur."
        static let price          = 149.0
        static let imageURL       = "https://example.com/product.jpg"
    }

    enum Cart {
        static let itemCount      = 3
        static let subtotal       = 398.0
        static let deliveryFee    = 15.0
        static let total          = 413.0
    }

    enum User {
        static let displayName    = "Ali Yılmaz"
        static let address        = "Bağcılar Mah. Atatürk Cd. No:12/4, İstanbul"
        static let phone          = "+90 555 000 0000"
    }
}
