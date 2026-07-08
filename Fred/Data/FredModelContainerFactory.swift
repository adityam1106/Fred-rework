import SwiftData

enum FredModelContainerFactory {
    static func makePersistentContainer() throws -> ModelContainer {
        try ModelContainer(
            for: ParentAccountRecord.self,
            ChildProfileRecord.self,
            LearningProgressRecord.self,
            WalletSnapshotRecord.self,
            LessonRecord.self,
            RewardGoalRecord.self,
            ChildCardRecord.self,
            WalletTransactionRecord.self
        )
    }

    static func makeInMemoryContainer() -> ModelContainer {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)

        return try! ModelContainer(
            for: ParentAccountRecord.self,
            ChildProfileRecord.self,
            LearningProgressRecord.self,
            WalletSnapshotRecord.self,
            LessonRecord.self,
            RewardGoalRecord.self,
            ChildCardRecord.self,
            WalletTransactionRecord.self,
            configurations: configuration
        )
    }
}
