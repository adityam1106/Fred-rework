import CoreHaptics
import Foundation
import UIKit

protocol HapticsServicing {
    @MainActor
    func playSuccess()

    @MainActor
    func playSelection()
}

struct HapticsService: HapticsServicing {
    @MainActor
    func playSuccess() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    @MainActor
    func playSelection() {
        UISelectionFeedbackGenerator().selectionChanged()
    }
}
