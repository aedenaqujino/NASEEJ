import SwiftUI

struct LearnView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    LearnHeader()
                    ForEach(SkillLevel.allCases) { level in
                        LevelSection(level: level)
                    }
                    StoriesSection()
                    Text("Pattern names and weaver profiles are samples until confirmed with Al Dhafra's master weavers.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .padding()
            }
            .background(Theme.backgroundGradient.ignoresSafeArea())
            .navigationTitle("Learn")
            .navigationDestination(for: Lesson.self) { lesson in
                LessonDetailView(lesson: lesson)
            }
            .navigationDestination(for: Weaver.self) { weaver in
                WeaverDetailView(weaver: weaver)
            }
        }
    }
}

struct LearnHeader: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        HStack(spacing: 16) {
            Image("NaseejEmblem")
                .resizable()
                .scaledToFill()
                .frame(width: 72, height: 72)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            VStack(alignment: .leading, spacing: 6) {
                Text("Marhaba, \(store.data.userName)")
                    .font(Theme.serif(22))
                    .lineLimit(1)
                HStack(spacing: 8) {
                    Chip(text: "Level \(store.level)")
                    Label("\(store.data.streak)-day streak", systemImage: "flame.fill")
                        .font(.caption)
                        .foregroundStyle(Theme.sand)
                }
                ProgressView(value: store.levelProgress)
                    .tint(Theme.gold)
                    .animation(.spring(response: 0.6, dampingFraction: 0.8), value: store.levelProgress)
            }
        }
        .card()
    }
}

struct LevelSection: View {
    @Environment(AppStore.self) private var store
    let level: SkillLevel

    var body: some View {
        let unlocked = store.isUnlocked(level)
        let lessons = store.lessons(for: level)
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(level.title).font(Theme.serif(21))
                    Text(level.subtitle).font(.subheadline).foregroundStyle(.secondary)
                }
                Spacer()
                if unlocked {
                    Text("\(store.completedCount(level))/\(lessons.count)")
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(Theme.sand)
                } else {
                    Image(systemName: "lock.fill").foregroundStyle(.secondary)
                }
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(lessons) { lesson in
                        if unlocked {
                            NavigationLink(value: lesson) {
                                LessonCard(lesson: lesson)
                            }
                            .buttonStyle(.plain)
                        } else {
                            Button {
                                Haptics.error()
                                store.toast = ToastMessage(text: "Finish every \(level.previous?.title ?? "") lesson to unlock",
                                                           icon: "lock.fill")
                            } label: {
                                LessonCard(lesson: lesson)
                                    .opacity(0.45)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }
}

struct LessonCard: View {
    @Environment(AppStore.self) private var store
    let lesson: Lesson

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack(alignment: .topTrailing) {
                if let p = store.pattern(lesson.patternID) {
                    WovenGrid(rows: p.rows)
                        .frame(width: 150, height: 150)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                if store.isCompleted(lesson) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.title2)
                        .foregroundStyle(Theme.gold)
                        .shadow(radius: 4)
                        .padding(6)
                }
            }
            Text(lesson.title).font(.headline).lineLimit(1)
            Text(store.weaver(lesson.masterID)?.name ?? "")
                .font(.caption)
                .foregroundStyle(.secondary)
            Label("\(lesson.minutes) min · \(lesson.xp) XP", systemImage: "clock")
                .font(.caption2)
                .foregroundStyle(Theme.sand)
        }
        .frame(width: 150, alignment: .leading)
        .card(padding: 12)
    }
}

struct StoriesSection: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Weaver stories").font(Theme.serif(21))
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(store.weavers) { w in
                        NavigationLink(value: w) {
                            VStack(alignment: .leading, spacing: 8) {
                                InitialsAvatar(name: w.name, size: 52)
                                Text(w.name).font(.headline)
                                Text(w.town).font(.caption).foregroundStyle(.secondary)
                                Text("“\(w.quote)”")
                                    .font(.caption)
                                    .italic()
                                    .lineLimit(3)
                                    .foregroundStyle(Theme.cream.opacity(0.85))
                            }
                            .frame(width: 180, alignment: .leading)
                            .card(padding: 14)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}

struct LessonDetailView: View {
    @Environment(AppStore.self) private var store
    let lesson: Lesson
    @State private var weaving = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if let p = store.pattern(lesson.patternID) {
                    WovenGrid(rows: p.rows)
                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                        .shadow(color: .black.opacity(0.4), radius: 16, y: 8)
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Chip(text: lesson.level.title)
                            Chip(text: "\(lesson.rowsToWeave) rows", color: Theme.sand)
                            if store.isCompleted(lesson) {
                                Chip(text: "Completed", color: .green)
                            }
                        }
                        Text(p.name).font(Theme.serif(28))
                        Text(p.meaning).foregroundStyle(.secondary)
                    }
                }
                if let w = store.weaver(lesson.masterID) {
                    NavigationLink(value: w) {
                        HStack(spacing: 12) {
                            InitialsAvatar(name: w.name)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Taught by \(w.name)").font(.headline)
                                Text("\(w.town) · \(w.yearsWeaving) years weaving")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").foregroundStyle(.secondary)
                        }
                        .card()
                    }
                    .buttonStyle(.plain)
                }
                VStack(alignment: .leading, spacing: 12) {
                    Text("Steps").font(Theme.serif(20))
                    ForEach(Array(lesson.steps.enumerated()), id: \.offset) { index, step in
                        HStack(alignment: .top, spacing: 12) {
                            Text("\(index + 1)")
                                .font(.subheadline.weight(.bold))
                                .frame(width: 28, height: 28)
                                .background(Circle().fill(Theme.crimson))
                            Text(step).fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .card()
                Button {
                    Haptics.tap()
                    weaving = true
                } label: {
                    Label(store.isCompleted(lesson) ? "Weave it again" : "Start weaving", systemImage: "hand.draw")
                }
                .buttonStyle(PrimaryButtonStyle())
            }
            .padding()
        }
        .background(Theme.backgroundGradient.ignoresSafeArea())
        .navigationTitle(lesson.title)
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(isPresented: $weaving) {
            if let p = store.pattern(lesson.patternID) {
                PracticeLoomView(lesson: lesson, pattern: p)
            }
        }
    }
}

struct WeaverDetailView: View {
    @Environment(AppStore.self) private var store
    let weaver: Weaver

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack(spacing: 16) {
                    InitialsAvatar(name: weaver.name, size: 72)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(weaver.name).font(Theme.serif(28))
                        Text("\(weaver.town) · \(weaver.yearsWeaving) years weaving").foregroundStyle(.secondary)
                        if weaver.isSample {
                            Chip(text: "Sample profile", color: Theme.sand)
                        }
                    }
                }
                Text("“\(weaver.quote)”")
                    .font(Theme.serif(20, .regular))
                    .italic()
                    .foregroundStyle(Theme.cream)
                ForEach(weaver.story, id: \.self) { paragraph in
                    Text(paragraph).fixedSize(horizontal: false, vertical: true)
                }
                HStack(spacing: 12) {
                    statBox(value: "\(store.learners(of: weaver.id).count)", label: "Learners in lineage")
                    statBox(value: aed(store.earnings(for: weaver.id)), label: "Earned on Naseej")
                }
                Text("Patterns she teaches").font(Theme.serif(20))
                ForEach(weaver.patternIDs, id: \.self) { pid in
                    if let p = store.pattern(pid), let l = store.lesson(forPattern: pid) {
                        NavigationLink(value: l) {
                            HStack(spacing: 12) {
                                WovenGrid(rows: p.rows, showsGrid: false)
                                    .frame(width: 56, height: 56)
                                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(p.name).font(.headline)
                                    Text(l.level.title).font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: "chevron.right").foregroundStyle(.secondary)
                            }
                            .card(padding: 12)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding()
        }
        .background(Theme.backgroundGradient.ignoresSafeArea())
        .navigationTitle(weaver.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func statBox(value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value).font(.title3.weight(.bold)).foregroundStyle(Theme.gold)
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(padding: 14)
    }
}
