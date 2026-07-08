import SwiftUI

struct HomeView: View {
    @Bindable var appModel: FredAppModel

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                LevelStatusBar(progress: appModel.progress, wallet: appModel.wallet)

                MoneyMapView(
                    lessons: appModel.lessons,
                    activeLessonID: appModel.activeLessonID,
                    state: { lesson in
                        appModel.state(for: lesson)
                    },
                    onSelect: { lesson in
                        appModel.selectLesson(lesson)
                    }
                )

                if let activeLesson = appModel.activeLesson {
                    TodayQuestCard(lesson: activeLesson) {
                        HapticsService().playSelection()
                        appModel.selectLesson(activeLesson)
                    }
                }
            }
            .padding(.horizontal, FredSpacing.large)
            .padding(.top, 18)
            .padding(.bottom, 28)
        }
        .background(FredColor.cloud)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .navigationBar)
    }
}

private struct TodayQuestCard: View {
    let lesson: MoneyLesson
    let onStart: () -> Void

    var body: some View {
        HStack(spacing: FredSpacing.medium) {
            FredMascotMark(mood: .neutral)
                .scaleEffect(0.68)
                .frame(width: 82, height: 82)

            VStack(alignment: .leading, spacing: 5) {
                Text("Next quest")
                    .font(.caption.weight(.black))
                    .foregroundStyle(FredColor.textSecondary)
                    .textCase(.uppercase)
                Text(lesson.title)
                    .font(.title3.weight(.black))
                    .foregroundStyle(FredColor.ink)
                Text("Unlock \(lesson.reward.display) and earn \(lesson.xpReward) XP.")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(FredColor.textSecondary)
            }

            Spacer()

            Button(action: onStart) {
                Image(systemName: "play.fill")
                    .font(.headline.weight(.black))
                    .foregroundStyle(.white)
                    .frame(width: 48, height: 48)
                    .background(FredColor.violet, in: Circle())
            }
            .buttonStyle(FredPressableButtonStyle(pressedScale: 0.92, pressedOffset: 3))
            .accessibilityLabel("Start \(lesson.title)")
        }
        .padding(FredSpacing.medium)
        .background(.white, in: RoundedRectangle(cornerRadius: 30, style: .continuous))
        .shadow(color: FredColor.ink.opacity(0.08), radius: 16, x: 0, y: 8)
    }
}

#Preview {
    NavigationStack {
        HomeView(appModel: FredAppModel())
    }
}
