import Foundation

protocol TokenStore: Sendable {
    func readRefreshToken() throws -> String?
    func saveRefreshToken(_ token: String) throws
    func clearRefreshToken() throws
}