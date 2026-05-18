import Foundation

actor TokenRefreshCoordinator {
    private var inFlightTask: Task<AuthSession, Error>?

    func refresh(using operation: @escaping @Sendable () async throws -> AuthSession) async throws -> AuthSession {
        if let inFlightTask {
            return try await inFlightTask.value
        }

        let task = Task {
            try await operation()
        }

        inFlightTask = task
        defer { inFlightTask = nil }
        return try await task.value
    }
}