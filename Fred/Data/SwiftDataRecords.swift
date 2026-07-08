import Foundation
import SwiftData

@Model
final class ParentAccountRecord {
    @Attribute(.unique) var id: UUID
    var displayName: String
    var childProfileID: UUID
    var createdAt: Date

    init(id: UUID, displayName: String, childProfileID: UUID, createdAt: Date) {
        self.id = id
        self.displayName = displayName
        self.childProfileID = childProfileID
        self.createdAt = createdAt
    }
}

@Model
final class ChildProfileRecord {
    @Attribute(.unique) var id: UUID
    var preferredName: String
    var age: Int
    var stageRawValue: String
    var weeklyLimitCents: Int

    init(id: UUID, preferredName: String, age: Int, stageRawValue: String, weeklyLimitCents: Int) {
        self.id = id
        self.preferredName = preferredName
        self.age = age
        self.stageRawValue = stageRawValue
        self.weeklyLimitCents = weeklyLimitCents
    }
}

@Model
final class LearningProgressRecord {
    @Attribute(.unique) var id: UUID
    var xp: Int
    var level: Int
    var xpForNextLevel: Int

    init(id: UUID = UUID(uuidString: "11C2414A-F772-41FD-9EB8-F698F958E2B8")!, xp: Int, level: Int, xpForNextLevel: Int) {
        self.id = id
        self.xp = xp
        self.level = level
        self.xpForNextLevel = xpForNextLevel
    }
}

@Model
final class WalletSnapshotRecord {
    @Attribute(.unique) var id: UUID
    var readyToSpendCents: Int
    var savedCents: Int
    var lockedCents: Int
    var allowanceDay: String

    init(id: UUID = UUID(), readyToSpendCents: Int, savedCents: Int, lockedCents: Int, allowanceDay: String) {
        self.id = id
        self.readyToSpendCents = readyToSpendCents
        self.savedCents = savedCents
        self.lockedCents = lockedCents
        self.allowanceDay = allowanceDay
    }
}

@Model
final class LessonRecord {
    @Attribute(.unique) var id: UUID
    var title: String
    var childSummary: String
    var durationMinutes: Int
    var rewardCents: Int
    var xpReward: Int = 0
    var symbolName: String
    var accentName: String
    var isCompleted: Bool
    var quizStateRawValue: String
    var sortIndex: Int = 0

    init(
        id: UUID,
        title: String,
        childSummary: String,
        durationMinutes: Int,
        rewardCents: Int,
        xpReward: Int,
        symbolName: String,
        accentName: String,
        isCompleted: Bool,
        quizStateRawValue: String,
        sortIndex: Int
    ) {
        self.id = id
        self.title = title
        self.childSummary = childSummary
        self.durationMinutes = durationMinutes
        self.rewardCents = rewardCents
        self.xpReward = xpReward
        self.symbolName = symbolName
        self.accentName = accentName
        self.isCompleted = isCompleted
        self.quizStateRawValue = quizStateRawValue
        self.sortIndex = sortIndex
    }
}

@Model
final class RewardGoalRecord {
    @Attribute(.unique) var id: UUID
    var title: String
    var savedCents: Int
    var targetCents: Int
    var symbolName: String
    var sortIndex: Int = 0

    init(id: UUID, title: String, savedCents: Int, targetCents: Int, symbolName: String, sortIndex: Int = 0) {
        self.id = id
        self.title = title
        self.savedCents = savedCents
        self.targetCents = targetCents
        self.symbolName = symbolName
        self.sortIndex = sortIndex
    }
}

@Model
final class ChildCardRecord {
    @Attribute(.unique) var id: UUID
    var displayName: String
    var lastFourDigits: String
    var isApplePayReady: Bool
    var isFrozen: Bool
    var allowedCategories: [String]

    init(
        id: UUID = UUID(),
        displayName: String,
        lastFourDigits: String,
        isApplePayReady: Bool,
        isFrozen: Bool,
        allowedCategories: [String]
    ) {
        self.id = id
        self.displayName = displayName
        self.lastFourDigits = lastFourDigits
        self.isApplePayReady = isApplePayReady
        self.isFrozen = isFrozen
        self.allowedCategories = allowedCategories
    }
}

@Model
final class WalletTransactionRecord {
    @Attribute(.unique) var id: UUID
    var kindRawValue: String
    var amountCents: Int
    var currencyCode: String
    var note: String
    var lessonID: UUID?
    var readyBalanceAfterCents: Int
    var lockedBalanceAfterCents: Int
    var savedBalanceAfterCents: Int
    var createdAt: Date

    init(
        id: UUID,
        kindRawValue: String,
        amountCents: Int,
        currencyCode: String,
        note: String,
        lessonID: UUID?,
        readyBalanceAfterCents: Int,
        lockedBalanceAfterCents: Int,
        savedBalanceAfterCents: Int,
        createdAt: Date
    ) {
        self.id = id
        self.kindRawValue = kindRawValue
        self.amountCents = amountCents
        self.currencyCode = currencyCode
        self.note = note
        self.lessonID = lessonID
        self.readyBalanceAfterCents = readyBalanceAfterCents
        self.lockedBalanceAfterCents = lockedBalanceAfterCents
        self.savedBalanceAfterCents = savedBalanceAfterCents
        self.createdAt = createdAt
    }
}
