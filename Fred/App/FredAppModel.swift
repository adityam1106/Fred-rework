import Foundation
import Observation

@MainActor
@Observable
final class FredAppModel {
    enum LoadState: Equatable {
        case idle
        case loading
        case loaded
        case failed(String)
    }

    var selectedTab: AppTab = .home
    var loadState: LoadState = .idle
    var parent: ParentAccount = .stageOneFixture
    var child: ChildProfile = .stageOneFixture
    var wallet: WalletSnapshot = .stageOneFixture
    var progress: LearningProgress = .stageOneFixture
    var lessons: [MoneyLesson] = MoneyLesson.stageOneFixtures
    var rewards: [RewardGoal] = RewardGoal.stageOneFixtures
    var card: ChildCard = .stageOneFixture
    var transactions: [WalletTransaction] = []

    var activeLessonID: MoneyLesson.ID? = MoneyLesson.stageOneFixtures.first(where: { !$0.isCompleted })?.id
    var lastCompletedLesson: MoneyLesson?
    var didUnlockReward = false
    private var repository: FredRepository?

    var activeLesson: MoneyLesson? {
        guard let activeLessonID else {
            return lessons.first { !$0.isCompleted } ?? lessons.first
        }

        return lessons.first { $0.id == activeLessonID }
    }

    var completedQuestCount: Int {
        lessons.filter(\.isCompleted).count
    }

    var snapshot: FredSnapshot {
        FredSnapshot(
            parent: parent,
            child: child,
            wallet: wallet,
            progress: progress,
            lessons: lessons,
            rewards: rewards,
            card: card,
            transactions: transactions
        )
    }

    func load(repository: FredRepository) async {
        guard loadState != .loading else {
            return
        }

        self.repository = repository
        loadState = .loading

        do {
            apply(snapshot: try await repository.loadStageOneSnapshot())
            loadState = .loaded
        } catch {
            loadState = .failed(error.localizedDescription)
        }
    }

    func isLessonLocked(_ lesson: MoneyLesson) -> Bool {
        guard let index = lessons.firstIndex(where: { $0.id == lesson.id }) else {
            return true
        }

        let firstIncompleteIndex = lessons.firstIndex { !$0.isCompleted } ?? lessons.endIndex
        return index > firstIncompleteIndex
    }

    func state(for lesson: MoneyLesson) -> QuestNodeState {
        if lesson.isCompleted {
            return .done
        }

        if lesson.id == activeLessonID {
            return .active
        }

        if isLessonLocked(lesson) {
            return .locked
        }

        return .available
    }

    func selectLesson(_ lesson: MoneyLesson) {
        guard !isLessonLocked(lesson) else {
            return
        }

        activeLessonID = lesson.id
        selectedTab = .lessons
        didUnlockReward = false
    }

    func completeQuiz(for lesson: MoneyLesson) {
        guard let index = lessons.firstIndex(where: { $0.id == lesson.id }), !lessons[index].isCompleted else {
            return
        }

        let useCase = UnlockLessonRewardUseCase()
        let currentLesson = lessons[index]
        wallet = useCase.execute(lesson: currentLesson, wallet: wallet)
        progress.addXP(currentLesson.xpReward)

        lessons[index].isCompleted = true
        lessons[index].quizState = .passed
        lastCompletedLesson = lessons[index]
        transactions.insert(.lessonUnlock(lesson: lessons[index], wallet: wallet), at: 0)

        activeLessonID = lessons.first(where: { !$0.isCompleted })?.id
        didUnlockReward = true
        persistSnapshot()
    }

    func toggleCardLock() {
        card.isFrozen.toggle()
        persistSnapshot()
    }

    func addParentLoad(_ amount: MoneyAmount) {
        guard amount.cents > 0 else {
            return
        }

        wallet.locked = MoneyAmount(
            cents: wallet.locked.cents + amount.cents,
            currencyCode: amount.currencyCode
        )
        transactions.insert(.parentLoad(amount: amount, wallet: wallet), at: 0)
        persistSnapshot()
    }

    private func apply(snapshot: FredSnapshot) {
        parent = snapshot.parent
        child = snapshot.child
        wallet = snapshot.wallet
        progress = snapshot.progress
        lessons = snapshot.lessons
        rewards = snapshot.rewards
        card = snapshot.card
        transactions = snapshot.transactions
        activeLessonID = lessons.first(where: { !$0.isCompleted })?.id
    }

    private func persistSnapshot() {
        guard let repository else {
            return
        }

        let currentSnapshot = snapshot
        Task {
            do {
                try await repository.saveSnapshot(currentSnapshot)
            } catch {
                loadState = .failed(error.localizedDescription)
            }
        }
    }
}

enum QuestNodeState {
    case done
    case active
    case available
    case locked
}
