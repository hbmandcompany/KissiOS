import Foundation
import Combine

@MainActor
final class GalleryViewModel: ObservableObject {
    @Published private(set) var completed: [KissSession] = []

    func refresh(kiss: KissRepository) {
        completed = kiss.sessions
            .filter {
                if case .completed = $0.status { return true }
                return false
            }
            .sorted { $0.createdAt > $1.createdAt }
    }
}
