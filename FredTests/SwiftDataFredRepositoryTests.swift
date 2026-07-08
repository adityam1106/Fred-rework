import SwiftData
import Testing
@testable import Fred

@MainActor
struct SwiftDataFredRepositoryTests {
    @Test
    func firstLaunchSeedsStageOneData() async throws {
        let repository = makeRepository()

        let snapshot = try await repository.loadStageOneSnapshot()

        #expect(snapshot.parent.childProfileID == snapshot.child.id)
        #expect(snapshot.child.preferredName == "Alex")
        #expect(snapshot.progress.level == 2)
        #expect(snapshot.lessons.count == 3)
        #expect(snapshot.rewards.count == 1)
        #expect(snapshot.card.lastFourDigits == "3321")
        #expect(snapshot.transactions.isEmpty)
    }

    @Test
    func secondLaunchLoadsSavedDataInsteadOfReseeding() async throws {
        let container = FredModelContainerFactory.makeInMemoryContainer()
        let repository = SwiftDataFredRepository(modelContext: ModelContext(container))
        var snapshot = try await repository.loadStageOneSnapshot()
        snapshot.child.preferredName = "Sam"
        snapshot.progress.xp = 42

        try await repository.saveSnapshot(snapshot)

        let nextLaunchRepository = SwiftDataFredRepository(modelContext: ModelContext(container))
        let reloaded = try await nextLaunchRepository.loadStageOneSnapshot()

        #expect(reloaded.child.preferredName == "Sam")
        #expect(reloaded.progress.xp == 42)
        #expect(reloaded.lessons.count == 3)
    }

    @Test
    func quizCompletionPersistsWalletXPCompletionAndLedger() async throws {
        let container = FredModelContainerFactory.makeInMemoryContainer()
        let repository = SwiftDataFredRepository(modelContext: ModelContext(container))
        let appModel = FredAppModel()
        await appModel.load(repository: repository)
        let lesson = appModel.lessons[1]

        appModel.completeQuiz(for: lesson)
        try await waitForAsyncSave()

        let reloaded = try await SwiftDataFredRepository(modelContext: ModelContext(container)).loadStageOneSnapshot()

        #expect(reloaded.wallet.readyToSpend.cents == 2_150)
        #expect(reloaded.wallet.locked.cents == 600)
        #expect(reloaded.progress.xp == 115)
        #expect(reloaded.lessons[1].isCompleted)
        #expect(reloaded.transactions.count == 1)
        #expect(reloaded.transactions.first?.kind == .lessonUnlock)
    }

    @Test
    func duplicateQuizCompletionDoesNotDoubleUnlockMoney() async throws {
        let container = FredModelContainerFactory.makeInMemoryContainer()
        let repository = SwiftDataFredRepository(modelContext: ModelContext(container))
        let appModel = FredAppModel()
        await appModel.load(repository: repository)
        let staleLessonValue = appModel.lessons[1]

        appModel.completeQuiz(for: staleLessonValue)
        appModel.completeQuiz(for: staleLessonValue)
        try await waitForAsyncSave()

        let reloaded = try await SwiftDataFredRepository(modelContext: ModelContext(container)).loadStageOneSnapshot()

        #expect(reloaded.wallet.readyToSpend.cents == 2_150)
        #expect(reloaded.wallet.locked.cents == 600)
        #expect(reloaded.transactions.filter { $0.kind == .lessonUnlock }.count == 1)
    }

    @Test
    func cardFreezePersists() async throws {
        let container = FredModelContainerFactory.makeInMemoryContainer()
        let repository = SwiftDataFredRepository(modelContext: ModelContext(container))
        let appModel = FredAppModel()
        await appModel.load(repository: repository)

        appModel.toggleCardLock()
        try await waitForAsyncSave()

        let reloaded = try await SwiftDataFredRepository(modelContext: ModelContext(container)).loadStageOneSnapshot()

        #expect(reloaded.card.isFrozen)
    }

    @Test
    func parentLoadAddsLockedMoneyAndLedgerEntry() async throws {
        let container = FredModelContainerFactory.makeInMemoryContainer()
        let repository = SwiftDataFredRepository(modelContext: ModelContext(container))
        let appModel = FredAppModel()
        await appModel.load(repository: repository)

        appModel.addParentLoad(MoneyAmount(cents: 500))
        try await waitForAsyncSave()

        let reloaded = try await SwiftDataFredRepository(modelContext: ModelContext(container)).loadStageOneSnapshot()

        #expect(reloaded.wallet.locked.cents == 1_400)
        #expect(reloaded.transactions.first?.kind == .parentLoad)
        #expect(reloaded.transactions.first?.amount.cents == 500)
    }

    private func makeRepository() -> SwiftDataFredRepository {
        SwiftDataFredRepository(
            modelContext: ModelContext(FredModelContainerFactory.makeInMemoryContainer())
        )
    }

    private func waitForAsyncSave() async throws {
        try await Task.sleep(for: .milliseconds(100))
    }
}
