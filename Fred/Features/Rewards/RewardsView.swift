import SwiftUI

struct RewardsView: View {
    @Bindable var appModel: FredAppModel

    var body: some View {
        ScrollView {
            VStack(spacing: FredSpacing.large) {
                FredSectionHeader("Reward goals", subtitle: "A clear place for bigger wishes.")

                ForEach(appModel.rewards) { reward in
                    VStack(alignment: .leading, spacing: FredSpacing.medium) {
                        HStack {
                            Image(systemName: reward.symbolName)
                                .font(.title2)
                                .frame(width: 50, height: 50)
                                .background(FredColor.mint.opacity(0.28), in: RoundedRectangle(cornerRadius: 18, style: .continuous))

                            VStack(alignment: .leading) {
                                Text(reward.title)
                                    .font(.title3.weight(.black))
                                Text("\(reward.saved.display) saved of \(reward.target.display)")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(FredColor.textSecondary)
                            }
                        }

                        ProgressView(value: reward.progress)
                            .tint(FredColor.mint)

                        Text("Keep going. Small saves turn into big choices.")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(FredColor.textSecondary)
                    }
                    .foregroundStyle(FredColor.ink)
                    .fredCard()
                }
            }
            .padding(FredSpacing.large)
        }
        .background(FredColor.cloud)
        .navigationTitle("Rewards")
    }
}

#Preview {
    NavigationStack {
        RewardsView(appModel: FredAppModel())
    }
}
