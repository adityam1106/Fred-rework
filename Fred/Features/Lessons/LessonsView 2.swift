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
                if let lesson = appModel.activeLesson {
                    ActiveLessonCard(lesson: lesson)
                }

                VStack(spacing: FredSpacing.small) {
                    ForEach(appModel.lessons) { lesson in
                        LessonRow(
                            lesson: lesson,
                            isSelected: lesson.id == appModel.activeLessonID,
                            onSelect: {
                                appModel.selectLesson(lesson)
                            }
                        )
                    }
                }

                QuizCard(
                    selectedOption: selectedQuizOption,
                    options: quizOptions,
                    onSelect: { option in
                        selectedQuizOption = option
                    },
                    onComplete: {
                        if let lesson = appModel.activeLesson {
                            appModel.completeQuiz(for: lesson)
                        }
                    }
                )
            }
            .padding(FredSpacing.large)
        }
        .background(FredColor.cloud)
        .navigationTitle("Money quest")
    }
}

private struct ActiveLessonCard: View {
    let lesson: MoneyLesson

    var body: some View {
        HStack(spacing: FredSpacing.medium) {
            Image(systemName: lesson.symbolName)
                .font(.system(size: 42, weight: .bold))
                .foregroundStyle(FredColor.ink)
                .frame(width: 112, height: 150)
                .background(Color(lesson.accentName), in: RoundedRectangle(cornerRadius: 22, style: .continuous))

            VStack(alignment: .leading, spacing: 12) {
                Text("Money mission")
                    .font(.caption.weight(.black))
                    .foregroundStyle(FredColor.textSecondary)
                    .textCase(.uppercase)

                Text(lesson.title)
                    .font(.title.weight(.black))
                    .foregroundStyle(FredColor.ink)
                    .lineLimit(2)
                    .minimumScaleFactor(0.78)

                Text("\(lesson.childSummary) Watch, answer, and unlock \(lesson.reward.display).")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(FredColor.textSecondary)

                HStack {
                    FredPill(title: "\(lesson.durationMinutes) min", systemImage: "clock.fill", color: FredColor.cloud)
                    FredPill(title: lesson.reward.display, systemImage: "dollarsign.circle.fill", color: FredColor.cloud)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .fredCard()
    }
}

private struct LessonRow: View {
    let lesson: MoneyLesson
    let isSelected: Bool
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: FredSpacing.medium) {
                Image(systemName: lesson.symbolName)
                    .font(.headline)
                    .foregroundStyle(FredColor.ink)
                    .frame(width: 46, height: 46)
                    .background(Color(lesson.accentName), in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                VStack(alignment: .leading, spacing: 3) {
                    Text(lesson.title)
                        .font(.headline.weight(.black))
                        .foregroundStyle(FredColor.ink)
                    Text("\(lesson.durationMinutes) min - unlock \(lesson.reward.display)")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(FredColor.textSecondary)
                }

                Spacer()

                Image(systemName: lesson.isCompleted ? "checkmark.circle.fill" : "chevron.forward")
                    .foregroundStyle(lesson.isCompleted ? .green : FredColor.ink)
            }
            .padding(14)
            .background(.white, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(isSelected ? FredColor.ink : .clear, lineWidth: 2)
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

private struct QuizCard: View {
    let selectedOption: QuizOption?
    let options: [QuizOption]
    let onSelect: (QuizOption) -> Void
    let onComplete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: FredSpacing.medium) {
            FredSectionHeader("Quick check", subtitle: "Which one should Alex pay for first?")

            ForEach(options) { option in
                Button {
                    onSelect(option)
                } label: {
                    HStack {
                        Text(option.title)
                            .font(.headline.weight(.bold))
                        Spacer()
                        if selectedOption?.id == option.id {
                            Image(systemName: option.isCorrect ? "checkmark.circle.fill" : "circle.fill")
                        }
                    }
                    .foregroundStyle(FredColor.ink)
                    .padding()
                    .background(optionBackground(option), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                .buttonStyle(.plain)
            }

            if let selectedOption {
                HStack(alignment: .top, spacing: FredSpacing.small) {
                    Image(systemName: selectedOption.isCorrect ? "lightbulb.fill" : "arrow.clockwise.circle.fill")
                    Text(selectedOption.isCorrect ? "Yes. Getting home safely is a need, so it comes before fun extras." : "Good try. Ask: do I need this today, or is it something I want?")
                }
                .font(.footnote.weight(.bold))
                .foregroundStyle(FredColor.ink)
                .padding()
                .background(selectedOption.isCorrect ? FredColor.mint.opacity(0.28) : FredColor.amber.opacity(0.28), in: RoundedRectangle(cornerRadius: 20, style: .continuous))

                if selectedOption.isCorrect {
                    Button("Unlock reward", action: onComplete)
                        .buttonStyle(.borderedProminent)
                        .tint(FredColor.violet)
                }
            }
        }
        .fredCard()
    }

    private func optionBackground(_ option: QuizOption) -> Color {
        guard selectedOption?.id == option.id else {
            return FredColor.cloud
        }

        return option.isCorrect ? FredColor.mint.opacity(0.35) : FredColor.amber.opacity(0.35)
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
