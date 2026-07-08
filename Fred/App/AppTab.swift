import SwiftUI

enum AppTab: String, CaseIterable, Hashable, Identifiable {
    case home
    case lessons
    case wallet
    case rewards
    case childProfile

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home:
            "Home"
        case .lessons:
            "Lessons"
        case .wallet:
            "Wallet"
        case .rewards:
            "Rewards"
        case .childProfile:
            "Profile"
        }
    }

    var symbolName: String {
        switch self {
        case .home:
            "house.fill"
        case .lessons:
            "play.rectangle.fill"
        case .wallet:
            "creditcard.fill"
        case .rewards:
            "star.circle.fill"
        case .childProfile:
            "person.crop.circle.fill"
        }
    }
}
