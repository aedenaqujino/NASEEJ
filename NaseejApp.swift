import SwiftUI
import UIKit

@main
struct NaseejApp: App {
    @State private var store = AppStore()

    init() {
        let appearance = UITabBarAppearance()
        appearance.configureWithDefaultBackground()
        appearance.backgroundColor = UIColor(red: 0.13, green: 0.02, blue: 0.04, alpha: 0.94)
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .preferredColorScheme(.dark)
                .tint(Theme.gold)
        }
    }
}

/// Shows the weaving intro, then the app. The intro can be replayed from the Me tab.
struct RootView: View {
    @Environment(AppStore.self) private var store
    @State private var showLaunch = true

    var body: some View {
        ZStack {
            MainTabView()
            if showLaunch {
                WeavingLaunchView {
                    withAnimation(.easeInOut(duration: 0.6)) { showLaunch = false }
                }
                .transition(.opacity)
                .zIndex(1)
            }
        }
        .onChange(of: store.replayIntroToken) { _, _ in
            withAnimation(.easeInOut(duration: 0.4)) { showLaunch = true }
        }
    }
}

struct MainTabView: View {
    enum Tab: Hashable { case learn, lens, lineage, market, me }
    @State private var tab: Tab = .learn

    var body: some View {
        TabView(selection: $tab) {
            LearnView()
                .tabItem { Label("Learn", systemImage: "book.closed") }
                .tag(Tab.learn)
            SaduLensView()
                .tabItem { Label("Lens", systemImage: "camera.viewfinder") }
                .tag(Tab.lens)
            LineageView()
                .tabItem { Label("Lineage", systemImage: "point.3.connected.trianglepath.dotted") }
                .tag(Tab.lineage)
            MarketView()
                .tabItem { Label("Market", systemImage: "bag") }
                .tag(Tab.market)
            ProfileView()
                .tabItem { Label("Me", systemImage: "person.crop.circle") }
                .tag(Tab.me)
        }
        .onChange(of: tab) { _, _ in Haptics.select() }
        .overlay(alignment: .top) { ToastView() }
    }
}

/// Small confirmation banner that slides in from the top and hides itself.
struct ToastView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        VStack {
            if let toast = store.toast {
                Label(toast.text, systemImage: toast.icon)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.cream)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        Capsule()
                            .fill(Theme.crimson)
                            .shadow(color: .black.opacity(0.35), radius: 12, y: 6)
                    )
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .id(toast.id)
                    .task(id: toast.id) {
                        try? await Task.sleep(nanoseconds: 2_300_000_000)
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                            if store.toast?.id == toast.id { store.toast = nil }
                        }
                    }
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: store.toast)
        .padding(.top, 6)
        .allowsHitTesting(false)
    }
}
