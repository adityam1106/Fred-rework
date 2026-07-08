import Foundation
import SwiftData

@MainActor
struct SwiftDataFredRepository: FredRepository {
    let modelContext: ModelContext

    func loadStageOneSnapshot() async throws -> FredSnapshot {
        if try fetchOne(ChildProfileRecord.self) == nil {
            try seedStageOneData()
        }

        return try loadSnapshotFromStore()
    }

    func saveSnapshot(_ snapshot: FredSnapshot) async throws {
        try upsertParent(snapshot.parent)
        try upsertChild(snapshot.child)
        try upsertProgress(snapshot.progress)
        try upsertWallet(snapshot.wallet)
        try upsertLessons(snapshot.lessons)
        try upsertRewards(snapshot.rewards)
        try upsertCard(snapshot.card)
        try upsertTransactions(snapshot.transactions)
        try modelContext.save()
    }

    private func seedStageOneData() throws {
        let snapshot = FredSnapshot.stageOneFixture

        modelContext.insert(ParentAccountRecord(snapshot.parent))
        modelContext.insert(ChildProfileRecord(snapshot.child))
        modelContext.insert(LearningProgressRecord(snapshot.progress))
        modelContext.insert(WalletSnapshotRecord(snapshot.wallet))

        for (index, lesson) in snapshot.lessons.enumerated() {
            modelContext.insert(LessonRecord(lesson, sortIndex: index))
        }

        for (index, reward) in snapshot.rewards.enumerated() {
            modelContext.insert(RewardGoalRecord(reward, sortIndex: index))
        }

        modelContext.insert(ChildCardRecord(snapshot.card))
        try modelContext.save()
    }

    private func loadSnapshotFromStore() throws -> FredSnapshot {
        guard
            let parent = try fetchOne(ParentAccountRecord.self)?.domainValue,
            let child = try fetchOne(ChildProfileRecord.self)?.domainValue,
            let progress = try fetchOne(LearningProgressRecord.self)?.domainValue,
            let wallet = try fetchOne(WalletSnapshotRecord.self)?.domainValue,
            let card = try fetchOne(ChildCardRecord.self)?.domainValue
        else {
            throw SwiftDataFredRepositoryError.incompleteStore
        }

        let lessons = try modelContext.fetch(FetchDescriptor<LessonRecord>(
            sortBy: [SortDescriptor(\.sortIndex)]
        ))
        .map(\.domainValue)

        let rewards = try modelContext.fetch(FetchDescriptor<RewardGoalRecord>(
            sortBy: [SortDescriptor(\.sortIndex)]
        ))
        .map(\.domainValue)

        let transactions = try modelContext.fetch(FetchDescriptor<WalletTransactionRecord>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        ))
        .map(\.domainValue)

        return FredSnapshot(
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

    private func upsertParent(_ parent: ParentAccount) throws {
        let record = try fetchOne(ParentAccountRecord.self) ?? ParentAccountRecord(parent)
        if record.modelContext == nil {
            modelContext.insert(record)
        }

        record.displayName = parent.displayName
        record.childProfileID = parent.childProfileID
        record.createdAt = parent.createdAt
    }

    private func upsertChild(_ child: ChildProfile) throws {
        let record = try fetchOne(ChildProfileRecord.self) ?? ChildProfileRecord(child)
        if record.modelContext == nil {
            modelContext.insert(record)
        }

        record.preferredName = child.preferredName
        record.age = child.age
        record.stageRawValue = child.stage.rawValue
        record.weeklyLimitCents = child.weeklyLimit.cents
    }

    private func upsertProgress(_ progress: LearningProgress) throws {
        let record = try fetchOne(LearningProgressRecord.self) ?? LearningProgressRecord(progress)
        if record.modelContext == nil {
            modelContext.insert(record)
        }

        record.xp = progress.xp
        record.level = progress.level
        record.xpForNextLevel = progress.xpForNextLevel
    }

    private func upsertWallet(_ wallet: WalletSnapshot) throws {
        let record = try fetchOne(WalletSnapshotRecord.self) ?? WalletSnapshotRecord(wallet)
        if record.modelContext == nil {
            modelContext.insert(record)
        }

        record.readyToSpendCents = wallet.readyToSpend.cents
        record.savedCents = wallet.saved.cents
        record.lockedCents = wallet.locked.cents
        record.allowanceDay = wallet.allowanceDay
    }

    private func upsertLessons(_ lessons: [MoneyLesson]) throws {
        let existing = try modelContext.fetch(FetchDescriptor<LessonRecord>())
        var recordsByID = Dictionary(uniqueKeysWithValues: existing.map { ($0.id, $0) })

        for (index, lesson) in lessons.enumerated() {
            let record = recordsByID.removeValue(forKey: lesson.id) ?? LessonRecord(lesson, sortIndex: index)
            if record.modelContext == nil {
                modelContext.insert(record)
            }

            record.title = lesson.title
            record.childSummary = lesson.childSummary
            record.durationMinutes = lesson.durationMinutes
            record.rewardCents = lesson.reward.cents
            record.xpReward = lesson.xpReward
            record.symbolName = lesson.symbolName
            record.accentName = lesson.accentName
            record.isCompleted = lesson.isCompleted
            record.quizStateRawValue = lesson.quizState.rawValue
            record.sortIndex = index
        }

        for staleRecord in recordsByID.values {
            modelContext.delete(staleRecord)
        }
    }

    private func upsertRewards(_ rewards: [RewardGoal]) throws {
        let existing = try modelContext.fetch(FetchDescriptor<RewardGoalRecord>())
        var recordsByID = Dictionary(uniqueKeysWithValues: existing.map { ($0.id, $0) })

        for (index, reward) in rewards.enumerated() {
            let record = recordsByID.removeValue(forKey: reward.id) ?? RewardGoalRecord(reward, sortIndex: index)
            if record.modelContext == nil {
                modelContext.insert(record)
            }

            record.title = reward.title
            record.savedCents = reward.saved.cents
            record.targetCents = reward.target.cents
            record.symbolName = reward.symbolName
            record.sortIndex = index
        }

        for staleRecord in recordsByID.values {
            modelContext.delete(staleRecord)
        }
    }

    private func upsertCard(_ card: ChildCard) throws {
        let record = try fetchOne(ChildCardRecord.self) ?? ChildCardRecord(card)
        if record.modelContext == nil {
            modelContext.insert(record)
        }

        record.displayName = card.displayName
        record.lastFourDigits = card.lastFourDigits
        record.isApplePayReady = card.isApplePayReady
        record.isFrozen = card.isFrozen
        record.allowedCategories = card.allowedCategories
    }

    private func upsertTransactions(_ transactions: [WalletTransaction]) throws {
        let existing = try modelContext.fetch(FetchDescriptor<WalletTransactionRecord>())
        var recordsByID = Dictionary(uniqueKeysWithValues: existing.map { ($0.id, $0) })

        for transaction in transactions {
            let record = recordsByID.removeValue(forKey: transaction.id) ?? WalletTransactionRecord(transaction)
            if record.modelContext == nil {
                modelContext.insert(record)
            }

            record.kindRawValue = transaction.kind.rawValue
            record.amountCents = transaction.amount.cents
            record.currencyCode = transaction.amount.currencyCode
            record.note = transaction.note
            record.lessonID = transaction.lessonID
            record.readyBalanceAfterCents = transaction.readyBalanceAfter.cents
            record.lockedBalanceAfterCents = transaction.lockedBalanceAfter.cents
            record.savedBalanceAfterCents = transaction.savedBalanceAfter.cents
            record.createdAt = transaction.createdAt
        }
    }

    private func fetchOne<T: PersistentModel>(_ type: T.Type) throws -> T? {
        var descriptor = FetchDescriptor<T>()
        descriptor.fetchLimit = 1
        return try modelContext.fetch(descriptor).first
    }
}

enum SwiftDataFredRepositoryError: Error {
    case incompleteStore
}

private extension ParentAccountRecord {
    convenience init(_ parent: ParentAccount) {
        self.init(
            id: parent.id,
            displayName: parent.displayName,
            childProfileID: parent.childProfileID,
            createdAt: parent.createdAt
        )
    }

    var domainValue: ParentAccount {
        ParentAccount(id: id, displayName: displayName, childProfileID: childProfileID, createdAt: createdAt)
    }
}

private extension ChildProfileRecord {
    convenience init(_ child: ChildProfile) {
        self.init(
            id: child.id,
            preferredName: child.preferredName,
            age: child.age,
            stageRawValue: child.stage.rawValue,
            weeklyLimitCents: child.weeklyLimit.cents
        )
    }

    var domainValue: ChildProfile {
        ChildProfile(
            id: id,
            preferredName: preferredName,
            age: age,
            stage: ChildProfile.Stage(rawValue: stageRawValue) ?? .stageOne,
            weeklyLimit: MoneyAmount(cents: weeklyLimitCents)
        )
    }
}

private extension LearningProgressRecord {
    convenience init(_ progress: LearningProgress) {
        self.init(xp: progress.xp, level: progress.level, xpForNextLevel: progress.xpForNextLevel)
    }

    var domainValue: LearningProgress {
        LearningProgress(xp: xp, level: level, xpForNextLevel: xpForNextLevel)
    }
}

private extension WalletSnapshotRecord {
    convenience init(_ wallet: WalletSnapshot) {
        self.init(
            readyToSpendCents: wallet.readyToSpend.cents,
            savedCents: wallet.saved.cents,
            lockedCents: wallet.locked.cents,
            allowanceDay: wallet.allowanceDay
        )
    }

    var domainValue: WalletSnapshot {
        WalletSnapshot(
            readyToSpend: MoneyAmount(cents: readyToSpendCents),
            saved: MoneyAmount(cents: savedCents),
            locked: MoneyAmount(cents: lockedCents),
            allowanceDay: allowanceDay
        )
    }
}

private extension LessonRecord {
    convenience init(_ lesson: MoneyLesson, sortIndex: Int) {
        self.init(
            id: lesson.id,
            title: lesson.title,
            childSummary: lesson.childSummary,
            durationMinutes: lesson.durationMinutes,
            rewardCents: lesson.reward.cents,
            xpReward: lesson.xpReward,
            symbolName: lesson.symbolName,
            accentName: lesson.accentName,
            isCompleted: lesson.isCompleted,
            quizStateRawValue: lesson.quizState.rawValue,
            sortIndex: sortIndex
        )
    }

    var domainValue: MoneyLesson {
        MoneyLesson(
            id: id,
            title: title,
            childSummary: childSummary,
            durationMinutes: durationMinutes,
            reward: MoneyAmount(cents: rewardCents),
            xpReward: xpReward,
            symbolName: symbolName,
            accentName: accentName,
            isCompleted: isCompleted,
            quizState: MoneyLesson.QuizState(rawValue: quizStateRawValue) ?? .notStarted
        )
    }
}

private extension RewardGoalRecord {
    convenience init(_ reward: RewardGoal, sortIndex: Int) {
        self.init(
            id: reward.id,
            title: reward.title,
            savedCents: reward.saved.cents,
            targetCents: reward.target.cents,
            symbolName: reward.symbolName,
            sortIndex: sortIndex
        )
    }

    var domainValue: RewardGoal {
        RewardGoal(
            id: id,
            title: title,
            saved: MoneyAmount(cents: savedCents),
            target: MoneyAmount(cents: targetCents),
            symbolName: symbolName
        )
    }
}

private extension ChildCardRecord {
    convenience init(_ card: ChildCard) {
        self.init(
            displayName: card.displayName,
            lastFourDigits: card.lastFourDigits,
            isApplePayReady: card.isApplePayReady,
            isFrozen: card.isFrozen,
            allowedCategories: card.allowedCategories
        )
    }

    var domainValue: ChildCard {
        ChildCard(
            displayName: displayName,
            lastFourDigits: lastFourDigits,
            isApplePayReady: isApplePayReady,
            isFrozen: isFrozen,
            allowedCategories: allowedCategories
        )
    }
}

private extension WalletTransactionRecord {
    convenience init(_ transaction: WalletTransaction) {
        self.init(
            id: transaction.id,
            kindRawValue: transaction.kind.rawValue,
            amountCents: transaction.amount.cents,
            currencyCode: transaction.amount.currencyCode,
            note: transaction.note,
            lessonID: transaction.lessonID,
            readyBalanceAfterCents: transaction.readyBalanceAfter.cents,
            lockedBalanceAfterCents: transaction.lockedBalanceAfter.cents,
            savedBalanceAfterCents: transaction.savedBalanceAfter.cents,
            createdAt: transaction.createdAt
        )
    }

    var domainValue: WalletTransaction {
        WalletTransaction(
            id: id,
            kind: WalletTransaction.Kind(rawValue: kindRawValue) ?? .parentLoad,
            amount: MoneyAmount(cents: amountCents, currencyCode: currencyCode),
            note: note,
            lessonID: lessonID,
            readyBalanceAfter: MoneyAmount(cents: readyBalanceAfterCents, currencyCode: currencyCode),
            lockedBalanceAfter: MoneyAmount(cents: lockedBalanceAfterCents, currencyCode: currencyCode),
            savedBalanceAfter: MoneyAmount(cents: savedBalanceAfterCents, currencyCode: currencyCode),
            createdAt: createdAt
        )
    }
}
