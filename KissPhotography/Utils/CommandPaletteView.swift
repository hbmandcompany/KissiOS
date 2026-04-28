import SwiftUI

struct CommandPaletteView: View {
    @Binding var isPresented: Bool
    @EnvironmentObject private var router: AppRouter
    @EnvironmentObject private var kiss: KissRepository

    @State private var query = ""

    private struct Item: Identifiable {
        let id: String
        let title: String
        let subtitle: String
        let icon: String
        let keywords: [String]
        let action: () -> Void
    }

    private var items: [Item] {
        [
            Item(
                id: "new",
                title: "Create New Kiss",
                subtitle: "Open the synthesis atelier",
                icon: "sparkles",
                keywords: ["create", "new", "kiss", "generate"],
                action: {
                    router.showCreationFlow = true
                }
            ),
            Item(
                id: "gallery",
                title: "Open My Kisses",
                subtitle: "Browse completed packs",
                icon: "square.grid.2x2",
                keywords: ["gallery", "kisses", "archive"],
                action: {
                    router.selectedTab = .gallery
                }
            ),
            Item(
                id: "profile",
                title: "Open Profile",
                subtitle: "Credits, subscription, sign out",
                icon: "person.crop.circle",
                keywords: ["profile", "settings", "account"],
                action: {
                    router.selectedTab = .profile
                }
            ),
            Item(
                id: "refresh",
                title: "Refresh mock sessions",
                subtitle: "Re-seed demo data if empty",
                icon: "arrow.clockwise",
                keywords: ["refresh", "demo", "seed"],
                action: {
                    kiss.seedDemoSessionsIfEmpty()
                }
            )
        ]
    }

    private var filtered: [Item] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return items }
        return items.filter { item in
            item.title.lowercased().contains(q)
                || item.subtitle.lowercased().contains(q)
                || item.keywords.contains { $0.contains(q) }
        }
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(filtered) { item in
                    Button {
                        AppHaptics.light()
                        item.action()
                        isPresented = false
                    } label: {
                        HStack(spacing: 14) {
                            Image(systemName: item.icon)
                                .font(.system(size: 18, weight: .medium))
                                .foregroundStyle(AppColors.crimsonGlow)
                                .frame(width: 28)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.title)
                                    .font(AppTypography.body(16, weight: .semibold))
                                    .foregroundStyle(AppColors.textPrimary)
                                Text(item.subtitle)
                                    .font(AppTypography.caption(12, weight: .medium))
                                    .foregroundStyle(AppColors.textSecondary)
                            }
                            Spacer()
                        }
                        .padding(.vertical, 6)
                    }
                    .listRowBackground(AppColors.graphite.opacity(0.75))
                }
            }
            .scrollContentBackground(.hidden)
            .background(AppColors.voidBlack)
            .navigationTitle("Command palette")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $query, prompt: "Jump to…")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        isPresented = false
                    }
                    .foregroundStyle(AppColors.silver)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
