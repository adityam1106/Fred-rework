import SwiftUI

struct ParentAreaView: View {
    @Bindable var appModel: FredAppModel

    var body: some View {
        ScrollView {
            VStack(spacing: FredSpacing.large) {
                FredSectionHeader("Parent area", subtitle: "Native account controls will live behind Sign in with Apple.")

                VStack(spacing: FredSpacing.medium) {
                    ParentSettingRow(title: "Weekly limit", value: appModel.child.weeklyLimit.display, systemImage: "slider.horizontal.3")
                    ParentSettingRow(title: "Stores", value: "Allowed", systemImage: "storefront.fill")
                    ParentSettingRow(title: "Games", value: "Ask first", systemImage: "gamecontroller.fill")
                    ParentSettingRow(title: "Food", value: "Allowed", systemImage: "fork.knife")
                }
                .fredCard()

                Button {
                    appModel.toggleCardLock()
                } label: {
                    Label(appModel.card.isFrozen ? "Unlock card" : "Freeze card", systemImage: appModel.card.isFrozen ? "lock.open.fill" : "lock.fill")
                        .font(.headline.weight(.black))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(appModel.card.isFrozen ? .green : FredColor.ink)
            }
            .padding(FredSpacing.large)
        }
        .background(FredColor.cloud)
        .navigationTitle("Parent")
    }
}

private struct ParentSettingRow: View {
    let title: String
    let value: String
    let systemImage: String

    var body: some View {
        HStack(spacing: FredSpacing.medium) {
            Image(systemName: systemImage)
                .frame(width: 42, height: 42)
                .background(FredColor.cloud, in: RoundedRectangle(cornerRadius: 15, style: .continuous))

            Text(title)
                .font(.headline.weight(.black))

            Spacer()

            Text(value)
                .font(.subheadline.weight(.black))
                .foregroundStyle(FredColor.textSecondary)
        }
        .foregroundStyle(FredColor.ink)
    }
}

#Preview {
    NavigationStack {
        ParentAreaView(appModel: FredAppModel())
    }
}
