import SwiftUI
import Observation

/// The rules of the practice loom. A row is painted thread by thread, then "beaten" into place.
/// Thread Check compares the row with the master's pattern and marks every thread that is wrong.
@Observable
final class LoomEngine {
    let target: [[ThreadColor]]
    var woven: [[ThreadColor]] = []
    var working: [ThreadColor]
    var wrongCells: Set<Int> = []
    var selected: ThreadColor = .red
    var mistakes = 0
    var hints = 0

    init(target: [[ThreadColor]]) {
        self.target = target
        self.working = Array(repeating: .cream, count: target.first?.count ?? 0)
    }

    var width: Int { target.first?.count ?? 0 }
    var currentRow: Int { woven.count }
    var isComplete: Bool { woven.count >= target.count }

    /// Rows woven cleanly divided by all attempts (wrong beats and hints count against you).
    var accuracy: Double {
        let attempts = target.count + mistakes + hints
        guard attempts > 0 else { return 1 }
        return Double(target.count) / Double(attempts)
    }

    @discardableResult
    func paint(_ index: Int) -> Bool {
        guard !isComplete, working.indices.contains(index), working[index] != selected else { return false }
        working[index] = selected
        wrongCells.remove(index)
        return true
    }

    enum CheckResult { case correct, wrong(Int) }

    func check() -> CheckResult {
        guard !isComplete else { return .correct }
        let goal = target[currentRow]
        let wrong = Set(working.indices.filter { working[$0] != goal[$0] })
        wrongCells = wrong
        if wrong.isEmpty { return .correct }
        mistakes += 1
        return .wrong(wrong.count)
    }

    func commit() {
        guard !isComplete else { return }
        woven.append(working)
        working = Array(repeating: .cream, count: width)
        wrongCells = []
    }

    /// Copies the last woven row: handy for stripes, where every row repeats.
    func repeatLastRow() {
        guard !isComplete, let last = woven.last else { return }
        working = last
        wrongCells = []
    }

    /// Fixes the first wrong thread in the row.
    func fixOneThread() -> Bool {
        guard !isComplete else { return false }
        let goal = target[currentRow]
        guard let i = working.indices.first(where: { working[$0] != goal[$0] }) else { return false }
        working[i] = goal[i]
        wrongCells.remove(i)
        hints += 1
        return true
    }

    func clearRow() {
        working = Array(repeating: .cream, count: width)
        wrongCells = []
    }
}

struct PracticeLoomView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let lesson: Lesson
    let pattern: SaduPattern

    @State private var engine: LoomEngine
    @State private var shake: CGFloat = 0
    @State private var beaterDown = false
    @State private var message = "Drag across the gold row to lay your threads, then beat the row into place."
    @State private var showComplete = false
    @State private var newBadges: [Badge] = []

    init(lesson: Lesson, pattern: SaduPattern) {
        self.lesson = lesson
        self.pattern = pattern
        _engine = State(initialValue: LoomEngine(target: Array(pattern.rows.prefix(lesson.rowsToWeave))))
    }

    var body: some View {
        ZStack {
            Theme.backgroundGradient.ignoresSafeArea()
            VStack(spacing: 14) {
                topBar
                guideCard
                loom
                palette
                controls
            }
            .padding()
        }
        .sheet(isPresented: $showComplete, onDismiss: { dismiss() }) {
            LessonCompleteView(lesson: lesson, pattern: pattern, woven: engine.woven,
                               accuracy: engine.accuracy, badges: newBadges) {
                showComplete = false
            }
            .interactiveDismissDisabled()
        }
    }

    // MARK: Pieces

    private var topBar: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.headline)
                    .padding(10)
                    .background(Circle().fill(Color.white.opacity(0.1)))
            }
            Spacer()
            VStack(spacing: 2) {
                Text(pattern.name).font(Theme.serif(18))
                Text("Row \(min(engine.currentRow + 1, engine.target.count)) of \(engine.target.count)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
                    .contentTransition(.numericText())
            }
            Spacer()
            Text("\(Int((engine.accuracy * 100).rounded()))%")
                .font(.caption.monospacedDigit())
                .foregroundStyle(Theme.sand)
                .frame(width: 44)
        }
        .foregroundStyle(Theme.cream)
    }

    private var guideCard: some View {
        HStack(spacing: 14) {
            WovenGrid(rows: engine.target, highlightRow: engine.isComplete ? nil : engine.currentRow)
                .frame(width: 104, height: 96)
                .animation(.easeInOut(duration: 0.25), value: engine.currentRow)
            VStack(alignment: .leading, spacing: 6) {
                Label("Thread Check", systemImage: "wand.and.stars")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.gold)
                Text(message)
                    .font(.subheadline)
                    .fixedSize(horizontal: false, vertical: true)
                    .id(message)
                    .transition(.opacity)
            }
            Spacer(minLength: 0)
        }
        .card(padding: 12)
        .animation(.easeInOut(duration: 0.2), value: message)
    }

    private var loom: some View {
        GeometryReader { geo in
            let w = max(engine.width, 1)
            let rowsShown = engine.target.count
            let cell = min(geo.size.width / CGFloat(w), (geo.size.height - 24) / CGFloat(max(rowsShown, 1)))
            let loomWidth = cell * CGFloat(w)
            VStack(spacing: 0) {
                ForEach(Array(engine.woven.enumerated()), id: \.offset) { _, row in
                    WovenGrid(rows: [row], showsGrid: false)
                        .frame(width: loomWidth, height: cell)
                        .transition(.asymmetric(insertion: .scale(scale: 0.96, anchor: .top).combined(with: .opacity),
                                                removal: .opacity))
                }
                if !engine.isComplete {
                    WorkingRowView(engine: engine, cell: cell, shake: shake)
                }
                ForEach(0..<max(0, rowsShown - engine.woven.count - 1), id: \.self) { _ in
                    WarpRow(count: w)
                        .frame(width: loomWidth, height: cell)
                }
            }
            .frame(width: loomWidth)
            .overlay(alignment: .topLeading) {
                if !engine.isComplete {
                    Capsule()
                        .fill(LinearGradient(colors: [Color(red: 0.55, green: 0.36, blue: 0.20), Color(red: 0.36, green: 0.22, blue: 0.12)],
                                             startPoint: .top, endPoint: .bottom))
                        .frame(width: loomWidth + 20, height: 10)
                        .shadow(color: .black.opacity(0.4), radius: 3, y: 2)
                        .offset(x: -10, y: cell * CGFloat(engine.woven.count) - (beaterDown ? 4 : 16))
                        .allowsHitTesting(false)
                }
            }
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
    }

    private var palette: some View {
        HStack(spacing: 18) {
            ForEach(ThreadColor.allCases) { thread in
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { engine.selected = thread }
                    Haptics.select()
                } label: {
                    Circle()
                        .fill(thread.color)
                        .frame(width: 44, height: 44)
                        .overlay(Circle().strokeBorder(Theme.cream.opacity(0.3), lineWidth: 1))
                        .padding(5)
                        .overlay(Circle().strokeBorder(Theme.gold, lineWidth: engine.selected == thread ? 3 : 0))
                        .scaleEffect(engine.selected == thread ? 1.08 : 1)
                }
                .accessibilityLabel("\(thread.name) thread")
            }
        }
    }

    private var controls: some View {
        HStack(spacing: 10) {
            Button {
                withAnimation(.easeOut(duration: 0.2)) { engine.clearRow() }
                Haptics.tap()
            } label: {
                Image(systemName: "eraser")
            }
            .buttonStyle(SecondaryButtonStyle())
            .accessibilityLabel("Clear row")

            Button {
                withAnimation(.easeOut(duration: 0.2)) { engine.repeatLastRow() }
                Haptics.tap()
            } label: {
                Image(systemName: "arrow.uturn.down")
            }
            .buttonStyle(SecondaryButtonStyle())
            .disabled(engine.woven.isEmpty)
            .accessibilityLabel("Repeat last row")

            Button {
                var fixed = false
                withAnimation(.easeOut(duration: 0.2)) { fixed = engine.fixOneThread() }
                Haptics.tap()
                message = fixed ? "Hint: one thread fixed for you." : "This row already matches. Beat it in!"
            } label: {
                Image(systemName: "lightbulb")
            }
            .buttonStyle(SecondaryButtonStyle())
            .accessibilityLabel("Hint")

            Button(action: beat) {
                Label("Beat row", systemImage: "arrow.down.to.line")
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(engine.isComplete)
        }
    }

    // MARK: Logic

    private func beat() {
        withAnimation(.easeIn(duration: 0.08)) { beaterDown = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.55)) { beaterDown = false }
        }

        switch engine.check() {
        case .correct:
            Haptics.thud()
            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { engine.commit() }
            if engine.isComplete {
                message = "Beautiful. Your piece is finished."
                newBadges = store.completeLesson(lesson)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { showComplete = true }
            } else {
                message = encouragements.randomElement() ?? "Next row."
            }
        case .wrong(let count):
            Haptics.error()
            withAnimation(.linear(duration: 0.4)) { shake += 1 }
            message = "\(count) thread\(count == 1 ? "" : "s") don't match row \(engine.currentRow + 1). Fix the outlined ones and beat again."
        }
    }

    private let encouragements = [
        "Tight and even. On to the next row.",
        "Clean row. Your hands are learning.",
        "Perfect match with the master's pattern.",
        "Packed in neatly. Keep going.",
        "That's how she weaves it. Next row."
    ]
}

/// The row being woven. Drag (or tap) across it to lay threads of the selected colour.
struct WorkingRowView: View {
    let engine: LoomEngine
    let cell: CGFloat
    var shake: CGFloat
    @State private var lastIndex: Int?

    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<engine.width, id: \.self) { i in
                let wrong = engine.wrongCells.contains(i)
                Rectangle()
                    .fill(engine.working[i].color)
                    .overlay(
                        Rectangle()
                            .strokeBorder(wrong ? Color.red : Color.black.opacity(0.25), lineWidth: wrong ? 3 : 0.5)
                    )
                    .frame(width: cell, height: cell)
                    .animation(.easeOut(duration: 0.12), value: engine.working[i])
            }
        }
        .overlay(RoundedRectangle(cornerRadius: 2).strokeBorder(Theme.gold, lineWidth: 2))
        .modifier(ShakeEffect(amount: 8, animatableData: shake))
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    let i = Int(value.location.x / cell)
                    guard i >= 0, i < engine.width, i != lastIndex else { return }
                    lastIndex = i
                    if engine.paint(i) { Haptics.select() }
                }
                .onEnded { _ in lastIndex = nil }
        )
    }
}

/// Empty warp threads still waiting to be woven.
struct WarpRow: View {
    let count: Int

    var body: some View {
        Canvas { ctx, size in
            let cw = size.width / CGFloat(max(count, 1))
            for i in 0..<count {
                let x = (CGFloat(i) + 0.5) * cw
                var p = Path()
                p.move(to: CGPoint(x: x, y: 0))
                p.addLine(to: CGPoint(x: x, y: size.height))
                ctx.stroke(p, with: .color(Theme.cream.opacity(0.35)), lineWidth: max(1, cw * 0.18))
            }
        }
    }
}

struct LessonCompleteView: View {
    let lesson: Lesson
    let pattern: SaduPattern
    let woven: [[ThreadColor]]
    let accuracy: Double
    let badges: [Badge]
    var onDone: () -> Void
    @State private var appear = false

    var body: some View {
        ZStack {
            Theme.backgroundGradient.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 22) {
                    Text("You wove it!").font(Theme.serif(32)).padding(.top, 24)
                    WovenGrid(rows: woven)
                        .frame(maxWidth: 260)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .shadow(color: .black.opacity(0.5), radius: 18, y: 10)
                        .scaleEffect(appear ? 1 : 0.6)
                        .opacity(appear ? 1 : 0)
                    Text(pattern.name).font(.title3.weight(.semibold))
                    HStack(spacing: 28) {
                        stat("+\(lesson.xp)", "XP")
                        stat("\(Int((accuracy * 100).rounded()))%", "Accuracy")
                        stat("\(woven.count)", "Rows")
                    }
                    if !badges.isEmpty {
                        VStack(spacing: 10) {
                            Text("New badges").font(.headline)
                            ForEach(badges) { b in
                                Label(b.title, systemImage: b.icon)
                                    .foregroundStyle(Theme.gold)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .card(padding: 12)
                            }
                        }
                    }
                    Text("Your teacher earned a learning royalty. See where you sit in the Lineage tab.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    Button("Done", action: onDone)
                        .buttonStyle(PrimaryButtonStyle())
                }
                .padding(24)
            }
        }
        .onAppear {
            Haptics.success()
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.1)) { appear = true }
        }
    }

    private func stat(_ value: String, _ label: String) -> some View {
        VStack(spacing: 2) {
            Text(value).font(.title2.weight(.bold)).foregroundStyle(Theme.gold)
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
    }
}
