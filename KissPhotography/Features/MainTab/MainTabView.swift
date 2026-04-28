import SwiftUI
import UIKit

struct MainTabView: View {
    @EnvironmentObject private var router: AppRouter
    @EnvironmentObject private var kiss: KissRepository
    @EnvironmentObject private var auth: AuthRepository

    var body: some View {
        TabView(selection: $router.selectedTab) {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house")
                }
                .tag(MainTab.home)

            GalleryView()
                .tabItem {
                    Label("My Kisses", systemImage: "square.grid.2x2")
                }
                .tag(MainTab.gallery)

            ProfileSettingsView()
                .tabItem {
                    Label("Profile", systemImage: "person.crop.circle")
                }
                .tag(MainTab.profile)
        }
        .tint(AppColors.crimsonGlow)
        .onAppear {
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor(red: 0.067, green: 0.067, blue: 0.067, alpha: 1)
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
        .fullScreenCover(isPresented: $router.showCreationFlow, onDismiss: {
            router.pendingRankingSessionID = nil
        }) {
            PhotoCreationFlowView(resumeSessionID: router.pendingRankingSessionID)
                .environmentObject(router)
                .environmentObject(kiss)
                .environmentObject(auth)
        }
    }
}
