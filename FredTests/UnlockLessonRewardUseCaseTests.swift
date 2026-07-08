import Testing
@testable import Fred

@MainActor
struct UnlockLessonRewardUseCaseTests {
    @Test
    func unlocksRewardFromLockedBalance() {
        let lesson = MoneyLesson.stageOneFixtures[1]
        let wallet = WalletSnapshot(
            readyToSpend: MoneyAmount(cents: 1_000),
            saved: MoneyAmount(cents: 500),
            locked: MoneyAmount(cents: 900),
            allowanceDay: "Friday"
        )

        let result = UnlockLessonRewardUseCase().execute(lesson: lesson, wallet: wallet)

        #expect(result.readyToSpend.cents == 1_300)
        #expect(result.locked.cents == 600)
    }

    @Test
    func completingQuizUnlocksMoneyAndAddsXP() {
        let appModel = FredAppModel()
        let lesson = appModel.lessons[1]

        appModel.completeQuiz(for: lesson)

        #expect(appModel.wallet.readyToSpend.cents == 2_150)
        #expect(appModel.wallet.locked.cents == 600)
        #expect(appModel.progress.xp == 115)
        #expect(appModel.progress.level == 2)
    }

    @Test
    func completingQuizMarksLessonCompleteAndMovesToNextQuest() {
        let appModel = FredAppModel()
        let lesson = appModel.lessons[1]

        appModel.completeQuiz(for: lesson)

        #expect(appModel.lessons[1].isCompleted)
        #expect(appModel.lessons[1].quizState == .passed)
        #expect(appModel.activeLessonID == appModel.lessons[2].id)
        #expect(appModel.didUnlockReward)
    }

    @Test
    func futureQuestIsLockedUntilEarlierQuestCompletes() {
        let appModel = FredAppModel()

        #expect(appModel.isLessonLocked(appModel.lessons[2]))
        #expect(appModel.state(for: appModel.lessons[2]) == .locked)

        appModel.completeQuiz(for: appModel.lessons[1])

        #expect(!appModel.isLessonLocked(appModel.lessons[2]))
        #expect(appModel.state(for: appModel.lessons[2]) == .active)
    }

    @Test
    func learningProgressLevelsUpWhenXPReachesTarget() {
        var progress = LearningProgress(xp: 110, level: 2, xpForNextLevel: 120)

        progress.addXP(35)

        #expect(progress.level == 3)
        #expect(progress.xp == 25)
        #expect(progress.xpForNextLevel == 140)
    }
}
