import Foundation

struct UnlockLessonRewardUseCase {
    func execute(lesson: MoneyLesson, wallet: WalletSnapshot) -> WalletSnapshot {
        guard !lesson.isCompleted else {
            return wallet
        }

        let unlockedCents = min(lesson.reward.cents, wallet.locked.cents)

        return WalletSnapshot(
            readyToSpend: MoneyAmount(cents: wallet.readyToSpend.cents + unlockedCents),
            saved: wallet.saved,
            locked: MoneyAmount(cents: wallet.locked.cents - unlockedCents),
            allowanceDay: wallet.allowanceDay
        )
    }
}
