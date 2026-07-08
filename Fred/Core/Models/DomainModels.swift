import Foundation

struct ParentAccount: Identifiable, Hashable, Codable {
    var id: UUID
    var displayName: String
    var childProfileID: UUID
    var createdAt: Date

    static let stageOneFixture = ParentAccount(
        id: UUID(uuidString: "EC74BF30-9683-43CE-B0B8-49D14A30D73D")!,
        displayName: "Parent",
        childProfileID: ChildProfile.stageOneFixture.id,
        createdAt: Date(timeIntervalSince1970: 1_735_689_600)
    )
}

struct ChildProfile: Identifiable, Hashable, Codable {
    enum Stage: String, Codable {
        case stageOne
        case stageTwo
        case stageThree
        case stageFour
    }

    var id: UUID
    var preferredName: String
    var age: Int
    var stage: Stage
    var weeklyLimit: MoneyAmount

    static let stageOneFixture = ChildProfile(
        id: UUID(uuidString: "4A95D7AF-0BE4-4A44-9B7B-59B680DB1D8B")!,
        preferredName: "Alex",
        age: 9,
        stage: .stageOne,
        weeklyLimit: MoneyAmount(cents: 2_500)
    )
}

struct LearningProgress: Hashable, Codable {
    var xp: Int
    var level: Int
    var xpForNextLevel: Int

    var levelTitle: String {
        "Level \(level) Saver"
    }

    var progress: Double {
        guard xpForNextLevel > 0 else {
            return 0
        }

        return min(Double(xp) / Double(xpForNextLevel), 1)
    }

    var remainingXP: Int {
        max(xpForNextLevel - xp, 0)
    }

    mutating func addXP(_ amount: Int) {
        xp += amount

        while xp >= xpForNextLevel {
            xp -= xpForNextLevel
            level += 1
            xpForNextLevel += 20
        }
    }

    static let stageOneFixture = LearningProgress(
        xp: 80,
        level: 2,
        xpForNextLevel: 120
    )
}

struct WalletSnapshot: Hashable, Codable {
    var readyToSpend: MoneyAmount
    var saved: MoneyAmount
    var locked: MoneyAmount
    var allowanceDay: String

    static let stageOneFixture = WalletSnapshot(
        readyToSpend: MoneyAmount(cents: 1_850),
        saved: MoneyAmount(cents: 1_200),
        locked: MoneyAmount(cents: 900),
        allowanceDay: "Friday"
    )
}

struct MoneyLesson: Identifiable, Hashable, Codable {
    enum QuizState: String, Codable {
        case notStarted
        case inProgress
        case passed
    }

    var id: UUID
    var title: String
    var childSummary: String
    var durationMinutes: Int
    var reward: MoneyAmount
    var xpReward: Int
    var symbolName: String
    var accentName: String
    var isCompleted: Bool
    var quizState: QuizState

    static let stageOneFixtures: [MoneyLesson] = [
        MoneyLesson(
            id: UUID(uuidString: "216D13FE-F9B9-4391-BA21-89FAF60E9772")!,
            title: "Needs vs wants",
            childSummary: "Pick what matters first.",
            durationMinutes: 4,
            reward: MoneyAmount(cents: 400),
            xpReward: 30,
            symbolName: "basket.fill",
            accentName: "FredSky",
            isCompleted: true,
            quizState: .passed
        ),
        MoneyLesson(
            id: UUID(uuidString: "A419F68E-7CC2-4B30-B7E2-D7C1F6CE535C")!,
            title: "Build a goal",
            childSummary: "Save for one big thing.",
            durationMinutes: 5,
            reward: MoneyAmount(cents: 300),
            xpReward: 35,
            symbolName: "flag.fill",
            accentName: "FredMint",
            isCompleted: false,
            quizState: .inProgress
        ),
        MoneyLesson(
            id: UUID(uuidString: "31699B25-D7DF-4F6C-B88F-48B51BA63336")!,
            title: "Tap safely",
            childSummary: "Know when to ask.",
            durationMinutes: 3,
            reward: MoneyAmount(cents: 200),
            xpReward: 25,
            symbolName: "shield.checkered",
            accentName: "FredSun",
            isCompleted: false,
            quizState: .notStarted
        ),
    ]
}

struct RewardGoal: Identifiable, Hashable, Codable {
    var id: UUID
    var title: String
    var saved: MoneyAmount
    var target: MoneyAmount
    var symbolName: String

    var progress: Double {
        guard target.cents > 0 else {
            return 0
        }

        return min(Double(saved.cents) / Double(target.cents), 1)
    }

    static let stageOneFixtures = [
        RewardGoal(
            id: UUID(uuidString: "06B03F80-F4E0-4BC5-9339-D01142B16BB7")!,
            title: "Skates",
            saved: MoneyAmount(cents: 1_200),
            target: MoneyAmount(cents: 3_000),
            symbolName: "figure.skating"
        ),
    ]
}

struct ChildCard: Hashable, Codable {
    var displayName: String
    var lastFourDigits: String
    var isApplePayReady: Bool
    var isFrozen: Bool
    var allowedCategories: [String]

    static let stageOneFixture = ChildCard(
        displayName: "Alex",
        lastFourDigits: "3321",
        isApplePayReady: true,
        isFrozen: false,
        allowedCategories: ["Stores", "Food"]
    )
}

struct WalletTransaction: Identifiable, Hashable, Codable {
    enum Kind: String, Codable {
        case parentLoad
        case lessonUnlock
        case saveTransfer
        case spend
    }

    var id: UUID
    var kind: Kind
    var amount: MoneyAmount
    var note: String
    var lessonID: MoneyLesson.ID?
    var readyBalanceAfter: MoneyAmount
    var lockedBalanceAfter: MoneyAmount
    var savedBalanceAfter: MoneyAmount
    var createdAt: Date

    static func lessonUnlock(
        lesson: MoneyLesson,
        wallet: WalletSnapshot,
        createdAt: Date = Date()
    ) -> WalletTransaction {
        WalletTransaction(
            id: UUID(),
            kind: .lessonUnlock,
            amount: lesson.reward,
            note: "Unlocked \(lesson.reward.display) from \(lesson.title)",
            lessonID: lesson.id,
            readyBalanceAfter: wallet.readyToSpend,
            lockedBalanceAfter: wallet.locked,
            savedBalanceAfter: wallet.saved,
            createdAt: createdAt
        )
    }

    static func parentLoad(
        amount: MoneyAmount,
        wallet: WalletSnapshot,
        createdAt: Date = Date()
    ) -> WalletTransaction {
        WalletTransaction(
            id: UUID(),
            kind: .parentLoad,
            amount: amount,
            note: "Parent added \(amount.display)",
            lessonID: nil,
            readyBalanceAfter: wallet.readyToSpend,
            lockedBalanceAfter: wallet.locked,
            savedBalanceAfter: wallet.saved,
            createdAt: createdAt
        )
    }
}
