import Foundation
import Combine

@MainActor
final class HomeViewModel: ObservableObject {
    @Published private(set) var recentSessions: [KissSession] = []

    func refresh(kiss: KissRepository) {
        recentSessions = kiss.recentSessions(limit: 16)
    }
}
