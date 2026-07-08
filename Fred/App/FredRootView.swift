import SwiftUI

struct FredRootView: View {
    @Bindable var appModel: FredAppModel

    var body: some View {
        TabView(selection: $appModel.selectedTab) {
            NavigationStack {
                HomeView(appModel: appModel)
            }
            .tag(AppTab.home)
            .tabItem {
                Label(AppTab.home.title, systemImage: AppTab.home.symbolName)
            }

            NavigationStack {
                LessonsView(appModel: appModel)
            }
            .tag(AppTab.lessons)
            .tabItem {
                Label(AppTab.lessons.title, systemImage: AppTab.lessons.symbolName)
            }

            NavigationStack {
                WalletView(appModel: appModel)
            }
            .tag(AppTab.wallet)
            .tabItem {
                Label(AppTab.wallet.title, systemImage: AppTab.wallet.symbolName)
            }

            NavigationStack {
                RewardsView(appModel: appModel)
            }
            .tag(AppTab.rewards)
            .tabItem {
                Label(AppTab.rewards.title, systemImage: AppTab.rewards.symbolName)
            }

            NavigationStack {
                ChildProfileView(appModel: appModel)
            }
            .tag(AppTab.childProfile)
            .tabItem {
                Label(AppTab.childProfile.title, systemImage: AppTab.childProfile.symbolName)
            }

        }
        .tint(FredColor.ink)
        .onChange(of: appModel.selectedTab) {
            HapticsService().playSelection()
        }
    }
}

#Preview {
    FredRootView(appModel: FredAppModel())
}
