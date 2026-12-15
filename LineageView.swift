import SwiftUI

/// Tidy-tree layout: each learner sits under the person who taught them,
/// and every teacher is centred over her learners.
struct LineageLayout {
    struct Placed: Identifiable {
        let node: LineageNode
        let point: CGPoint
        var id: String { node.id }
    }

    struct Link: Identifiable {
        let id: String
        let from: CGPoint
        let to: CGPoint
        let highlighted: Bool
    }

    let placed: [Placed]
    let links: [Link]
    let size: CGSize

    static func make(nodes: [LineageNode], spacingX: CGFloat = 116, spacingY: CGFloat = 150) -> LineageLayout {
        let ids = Set(nodes.map { $0.id })
        var children: [String: [LineageNode]] = [:]
        var roots: [LineageNode] = []
        for node in nodes {
            if let teacher = node.teacherID, ids.contains(teacher) {
                children[teacher, default: []].append(node)
            } else {
                roots.append(node)
            }
        }

        var nextSlot: CGFloat = 0
        var maxDepth = 0
        var grid: [String: CGPoint] = [:]

        func place(_ node: LineageNode, depth: Int) -> CGFloat {
            maxDepth = max(maxDepth, depth)
            let kids = children[node.id] ?? []
            let x: CGFloat
            if kids.isEmpty {
                x = nextSlot
                nextSlot += 1
            } else {
                let xs = kids.map { place($0, depth: depth + 1) }
                x = ((xs.first ?? 0) + (xs.last ?? 0)) / 2
            }
            grid[node.id] = CGPoint(x: x, y: CGFloat(depth))
            return x
        }

        for root in roots {
            _ = place(root, depth: 0)
            nextSlot += 0.4
        }

        let margin: CGFloat = 70
        func point(_ g: CGPoint) -> CGPoint {
            CGPoint(x: margin + g.x * spacingX, y: margin + 40 + g.y * spacingY)
        }

        var placed: [Placed] = []
        for node in nodes {
            if let g = grid[node.id] { placed.append(Placed(node: node, point: point(g))) }
        }

        var links: [Link] = []
        for node in nodes {
            if let teacher = node.teacherID, let a = grid[teacher], let b = grid[node.id] {
                let mine = node.id == LineageNode.youID || teacher == LineageNode.youID
                links.append(Link(id: "\(teacher)->\(node.id)", from: point(a), to: point(b), highlighted: mine))
            }
        }

        let lastSlot = max(nextSlot - 1.4, 0)
        let width = margin * 2 + lastSlot * spacingX
        let height = margin * 2 + 80 + CGFloat(maxDepth) * spacingY
        return LineageLayout(placed: placed, links: links, size: CGSize(width: max(width, 320), height: max(height, 320)))
    }
}

struct LineageView: View {
    @Environment(AppStore.self) private var store
    @State private var scale: CGFloat = 0.9
    @GestureState private var pinch: CGFloat = 1
    @State private var offset: CGSize = .zero
    @GestureState private var drag: CGSize = .zero
    @State private var selected: LineageNode?
    @State private var showInvite = false

    var body: some View {
        NavigationStack {
            let layout = LineageLayout.make(nodes: store.data.lineage)
            ZStack(alignment: .top) {
                Theme.backgroundGradient.ignoresSafeArea()
                GeometryReader { geo in
                    ZStack(alignment: .topLeading) {
                        ThreadLinks(links: layout.links)
                        ForEach(layout.placed) { p in
                            LineageBubble(node: p.node)
                                .position(p.point)
                                .onTapGesture {
                                    Haptics.tap()
                                    selected = p.node
                                }
                                .transition(.scale.combined(with: .opacity))
                        }
                    }
                    .frame(width: layout.size.width, height: layout.size.height)
                    .scaleEffect(scale * pinch)
                    .offset(x: offset.width + drag.width, y: offset.height + drag.height)
                    .frame(width: geo.size.width, height: geo.size.height)
                    .contentShape(Rectangle())
                    .gesture(panGesture.simultaneously(with: zoomGesture))
                    .animation(.spring(response: 0.5, dampingFraction: 0.8), value: store.data.lineage)
                }
                .clipped()
                header
            }
            .navigationTitle("Lineage")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
                            scale = 0.9
                            offset = .zero
                        }
                    } label: {
                        Image(systemName: "scope")
                    }
                    .accessibilityLabel("Recenter")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showInvite = true
                    } label: {
                        Image(systemName: "person.badge.plus")
                    }
                    .accessibilityLabel("Pass the thread")
                }
            }
            .sheet(item: $selected) { node in
                LineageNodeSheet(node: node) {
                    selected = nil
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { showInvite = true }
                }
                .presentationDetents([.medium, .large])
            }
            .sheet(isPresented: $showInvite) {
                InviteSheet()
                    .presentationDetents([.height(340)])
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("The thread, hand to hand").font(Theme.serif(18))
            Text(store.isInLineage
                 ? "Pinch to zoom and drag to explore. Tap anyone to see who taught them."
                 : "Finish your first lesson and you'll join the tree under the master who taught you.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .padding(.horizontal)
        .padding(.top, 8)
    }

    private var panGesture: some Gesture {
        DragGesture()
            .updating($drag) { value, state, _ in state = value.translation }
            .onEnded { value in
                offset.width += value.translation.width
                offset.height += value.translation.height
            }
    }

    private var zoomGesture: some Gesture {
        MagnifyGesture()
            .updating($pinch) { value, state, _ in state = value.magnification }
            .onEnded { value in
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    scale = min(max(scale * value.magnification, 0.45), 2.5)
                }
            }
    }
}

/// Red threads joining teacher to learner, with cream fibres flowing down them.
struct ThreadLinks: View {
    let links: [LineageLayout.Link]

    var body: some View {
        TimelineView(.animation) { timeline in
            let phase = CGFloat(timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 1000)) * 26
            Canvas { ctx, _ in
                for link in links {
                    var path = Path()
                    path.move(to: link.from)
                    let midY = (link.from.y + link.to.y) / 2
                    path.addCurve(to: link.to,
                                  control1: CGPoint(x: link.from.x, y: midY),
                                  control2: CGPoint(x: link.to.x, y: midY))
                    ctx.stroke(path, with: .color(link.highlighted ? Theme.gold : Theme.crimson),
                               style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    ctx.stroke(path, with: .color(Theme.cream.opacity(0.55)),
                               style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [4, 14], dashPhase: -phase))
                }
            }
        }
        .allowsHitTesting(false)
    }
}

struct LineageBubble: View {
    let node: LineageNode

    var body: some View {
        VStack(spacing: 6) {
            InitialsAvatar(name: node.name, size: node.role == .master ? 66 : 56, ring: ringColor)
                .shadow(color: node.role == .you ? Theme.gold.opacity(0.8) : .clear, radius: 14)
            Text(node.role == .you ? "\(node.name) (you)" : node.name)
                .font(.caption.weight(.semibold))
                .lineLimit(1)
            Text(node.role == .master ? "Master · \(node.town)" : node.town)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .frame(width: 110)
        .contentShape(Rectangle())
    }

    private var ringColor: Color {
        switch node.role {
        case .master: return Theme.gold
        case .learner: return Theme.cream.opacity(0.6)
        case .you: return Theme.gold
        }
    }
}

struct LineageNodeSheet: View {
    @Environment(AppStore.self) private var store
    let node: LineageNode
    var onInvite: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 14) {
                InitialsAvatar(name: node.name, size: 60)
                VStack(alignment: .leading, spacing: 4) {
                    Text(node.name).font(Theme.serif(24))
                    Text(roleText).foregroundStyle(.secondary)
                }
            }
            if let teacherID = node.teacherID, let teacher = store.node(teacherID) {
                Label("Taught by \(teacher.name)", systemImage: "arrow.up.circle")
            }
            let learners = store.learners(of: node.id)
            Label(learners.isEmpty ? "Hasn't passed the thread on yet"
                                   : "Passed the thread to \(learners.map { $0.name }.joined(separator: ", "))",
                  systemImage: "arrow.down.circle")
            if node.role == .master {
                Label("\(aed(store.earnings(for: node.id), decimals: 2)) earned through Naseej", systemImage: "banknote")
            }
            if node.role == .you {
                Button(action: onInvite) {
                    Label("Pass the thread to someone", systemImage: "person.badge.plus")
                }
                .buttonStyle(PrimaryButtonStyle())
            }
            Spacer()
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .presentationBackground(Theme.night)
    }

    private var roleText: String {
        switch node.role {
        case .master: return "Master weaver · \(node.town)"
        case .learner: return "Learner · \(node.town)"
        case .you: return "You · \(node.town)"
        }
    }
}

struct InviteSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var errorText: String?
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Pass the thread").font(Theme.serif(24))
            Text("Invite a friend or sibling to learn. They join the lineage as your learner.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            TextField("Their name", text: $name)
                .textFieldStyle(.roundedBorder)
                .focused($focused)
                .submitLabel(.done)
                .onSubmit(send)
            if let errorText {
                Text(errorText).font(.caption).foregroundStyle(.red)
            }
            Button("Add to my lineage", action: send)
                .buttonStyle(PrimaryButtonStyle())
        }
        .padding(24)
        .presentationBackground(Theme.night)
        .onAppear { focused = true }
    }

    private func send() {
        switch store.invite(name: name) {
        case .success:
            Haptics.success()
            dismiss()
        case .failure(let error):
            Haptics.error()
            withAnimation { errorText = error.localizedDescription }
        }
    }
}
