import Foundation
import Combine

@MainActor
final class RankingViewModel: ObservableObject {
    @Published var favoritesOrdered: [KissCandidate] = []
    @Published var selected: KissCandidate?

    func load(from session: KissSession) {
        favoritesOrdered = session.candidates
            .filter { $0.isFavorite && !$0.isRejected }
            .sorted { $0.sortOrder < $1.sortOrder }

        if favoritesOrdered.isEmpty {
            favoritesOrdered = session.candidates
                .filter { !$0.isRejected }
                .sorted { $0.sortOrder < $1.sortOrder }
                .prefix(6)
                .map { $0 }
        }
    }

    func move(from source: IndexSet, to destination: Int) {
        favoritesOrdered.move(fromOffsets: source, toOffset: destination)
    }

    func mergedOrdering(session: KissSession) -> [KissCandidate] {
        let favoriteIDs = Set(favoritesOrdered.map(\.id))
        let rest = session.candidates.filter { !favoriteIDs.contains($0.id) }
        return favoritesOrdered + rest
    }
}
