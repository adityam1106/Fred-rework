import SwiftUI

struct FredSectionHeader: View {
    let title: String
    let subtitle: String?

    init(_ title: String, subtitle: String? = nil) {
        self.title = title
        self.subtitle = subtitle
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.title3.weight(.black))
                .foregroundStyle(FredColor.ink)

            if let subtitle {
                Text(subtitle)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(FredColor.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct FredPill: View {
    let title: String
    let systemImage: String
    let color: Color

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: systemImage)
            Text(title)
        }
        .font(.caption.weight(.black))
        .foregroundStyle(FredColor.ink)
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(color, in: Capsule())
        .accessibilityElement(children: .combine)
    }
}

struct ProgressRoad: View {
    let steps: [ProgressRoadStep]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(steps.enumerated()), id: \.element.id) { index, step in
                VStack(spacing: 8) {
                    Image(systemName: step.systemImage)
                        .font(.headline)
                        .foregroundStyle(step.isActive || step.isDone ? .white : FredColor.ink)
                        .frame(width: 46, height: 46)
                        .background(stepColor(step), in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                    Text(step.title)
                        .font(.caption.weight(.black))
                        .foregroundStyle(.white)
                }
                .frame(width: 64)

                if index < steps.count - 1 {
                    Capsule()
                        .fill(step.isDone ? FredColor.sky : Color.white.opacity(0.22))
                        .frame(height: 5)
                        .padding(.bottom, 26)
                }
            }
        }
    }

    private func stepColor(_ step: ProgressRoadStep) -> Color {
        if step.isDone {
            return Color.green
        }

        if step.isActive {
            return FredColor.violet
        }

        return .white
    }
}

struct ProgressRoadStep: Identifiable {
    let id = UUID()
    let title: String
    let systemImage: String
    let isDone: Bool
    let isActive: Bool
}

enum FredMascotMood {
    case neutral
    case happy
    case thinking
    case celebrating
    case locked
}

struct FredMascotMark: View {
    let mood: FredMascotMood

    init(mood: FredMascotMood = .happy) {
        self.mood = mood
    }

    var body: some View {
        ZStack {
            Circle()
                .fill(FredColor.sun)
                .overlay(alignment: .topLeading) {
                    Circle()
                        .fill(.white.opacity(0.34))
                        .frame(width: 34, height: 34)
                        .offset(x: 18, y: 16)
                }
                .frame(width: 92, height: 92)
                .offset(x: -14, y: -8)

            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(FredColor.sky)
                .frame(width: 92, height: 68)
                .rotationEffect(.degrees(-8))
                .shadow(color: FredColor.ink.opacity(0.10), radius: 10, x: 0, y: 6)
                .overlay(alignment: .topLeading) {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(FredColor.mint)
                        .frame(width: 27, height: 18)
                        .padding(.leading, 12)
                        .padding(.top, 12)
                        .rotationEffect(.degrees(-8))
                }

            face

            if mood == .celebrating {
                celebrationMarks
            }
        }
        .frame(width: 118, height: 112)
        .accessibilityHidden(true)
    }

    private var face: some View {
        ZStack {
            HStack(spacing: 22) {
                Circle()
                    .fill(FredColor.ink)
                    .frame(width: 8, height: 10)
                Circle()
                    .fill(FredColor.ink)
                    .frame(width: 8, height: 10)
            }
            .offset(x: 6, y: 6)

            switch mood {
            case .thinking:
                HStack(spacing: 24) {
                    Capsule()
                        .fill(FredColor.ink)
                        .frame(width: 18, height: 3)
                        .rotationEffect(.degrees(-12))
                    Capsule()
                        .fill(FredColor.ink)
                        .frame(width: 18, height: 3)
                        .rotationEffect(.degrees(12))
                }
                .offset(x: 6, y: -9)

                Capsule()
                    .fill(FredColor.ink)
                    .frame(width: 14, height: 7)
                    .offset(x: 6, y: 30)
            case .locked:
                Image(systemName: "lock.fill")
                    .font(.system(size: 18, weight: .black))
                    .foregroundStyle(FredColor.ink)
                    .offset(x: 6, y: 30)
            case .celebrating, .happy, .neutral:
                Capsule()
                    .fill(FredColor.ink)
                    .frame(width: mood == .neutral ? 18 : 28, height: 4)
                    .offset(x: 6, y: 30)
            }
        }
    }

    private var celebrationMarks: some View {
        ZStack {
            Capsule()
                .fill(FredColor.coral)
                .frame(width: 6, height: 22)
                .rotationEffect(.degrees(-28))
                .offset(x: -52, y: -34)

            Capsule()
                .fill(FredColor.violet)
                .frame(width: 6, height: 22)
                .rotationEffect(.degrees(28))
                .offset(x: 54, y: -30)

            Circle()
                .fill(FredColor.mint)
                .frame(width: 10, height: 10)
                .offset(x: 52, y: 30)
        }
    }
}

struct LevelStatusBar: View {
    let progress: LearningProgress
    let wallet: WalletSnapshot

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 14) {
                StatusPill(title: "\(progress.xp)", systemImage: "bolt.fill", color: FredColor.sun)
                StatusPill(title: wallet.readyToSpend.display, systemImage: "creditcard.fill", color: FredColor.sky)
            }

            HStack(spacing: FredSpacing.medium) {
                Image(systemName: "list.bullet")
                    .font(.title2.weight(.black))
                    .foregroundStyle(FredColor.ink)
                    .frame(width: 48, height: 48)

                Text(progress.levelTitle)
                    .font(.system(size: 24, weight: .black, design: .rounded))
                    .foregroundStyle(FredColor.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)

                Spacer()

                ProgressRing(progress: progress.progress)
                    .frame(width: 58, height: 58)
                    .accessibilityLabel("\(Int(progress.progress * 100)) percent to next level")
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .background(FredColor.mist, in: RoundedRectangle(cornerRadius: 24, style: .continuous))

            HStack {
                Text("\(progress.remainingXP) XP to next level")
                Spacer()
                Text("Locked \(wallet.locked.display)")
            }
            .font(.caption.weight(.black))
            .foregroundStyle(FredColor.textSecondary)
        }
    }
}

private struct ProgressRing: View {
    let progress: Double

    var body: some View {
        ZStack {
            Circle()
                .stroke(FredColor.ink.opacity(0.06), lineWidth: 8)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(FredColor.grape, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                .rotationEffect(.degrees(-90))

            Text("\(Int(progress * 100))%")
                .font(.caption.weight(.black))
                .foregroundStyle(FredColor.ink)
        }
    }
}

private struct DotGrid: View {
    var body: some View {
        GeometryReader { proxy in
            let columns = stride(from: 34.0, through: max(34, proxy.size.width - 34), by: 68).map { $0 }
            let rows = stride(from: 42.0, through: max(42, proxy.size.height - 28), by: 70).map { $0 }

            ForEach(rows, id: \.self) { y in
                ForEach(columns, id: \.self) { x in
                    Circle()
                        .fill(FredColor.ink.opacity(0.035))
                        .frame(width: 12, height: 12)
                        .position(x: x, y: y)
                }
            }
        }
        .allowsHitTesting(false)
    }
}

private struct StatusPill: View {
    let title: String
    let systemImage: String
    let color: Color

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.system(size: 18, weight: .black))
                .foregroundStyle(FredColor.ink)
                .frame(width: 40, height: 40)
                .background(color, in: Circle())

            Text(title)
                .lineLimit(1)
                .minimumScaleFactor(0.66)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
            .font(.system(size: 22, weight: .black, design: .rounded))
            .foregroundStyle(FredColor.ink)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .padding(.leading, 12)
            .padding(.trailing, 14)
            .background(FredColor.mist, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

struct MoneyMapView: View {
    let lessons: [MoneyLesson]
    let activeLessonID: MoneyLesson.ID?
    let state: (MoneyLesson) -> QuestNodeState
    let onSelect: (MoneyLesson) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            GeometryReader { proxy in
                let centers = nodeCenters(in: proxy.size)

                ZStack {
                    DotGrid()

                    Path { path in
                        guard let first = centers.first else {
                            return
                        }

                        path.move(to: first)

                        for index in centers.indices.dropFirst() {
                            let previous = centers[index - 1]
                            let current = centers[index]
                            let controlX = index.isMultiple(of: 2) ? proxy.size.width * 0.88 : proxy.size.width * 0.12
                            let midY = (previous.y + current.y) / 2
                            path.addCurve(
                                to: current,
                                control1: CGPoint(x: controlX, y: midY),
                                control2: CGPoint(x: controlX, y: midY)
                            )
                        }
                    }
                    .stroke(FredColor.pathLine.opacity(0.72), style: StrokeStyle(lineWidth: 10, lineCap: .round, lineJoin: .round))
                    .shadow(color: FredColor.grape.opacity(0.10), radius: 1, x: 0, y: 4)

                    ForEach(Array(lessons.enumerated()), id: \.element.id) { index, lesson in
                        QuestNode(
                            lesson: lesson,
                            state: state(lesson),
                            isActive: lesson.id == activeLessonID,
                            action: {
                                HapticsService().playSelection()
                                onSelect(lesson)
                            }
                        )
                        .position(centers[safe: index] ?? CGPoint(x: proxy.size.width / 2, y: 90))
                    }
                }
            }
            .frame(height: mapHeight)
        }
        .padding(.horizontal, 2)
    }

    private var mapHeight: CGFloat {
        max(520, CGFloat(lessons.count) * 150 + 110)
    }

    private func nodeCenters(in size: CGSize) -> [CGPoint] {
        let xPositions = [0.52, 0.76, 0.38, 0.22, 0.56, 0.72]
        return lessons.indices.map { index in
            CGPoint(
                x: size.width * xPositions[index % xPositions.count],
                y: 82 + CGFloat(index) * 145
            )
        }
    }
}

struct QuestNode: View {
    let lesson: MoneyLesson
    let state: QuestNodeState
    let isActive: Bool
    let action: () -> Void

    var body: some View {
        Button {
            action()
        } label: {
            ZStack(alignment: .topTrailing) {
                VStack(spacing: 8) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 30, style: .continuous)
                            .fill(nodeShadowColor)
                            .frame(width: 118, height: 118)
                            .offset(y: 12)

                        RoundedRectangle(cornerRadius: 30, style: .continuous)
                            .fill(nodeColor)
                            .frame(width: 118, height: 118)
                            .overlay(alignment: .topLeading) {
                                RoundedRectangle(cornerRadius: 22, style: .continuous)
                                    .fill(.white.opacity(state == .locked ? 0.42 : 0.24))
                                    .frame(width: 90, height: 76)
                                    .padding(10)
                            }
                            .overlay {
                                RoundedRectangle(cornerRadius: 30, style: .continuous)
                                    .stroke(isActive ? FredColor.ink.opacity(0.18) : .clear, lineWidth: 5)
                            }

                        Image(systemName: iconName)
                            .font(.system(size: 42, weight: .black))
                            .foregroundStyle(iconColor)
                    }

                    Text(lesson.title)
                        .font(.system(size: 15, weight: .black, design: .rounded))
                        .foregroundStyle(FredColor.ink)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .frame(width: 142, height: 38, alignment: .top)
                }

                Text(lesson.reward.display)
                    .font(.caption2.weight(.black))
                    .foregroundStyle(FredColor.ink)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 6)
                    .background(FredColor.sun, in: Capsule())
                    .overlay {
                        Capsule()
                            .stroke(.white.opacity(0.55), lineWidth: 1)
                    }
                    .offset(x: 12, y: -10)
            }
            .opacity(state == .locked ? 0.46 : 1)
        }
        .buttonStyle(FredPressableButtonStyle())
        .disabled(state == .locked)
        .accessibilityLabel("\(lesson.title), unlocks \(lesson.reward.display), \(lesson.xpReward) XP")
    }

    private var nodeColor: Color {
        switch state {
        case .done:
            FredColor.lavender
        case .active:
            FredColor.sun.opacity(0.94)
        case .available:
            FredColor.sky.opacity(0.94)
        case .locked:
            FredColor.mist
        }
    }

    private var nodeShadowColor: Color {
        switch state {
        case .done:
            FredColor.grape
        case .active:
            FredColor.amber
        case .available:
            FredColor.violet
        case .locked:
            FredColor.ink.opacity(0.10)
        }
    }

    private var iconName: String {
        switch state {
        case .done:
            "checkmark"
        case .locked:
            "lock.fill"
        case .active, .available:
            lesson.symbolName
        }
    }

    private var iconColor: Color {
        switch state {
        case .done:
            FredColor.grape
        case .active:
            FredColor.amber.opacity(0.95)
        case .available:
            FredColor.ink
        case .locked:
            FredColor.textSecondary
        }
    }
}

private extension Collection {
    subscript(safe index: Index) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}

struct LessonMissionPanel: View {
    let lesson: MoneyLesson
    let onStartQuiz: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: FredSpacing.large) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Money quest")
                        .font(.caption.weight(.black))
                        .foregroundStyle(FredColor.textSecondary)
                        .textCase(.uppercase)
                    Text(lesson.title)
                        .font(.system(size: 34, weight: .black, design: .rounded))
                        .foregroundStyle(FredColor.ink)
                    Text(lesson.childSummary)
                        .font(.headline.weight(.bold))
                        .foregroundStyle(FredColor.textSecondary)
                }

                Spacer()

                FredMascotMark(mood: .thinking)
                    .scaleEffect(0.76)
                    .frame(width: 92, height: 88)
            }

            ZStack {
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .fill(FredColor.ink)
                    .frame(height: 190)

                VStack(spacing: FredSpacing.small) {
                    Image(systemName: "play.circle.fill")
                        .font(.system(size: 52, weight: .black))
                    Text("\(lesson.durationMinutes) min money story")
                        .font(.title3.weight(.black))
                }
                .foregroundStyle(.white)
            }

            HStack(spacing: FredSpacing.small) {
                FredPill(title: "+\(lesson.xpReward) XP", systemImage: "bolt.fill", color: FredColor.mint)
                FredPill(title: "Unlock \(lesson.reward.display)", systemImage: "dollarsign.circle.fill", color: FredColor.sun)
            }

            Text("Watch the story, answer the quick check, and Fred moves money from locked to ready.")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(FredColor.textSecondary)

            Button(action: onStartQuiz) {
                Label("Start quiz", systemImage: "questionmark.circle.fill")
                    .font(.headline.weight(.black))
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(FredColor.violet)
        }
        .fredCard(radius: 32)
    }
}

struct QuestCompleteView: View {
    let lesson: MoneyLesson
    let progress: LearningProgress
    let onDone: () -> Void

    var body: some View {
        VStack(spacing: FredSpacing.large) {
            FredMascotMark(mood: .celebrating)
                .scaleEffect(1.42)
                .frame(height: 150)

            VStack(spacing: 6) {
                Text("\(lesson.reward.display) unlocked")
                    .font(.system(size: 38, weight: .black, design: .rounded))
                    .foregroundStyle(FredColor.ink)
                    .minimumScaleFactor(0.78)
                    .lineLimit(1)

                Text("You finished \(lesson.title) and earned \(lesson.xpReward) XP.")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(FredColor.textSecondary)
                    .multilineTextAlignment(.center)
            }

            VStack(alignment: .leading, spacing: 10) {
                Text(progress.levelTitle)
                    .font(.title3.weight(.black))
                    .foregroundStyle(FredColor.ink)

                ProgressView(value: progress.progress)
                    .tint(FredColor.violet)

                Text("\(progress.remainingXP) XP to the next level")
                    .font(.caption.weight(.black))
                    .foregroundStyle(FredColor.textSecondary)
            }
            .padding(FredSpacing.large)
            .background(FredColor.cloud, in: RoundedRectangle(cornerRadius: 26, style: .continuous))

            Button(action: onDone) {
                Label("Back to Money Map", systemImage: "map.fill")
                    .font(.headline.weight(.black))
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(FredColor.violet)
        }
        .padding(FredSpacing.large)
        .background(.white, in: RoundedRectangle(cornerRadius: 34, style: .continuous))
        .shadow(color: FredColor.ink.opacity(0.08), radius: 18, x: 0, y: 10)
    }
}
