import SwiftUI

struct RootView: View {
    @EnvironmentObject private var store: NoxisStore

    var body: some View {
        TabView {
            CardsView()
                .tabItem { Label("Карты", systemImage: "rectangle.stack.fill") }
            WallpapersView()
                .tabItem { Label("Обои", systemImage: "photo.fill") }
            PasscodeView()
                .tabItem { Label("Пинкод", systemImage: "lock.fill") }
            SystemView()
                .tabItem { Label("Система", systemImage: "slider.horizontal.3") }
        }
        .background(Color(uiColor: .systemBackground))
    }
}

struct NoxisHeader: View {
    var subtitle: String
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("NOXIS")
                .font(.system(size: 31, weight: .black, design: .rounded))
                .tracking(2.2)
            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 8)
    }
}

struct EmptyState: View {
    var symbol: String
    var title: String
    var detail: String
    var body: some View {
        ContentUnavailableView(title, systemImage: symbol, description: Text(detail))
            .padding(.top, 24)
    }
}
