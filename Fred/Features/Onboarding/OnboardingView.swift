import SwiftUI

struct OnboardingView: View {
    var body: some View {
        VStack(spacing: FredSpacing.large) {
            Image(systemName: "creditcard.and.123")
                .font(.system(size: 62, weight: .bold))
                .foregroundStyle(FredColor.ink)
                .frame(width: 132, height: 132)
                .background(FredColor.sky, in: RoundedRectangle(cornerRadius: 36, style: .continuous))

            VStack(spacing: 8) {
                Text("Meet Fred")
                    .font(.largeTitle.weight(.black))
                Text("A child-friendly banking app where learning unlocks spending.")
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(FredColor.textSecondary)
                    .multilineTextAlignment(.center)
            }

            Button("Set up Stage 1") {}
                .buttonStyle(.borderedProminent)
                .tint(FredColor.violet)
        }
        .padding(FredSpacing.xLarge)
        .background(FredColor.cloud)
    }
}

#Preview {
    OnboardingView()
}
