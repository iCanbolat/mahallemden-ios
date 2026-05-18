import Foundation

enum AppBuildConfiguration: String {
    case debug = "Debug"
    case staging = "Staging"
    case release = "Release"

    static var current: AppBuildConfiguration {
        #if STAGING
        return .staging
        #elseif DEBUG
        return .debug
        #else
        return .release
        #endif
    }

    var badgeTitle: String {
        switch self {
        case .debug:
            return "Debug Build"
        case .staging:
            return "Staging Build"
        case .release:
            return "Release Build"
        }
    }
}