import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @EnvironmentObject private var player: PlayerViewModel
    @State private var selectedTab = AppTab.home
    @State private var showingImporter = false
    @State private var showingPlayer = false
    @State private var showingError = false

    var body: some View {
        ZStack {
            MystifyBackground()
            VStack(spacing: 0) {
                Group {
                    switch selectedTab {
                    case .home:
                        HomeView(onImport: { showingImporter = true }, onShowPlayer: { showingPlayer = true })
                    case .search:
                        SearchView(onShowPlayer: { showingPlayer = true })
                    case .library:
                        LibraryView(onImport: { showingImporter = true }, onShowPlayer: { showingPlayer = true })
                    case .settings:
                        SettingsView()
                    }
                }
                if player.currentTrack != nil {
                    MiniPlayer { showingPlayer = true }
                        .padding(.horizontal, 12)
                        .padding(.top, 8)
                }
                BottomNavigation(selectedTab: $selectedTab)
            }
        }
        .preferredColorScheme(.dark)
        .fileImporter(isPresented: $showingImporter, allowedContentTypes: [.audio], allowsMultipleSelection: true) { result in
            switch result {
            case .success(let urls): Task { await player.importFiles(urls) }
            case .failure(let error): player.lastError = error.localizedDescription
            }
        }
        .sheet(isPresented: $showingPlayer) {
            if player.currentTrack != nil {
                NowPlayingView()
                    .environmentObject(player)
                    .presentationDetents([.large])
                    .presentationDragIndicator(.visible)
            }
        }
        .onChange(of: player.lastError) { value in showingError = value != nil }
        .alert("Mystify", isPresented: $showingError) {
            Button("OK") { player.lastError = nil }
        } message: { Text(player.lastError ?? "An unexpected error occurred.") }
    }
}

enum AppTab: String, CaseIterable {
    case home, search, library, settings
    var title: String { rawValue.capitalized }
    var symbol: String {
        switch self {
        case .home: return "house.fill"
        case .search: return "magnifyingglass"
        case .library: return "square.stack.fill"
        case .settings: return "slider.horizontal.3"
        }
    }
}

private struct BottomNavigation: View {
    @Binding var selectedTab: AppTab
    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases, id: \.self) { tab in
                Button { selectedTab = tab } label: {
                    VStack(spacing: 5) {
                        Image(systemName: tab.symbol).font(.system(size: 18, weight: .semibold))
                        Text(tab.title).font(.system(size: 10, weight: .medium))
                    }
                    .foregroundStyle(selectedTab == tab ? Color.mystifyAccent : Color.mystifySecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 12)
                    .padding(.bottom, 7)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .background(.ultraThinMaterial)
        .overlay(alignment: .top) { Rectangle().fill(.white.opacity(0.06)).frame(height: 1) }
    }
}
