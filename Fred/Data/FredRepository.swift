import Foundation

@MainActor
protocol FredRepository {
    func loadStageOneSnapshot() async throws -> FredSnapshot
    func saveSnapshot(_ snapshot: FredSnapshot) async throws
}

struct FredSnapshot: Hashable, Codable {
    var parent: ParentAccount
    var child: ChildProfile
    var wallet: WalletSnapshot
    var progress: LearningProgress
    var lessons: [MoneyLesson]
    var rewards: [RewardGoal]
    var card: ChildCard
    var transactions: [WalletTransaction]

    static let stageOneFixture = FredSnapshot(
        parent: .stageOneFixture,
        child: .stageOneFixture,
        wallet: .stageOneFixture,
        progress: .stageOneFixture,
        lessons: MoneyLesson.stageOneFixtures,
        rewards: RewardGoal.stageOneFixtures,
        card: .stageOneFixture,
        transactions: []
    )
}
