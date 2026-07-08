import SwiftUI

struct LessonsView: View {
    @Bindable var appModel: FredAppModel
    @State private var selectedQuizOption: QuizOption?

    private let quizOptions: [QuizOption] = [
        QuizOption(title: "New game skin", isCorrect: false),
        QuizOption(title: "Bus ride home", isCorrect: true),
        QuizOption(title: "Sticker pack", isCorrect: false),
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: FredSpacing.large) {
                if appModel.didUnlockReward, let lesson = appModel.lastCompletedLesson {
                    QuestCompleteView(lesson: lesson, progress: appModel.progress) {
                        selectedQuizOption = nil
                        appModel.didUnlockReward = false
                        appModel.selectedTab = .home
                    }
                } else if let lesson = appModel.activeLesson {
                    LessonMissionPanel(lesson: lesson) {
                        selectedQuizOption = nil
                    }

                    QuizCard(
                        selectedOption: selectedQuizOption,
                        options: quizOptions,
                        lesson: lesson,
                        onSelect: { option in
                            HapticsService().playSelection()
                            selectedQuizOption = option
                        },
                        onComplete: {
                            HapticsService().playSuccess()
                            appModel.completeQuiz(for: lesson)
                        }
                    )
                } else {
                    AllDoneCard {
                        appModel.selectedTab = .home
                    }
                }
            }
            .padding(FredSpacing.large)
        }
        .background(FredColor.cloud)
        .navigationTitle("Quest")
    }
}

private struct QuizCard: View {
    let selectedOption: QuizOption?
    let options: [QuizOption]
    let lesson: MoneyLesson
    let onSelect: (QuizOption) -> Void
    let onComplete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: FredSpacing.medium) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    FredSectionHeader("Quick check", subtitle: "Which one should Alex pay for first?")
                    Text("Choose the need before the want.")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(FredColor.textSecondary)
                }

                Spacer()

                FredMascotMark(mood: selectedOption == nil ? .thinking : selectedOption?.isCorrect == true ? .happy : .thinking)
                    .scaleEffect(0.54)
                    .frame(width: 68, height: 62)
            }

            ForEach(options) { option in
                Button {
                    onSelect(option)
                } label: {
                    HStack(spacing: FredSpacing.medium) {
                        Text(option.title)
                            .font(.headline.weight(.black))
                            .foregroundStyle(FredColor.ink)

                        Spacer()

                        if selectedOption?.id == option.id {
                            Image(systemName: option.isCorrect ? "checkmark.circle.fill" : "arrow.clockwise.circle.fill")
                                .foregroundStyle(option.isCorrect ? FredColor.mint : FredColor.amber)
                                .font(.title3.weight(.black))
                        }
                    }
                    .padding()
                    .frame(minHeight: 64)
                    .background(optionBackground(option), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .stroke(selectedOption?.id == option.id ? FredColor.ink : .clear, lineWidth: 2)
                    }
                }
                .buttonStyle(FredPressableButtonStyle(pressedScale: 0.98, pressedOffset: 3))
            }

            if let selectedOption {
                FeedbackPanel(option: selectedOption)

                if selectedOption.isCorrect {
                    Button(action: onComplete) {
                        Label("Unlock \(lesson.reward.display)", systemImage: "lock.open.fill")
                            .font(.headline.weight(.black))
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(FredColor.violet)
                    .controlSize(.large)
                }
            }
        }
        .fredCard(radius: 32)
    }

    private func optionBackground(_ option: QuizOption) -> Color {
        guard selectedOption?.id == option.id else {
            return FredColor.cloud
        }

        return option.isCorrect ? FredColor.mint.opacity(0.42) : FredColor.amber.opacity(0.42)
    }
}

private struct FeedbackPanel: View {
    let option: QuizOption

    var body: some View {
        HStack(alignment: .top, spacing: FredSpacing.medium) {
            FredMascotMark(mood: option.isCorrect ? .celebrating : .thinking)
                .scaleEffect(0.46)
                .frame(width: 58, height: 54)

            VStack(alignment: .leading, spacing: 5) {
                Text(option.isCorrect ? "Nice choice" : "Good try")
                    .font(.title3.weight(.black))
                    .foregroundStyle(FredColor.ink)
                Text(option.isCorrect ? "Getting home safely is a need, so it comes before fun extras." : "Ask: do I need this today, or is it something I want?")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(FredColor.textSecondary)
            }
        }
        .padding()
        .background(option.isCorrect ? FredColor.mint.opacity(0.26) : FredColor.amber.opacity(0.26), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

private struct AllDoneCard: View {
    let onDone: () -> Void

    var body: some View {
        VStack(spacing: FredSpacing.large) {
            FredMascotMark(mood: .celebrating)
                .scaleEffect(1.2)
                .frame(height: 130)

            Text("All quests complete")
                .font(.system(size: 32, weight: .black, design: .rounded))
                .foregroundStyle(FredColor.ink)

            Text("More money missions can appear when a parent adds them.")
                .font(.headline.weight(.bold))
                .foregroundStyle(FredColor.textSecondary)
                .multilineTextAlignment(.center)

            Button(action: onDone) {
                Label("Back to Money Map", systemImage: "map.fill")
                    .font(.headline.weight(.black))
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(FredColor.violet)
            .controlSize(.large)
        }
        .fredCard(radius: 32)
    }
}

private struct QuizOption: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let isCorrect: Bool
}

#Preview {
    NavigationStack {
        LessonsView(appModel: FredAppModel())
    }
}
