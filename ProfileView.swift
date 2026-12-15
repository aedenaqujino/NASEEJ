import SwiftUI

struct ProfileView: View {
    @Environment(AppStore.self) private var store
    @State private var confirmReset = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    stats
                    if store.data.badges.contains(.certified) {
                        certificate
                    }
                    badges
                    settings
                }
                .padding()
            }
            .background(Theme.backgroundGradient.ignoresSafeArea())
            .navigationTitle("Me")
            .confirmationDialog("Reset all progress?", isPresented: $confirmReset, titleVisibility: .visible) {
                Button("Reset everything", role: .destructive) { store.resetAll() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Lessons, badges, scans, bookings and your place in the lineage will be cleared.")
            }
        }
    }

    private var header: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle().stroke(Theme.cream.opacity(0.1), lineWidth: 6)
                Circle()
                    .trim(from: 0, to: store.levelProgress)
                    .stroke(Theme.gold, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.spring(response: 0.6, dampingFraction: 0.8), value: store.levelProgress)
                InitialsAvatar(name: store.data.userName, size: 66)
            }
            .frame(width: 84, height: 84)
            VStack(alignment: .leading, spacing: 6) {
                TextField("Your name", text: Binding(get: { store.data.userName }, set: { store.rename($0) }))
                    .font(Theme.serif(24))
                    .submitLabel(.done)
                Text("Level \(store.level) · \(store.data.xp) XP").foregroundStyle(Theme.sand)
                Label("\(store.data.streak)-day streak", systemImage: "flame.fill")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .card()
    }

    private var stats: some View {
        let invited = store.learners(of: LineageNode.youID).count
        let items: [(value: String, label: String, icon: String)] = [
            ("\(store.data.completedLessons.count)/\(store.lessons.count)", "Lessons woven", "book.closed"),
            ("\(store.data.scans.count)", "Lens scans saved", "camera.viewfinder"),
            ("\(invited)", "Learners you invited", "person.2"),
            ("\(store.data.purchases.count + store.data.bookings.count)", "Pieces and workshops", "bag")
        ]
        return LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
            ForEach(items, id: \.label) { item in
                VStack(alignment: .leading, spacing: 6) {
                    Image(systemName: item.icon).foregroundStyle(Theme.gold)
                    Text(item.value).font(.title2.weight(.bold)).contentTransition(.numericText())
                    Text(item.label).font(.caption).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .card(padding: 14)
            }
        }
    }

    private var certificate: some View {
        VStack(spacing: 8) {
            Image(systemName: "rosette").font(.largeTitle).foregroundStyle(Theme.gold)
            Text("Naseej Certified Weaver").font(Theme.serif(22))
            Text("Awarded to \(store.data.userName) for completing every level, taught by Al Dhafra's master weavers.")
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Theme.crimson.opacity(0.35)))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(Theme.gold, lineWidth: 2))
    }

    private var badges: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Badges").font(Theme.serif(21))
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 12)], spacing: 12) {
                ForEach(Badge.allCases) { badge in
                    let earned = store.data.badges.contains(badge)
                    VStack(spacing: 6) {
                        Image(systemName: badge.icon)
                            .font(.title2)
                            .foregroundStyle(earned ? Theme.gold : Color.secondary)
                            .frame(width: 52, height: 52)
                            .background(Circle().fill(earned ? Theme.crimson : Color.white.opacity(0.06)))
                        Text(badge.title)
                            .font(.caption.weight(.semibold))
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                        Text(badge.detail)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .opacity(earned ? 1 : 0.5)
                    .scaleEffect(earned ? 1 : 0.96)
                    .animation(.spring(response: 0.5, dampingFraction: 0.7), value: earned)
                }
            }
        }
    }

    private var settings: some View {
        VStack(alignment: .leading, spacing: 14) {
            Toggle("Unlock all levels (demo mode)",
                   isOn: Binding(get: { store.data.unlockAll }, set: { store.setUnlockAll($0) }))
                .tint(Theme.gold)
            Button {
                store.replayIntro()
            } label: {
                Label("Replay the opening animation", systemImage: "play.circle")
            }
            Button(role: .destructive) {
                confirmReset = true
            } label: {
                Label("Reset all progress", systemImage: "arrow.counterclockwise")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }
}
