import SwiftUI

struct ChildProfileView: View {
    @Bindable var appModel: FredAppModel

    var body: some View {
        ScrollView {
            VStack(spacing: FredSpacing.large) {
                VStack(spacing: FredSpacing.medium) {
                    Image(systemName: "face.smiling.fill")
                        .font(.system(size: 56))
                        .foregroundStyle(FredColor.ink)
                        .frame(width: 108, height: 108)
                        .background(FredColor.sun, in: Circle())

                    Text(appModel.child.preferredName)
                        .font(.largeTitle.weight(.black))

                    Text("Stage 1 - age \(appModel.child.age)")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(FredColor.textSecondary)
                }
                .frame(maxWidth: .infinity)
                .fredCard()

                VStack(alignment: .leading, spacing: FredSpacing.medium) {
                    FredSectionHeader("What Fred shows me")
                    ProfileRule(title: "Ready money", description: "Money that can be spent now.", color: FredColor.sky)
                    ProfileRule(title: "Locked money", description: "Money waiting for a lesson and quiz.", color: FredColor.amber)
                    ProfileRule(title: "Saved money", description: "Money kept for a bigger goal.", color: FredColor.mint)
                }
                .fredCard()
            }
            .padding(FredSpacing.large)
        }
        .background(FredColor.cloud)
        .navigationTitle("Profile")
    }
}

private struct ProfileRule: View {
    let title: String
    let description: String
    let color: Color

    var body: some View {
        HStack(alignment: .top, spacing: FredSpacing.medium) {
            Circle()
                .fill(color)
                .frame(width: 14, height: 14)
                .padding(.top, 5)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.headline.weight(.black))
                Text(description)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(FredColor.textSecondary)
            }
        }
    }
}

#Preview {
    NavigationStack {
        ChildProfileView(appModel: FredAppModel())
    }
}
