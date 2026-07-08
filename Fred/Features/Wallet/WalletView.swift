import SwiftUI

struct WalletView: View {
    @Bindable var appModel: FredAppModel

    var body: some View {
        ScrollView {
            VStack(spacing: FredSpacing.large) {
                WalletHeroCard(
                    childName: appModel.child.preferredName,
                    wallet: appModel.wallet,
                    card: appModel.card
                )

                HStack(spacing: FredSpacing.small) {
                    WalletBalanceTile(title: "Ready", amount: appModel.wallet.readyToSpend, color: FredColor.sky, systemImage: "checkmark.circle.fill")
                    WalletBalanceTile(title: "Locked", amount: appModel.wallet.locked, color: FredColor.amber, systemImage: "lock.fill")
                    WalletBalanceTile(title: "Saved", amount: appModel.wallet.saved, color: FredColor.mint, systemImage: "flag.fill")
                }

                WalletRuleCard()

                CardDetailsPanel(card: appModel.card)
            }
            .padding(FredSpacing.large)
        }
        .background(FredColor.cloud)
        .navigationTitle("Wallet")
    }
}

private struct WalletHeroCard: View {
    let childName: String
    let wallet: WalletSnapshot
    let card: ChildCard

    var body: some View {
        VStack(alignment: .leading, spacing: FredSpacing.large) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Ready to spend")
                        .font(.caption.weight(.black))
                        .foregroundStyle(FredColor.textSecondary)
                        .textCase(.uppercase)

                    Text(wallet.readyToSpend.display)
                        .font(.system(size: 48, weight: .black, design: .rounded))
                        .foregroundStyle(FredColor.ink)
                        .minimumScaleFactor(0.70)
                        .lineLimit(1)

                    Text("Money moves here when a quest is complete.")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(FredColor.textSecondary)
                }

                Spacer()

                FredMascotMark(mood: .neutral)
                    .scaleEffect(0.68)
                    .frame(width: 78, height: 72)
            }

            StageOneCardView(name: childName, lastFourDigits: card.lastFourDigits)
                .frame(maxWidth: .infinity)
        }
        .fredCard(radius: 32)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Ready to spend \(wallet.readyToSpend.display). Card ending in \(card.lastFourDigits).")
    }
}

private struct StageOneCardView: View {
    let name: String
    let lastFourDigits: String

    var body: some View {
        VStack(alignment: .leading, spacing: FredSpacing.medium) {
            HStack {
                Text("fred")
                    .font(.title.weight(.black))

                Spacer()

                Image(systemName: "wave.3.right")
                    .font(.title3.weight(.black))
            }

            Spacer()

            HStack {
                Text(name.uppercased())
                Spacer()
                Text(lastFourDigits)
            }
            .font(.headline.weight(.black))
        }
        .foregroundStyle(FredColor.ink)
        .padding(24)
        .frame(height: 198)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .fill(FredColor.sky)

                Circle()
                    .fill(.white.opacity(0.20))
                    .frame(width: 150, height: 150)
                    .offset(x: 108, y: -62)

                Circle()
                    .fill(FredColor.mint.opacity(0.44))
                    .frame(width: 86, height: 86)
                    .offset(x: -110, y: 72)
            }
        )
    }
}

private struct WalletBalanceTile: View {
    let title: String
    let amount: MoneyAmount
    let color: Color
    let systemImage: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: systemImage)
                .font(.headline.weight(.black))
                .foregroundStyle(FredColor.ink)
                .frame(width: 38, height: 38)
                .background(.white.opacity(0.60), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

            Text(title)
                .font(.caption.weight(.black))
                .foregroundStyle(FredColor.textSecondary)
                .textCase(.uppercase)

            Text(amount.display)
                .font(.title3.weight(.black))
                .foregroundStyle(FredColor.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.68)
        }
        .frame(maxWidth: .infinity, minHeight: 132, alignment: .topLeading)
        .padding(14)
        .background(color.opacity(0.58), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

private struct WalletRuleCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: FredSpacing.medium) {
            FredSectionHeader("How money unlocks", subtitle: "Simple rules for safe spending.")

            WalletRuleRow(color: FredColor.sky, title: "Ready", explanation: "Can be used with the card or Apple Pay.")
            WalletRuleRow(color: FredColor.amber, title: "Locked", explanation: "Waits for a lesson and quiz.")
            WalletRuleRow(color: FredColor.mint, title: "Saved", explanation: "Stays put for a bigger goal.")
        }
        .fredCard(radius: 30)
    }
}

private struct WalletRuleRow: View {
    let color: Color
    let title: String
    let explanation: String

    var body: some View {
        HStack(alignment: .top, spacing: FredSpacing.medium) {
            Circle()
                .fill(color)
                .frame(width: 14, height: 14)
                .padding(.top, 5)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.headline.weight(.black))
                    .foregroundStyle(FredColor.ink)
                Text(explanation)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(FredColor.textSecondary)
            }
        }
    }
}

private struct CardDetailsPanel: View {
    let card: ChildCard

    var body: some View {
        VStack(alignment: .leading, spacing: FredSpacing.medium) {
            FredSectionHeader("Card details")

            DetailRow(title: "Apple Pay", value: card.isApplePayReady ? "Ready" : "Set up", systemImage: "apple.logo")
            DetailRow(title: "Card", value: card.isFrozen ? "Frozen" : "Active", systemImage: card.isFrozen ? "lock.fill" : "lock.open.fill")
            DetailRow(title: "Allowed", value: card.allowedCategories.joined(separator: ", "), systemImage: "checkmark.shield.fill")
        }
        .fredCard(radius: 30)
    }
}

private struct DetailRow: View {
    let title: String
    let value: String
    let systemImage: String

    var body: some View {
        HStack(spacing: FredSpacing.medium) {
            Image(systemName: systemImage)
                .font(.headline.weight(.black))
                .foregroundStyle(FredColor.ink)
                .frame(width: 42, height: 42)
                .background(FredColor.cloud, in: RoundedRectangle(cornerRadius: 15, style: .continuous))

            Text(title)
                .font(.headline.weight(.black))
                .foregroundStyle(FredColor.ink)

            Spacer()

            Text(value)
                .font(.subheadline.weight(.black))
                .foregroundStyle(FredColor.textSecondary)
                .multilineTextAlignment(.trailing)
        }
    }
}

#Preview {
    NavigationStack {
        WalletView(appModel: FredAppModel())
    }
}
