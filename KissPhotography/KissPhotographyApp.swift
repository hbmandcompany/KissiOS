import SwiftUI

@main
struct KissPhotographyApp: App {
    @StateObject private var router = AppRouter()
    @StateObject private var environment = AppEnvironment()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(router)
                .environmentObject(environment.authRepository)
                .environmentObject(environment.kissRepository)
                .preferredColorScheme(.dark)
        }
    }
}
