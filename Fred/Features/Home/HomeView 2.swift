import SwiftUI

struct HomeView: View {
    @Bindable var appModel: FredAppModel

    var body: some View {
        ScrollView {
            VStack(spacing: FredSpacing.large) {
                WalletOverviewCard(
                    childName: appModel.child.preferredName,
                    wallet: appModel.wallet,
                    card: appModel.card
                )

                UnlockCard(
                    activeLesson: appModel.activeLesson,
                    onStart: {
                        appModel.selectedTab = .lessons
                    }
                )

                HStack(spacing: FredSpacing.medium) {
                    StatTile(
                        title: "Goal",
                        value: appModel.rewards.first?.title ?? "Pick one",
                        detail: appModel.rewards.first.map { "\($0.saved.display) of \($0.target.display)" } ?? "Start saving",
                        systemImage: "flag.fill",
                        color: FredColor.mint
                    )

                    StatTile(
                        title: "Allowance",
                        value: appModel.wallet.allowanceDay,
                        detail: "\(appModel.child.weeklyLimit.display) weekly limit",
                        systemImage: "calendar",
                        color: FredColor.sky
                    )
                }

                ParentMessageCard()
            }
            .padding(FredSpacing.large)
        }
        .background(FredColor.cloud)
        .navigationTitle("Hi, \(appModel.child.preferredName)")
    }
}

private struct WalletOverviewCard: View {
    let childName: String
    let wallet: WalletSnapshot
    let card: ChildCard

    var body: some View {
        HStack(spacing: FredSpacing.medium) {
            VStack(alignment: .leading, spacing: FredSpacing.medium) {
                Text("Ready to spend")
                    .font(.caption.weight(.black))
                    .foregroundStyle(FredColor.textSecondary)
                    .textCase(.uppercase)

                Text(wallet.readyToSpend.display)
                    .font(.system(size: 48, weight: .black, design: .rounded))
                    .foregroundStyle(FredColor.ink)
                    .minimumScaleFactor(0.72)
                    .lineLimit(1)

                HStack(spacing: FredSpacing.small) {
                    BalancePill(title: "Saved", amount: wallet.saved, color: FredColor.mint.opacity(0.28))
                    BalancePill(title: "Locked", amount: wallet.locked, color: FredColor.amber.opacity(0.28))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            MiniCardView(name: childName, lastFourDigits: card.lastFourDigits)
        }
        .fredCard()
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Ready to spend \(wallet.readyToSpend.display). Saved \(wallet.saved.display). Locked \(wallet.locked.display).")
    }
}

private struct BalancePill: View {
    let title: String
    let amount: MoneyAmount
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.caption2.weight(.black))
                .foregroundStyle(FredColor.textSecondary)
            Text(amount.display)
                .font(.headline.weight(.black))
                .foregroundStyle(FredColor.ink)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(color, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

private struct MiniCardView: View {
    let name: String
    let lastFourDigits: String

    var body: some View {
        VStack(alignment: .leading) {
            Image(systemName: "wave.3.right")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .trailing)

            Spacer()

            Text("fred")
                .font(.title2.weight(.black))

            Text("\(name.uppercased())  \(lastFourDigits)")
                .font(.caption.weight(.black))
        }
        .foregroundStyle(FredColor.ink)
        .frame(width: 118, height: 154)
        .padding(16)
        .background(FredColor.sky, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
    }
}

private struct UnlockCard: View {
    let activeLesson: MoneyLesson?
    let onStart: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: FredSpacing.medium) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Today's unlock")
                        .font(.title3.weight(.black))
                    Text(activeLesson.map { "Finish \($0.title) to release \($0.reward.display)" } ?? "All lessons complete")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.white.opacity(0.74))
                }

                Spacer()

                Text("2 of 3")
                    .font(.caption.weight(.black))
                    .foregroundStyle(FredColor.ink)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(.white, in: Capsule())
            }

            Text("Fred separates ready money from locked money so spending feels clear.")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Color.white.opacity(0.82))

            ProgressRoad(steps: [
                ProgressRoadStep(title: "Watch", systemImage: "play.circle.fill", isDone: true, isActive: false),
                ProgressRoadStep(title: "Quiz", systemImage: "questionmark.circle.fill", isDone: false, isActive: true),
                ProgressRoadStep(title: "Unlock", systemImage: "lock.open.fill", isDone: false, isActive: false),
            ])

            Button(action: onStart) {
                Label("Start quest", systemImage: "play.fill")
                    .font(.headline.weight(.black))
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(FredColor.violet)
        }
        .foregroundStyle(.white)
        .padding(FredSpacing.large)
        .background(FredColor.ink, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
    }
}

private struct StatTile: View {
    let title: String
    let value: String
    let detail: String
    let systemImage: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: systemImage)
                .font(.headline)
                .foregroundStyle(FredColor.ink)
                .frame(width: 42, height: 42)
                .background(color, in: RoundedRectangle(cornerRadius: 15, style: .continuous))

            Text(title)
                .font(.caption.weight(.black))
                .foregroundStyle(FredColor.textSecondary)
                .textCase(.uppercase)

            Text(value)
                .font(.title3.weight(.black))
                .foregroundStyle(FredColor.ink)
                .lineLimit(1)

            Text(detail)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(FredColor.textSecondary)
        }
        .frame(maxWidth: .infinity, minHeight: 150, alignment: .topLeading)
        .fredCard(radius: 24)
    }
}

private struct ParentMessageCard: View {
    var body: some View {
        HStack(spacing: FredSpacing.medium) {
            Image(systemName: "person.crop.circle.fill")
                .font(.largeTitle)
                .foregroundStyle(FredColor.ink)

            VStack(alignment: .leading, spacing: 3) {
                Text("Parent added $12")
                    .font(.headline.weight(.black))
                    .foregroundStyle(FredColor.ink)
                Text("Learning unlocks a little at a time. No surprise spending.")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(FredColor.textSecondary)
            }
        }
        .padding(FredSpacing.large)
        .background(FredColor.amber.opacity(0.28), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

#Preview {
    NavigationStack {
        HomeView(appModel: FredAppModel())
    }
}
