import SwiftUI
import PhotosUI

/// Point the camera at any Sadu weaving. The app recognises the pattern, explains it,
/// and opens the lesson that teaches it. Works with a photo or the built-in samples too.
struct SaduLensView: View {
    @Environment(AppStore.self) private var store
    @StateObject private var camera = CameraModel()
    @State private var outcome: LensOutcome?
    @State private var frozen = false
    @State private var photoItem: PhotosPickerItem?
    @State private var lessonToOpen: Lesson?
    @State private var pulse = false

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.backgroundGradient.ignoresSafeArea()
                if camera.status == .running {
                    CameraPreview(session: camera.session)
                        .ignoresSafeArea()
                        .transition(.opacity)
                }
                reticle
                VStack {
                    Spacer()
                    resultPanel
                }
                .padding()
            }
            .navigationTitle("Sadu Lens")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    PhotosPicker(selection: $photoItem, matching: .images) {
                        Image(systemName: "photo.on.rectangle")
                    }
                }
            }
            .onAppear {
                camera.patterns = store.patterns
                camera.start()
            }
            .onDisappear { camera.stop() }
            .onReceive(camera.$outcome) { newValue in
                guard !frozen, let newValue else { return }
                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) { outcome = newValue }
            }
            .onChange(of: photoItem) { _, item in
                Task { await analyzePhoto(item) }
            }
            .sheet(item: $lessonToOpen) { lesson in
                NavigationStack {
                    LessonDetailView(lesson: lesson)
                        .navigationDestination(for: Weaver.self) { WeaverDetailView(weaver: $0) }
                        .navigationDestination(for: Lesson.self) { LessonDetailView(lesson: $0) }
                }
            }
        }
    }

    // MARK: Pieces

    private var reticle: some View {
        RoundedRectangle(cornerRadius: 28, style: .continuous)
            .strokeBorder(Theme.gold.opacity(0.9), style: StrokeStyle(lineWidth: 3, dash: [18, 10]))
            .frame(width: 240, height: 240)
            .scaleEffect(pulse ? 1.03 : 0.97)
            .animation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true), value: pulse)
            .onAppear { pulse = true }
            .offset(y: -110)
            .allowsHitTesting(false)
    }

    private var statusText: String {
        switch camera.status {
        case .idle: return "Starting the camera…"
        case .running: return "Hold a woven piece inside the frame, in good light."
        case .unavailable: return "No camera here (for example in the Simulator). Pick a photo or try a sample."
        case .denied: return "Camera access is off. Turn it on in Settings, or pick a photo."
        }
    }

    private var resultPanel: some View {
        VStack(alignment: .leading, spacing: 14) {
            switch outcome {
            case .match(let m)?:
                matchView(m)
            case .noPattern?:
                Label("No Sadu pattern in the frame yet", systemImage: "viewfinder")
                    .font(.headline)
                Text("Fill the frame with the weaving. Sadu Lens looks for its red, black and cream palette and its geometry.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                if frozen && camera.status == .running {
                    Button {
                        frozen = false
                        Haptics.tap()
                    } label: {
                        Label("Resume live scanning", systemImage: "play.fill")
                    }
                    .buttonStyle(SecondaryButtonStyle())
                }
            case nil:
                Label("Point at a Sadu weaving", systemImage: "camera.viewfinder")
                    .font(.headline)
                Text(statusText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            samplesRow
        }
        .padding(16)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(Theme.cream.opacity(0.12)))
    }

    @ViewBuilder
    private func matchView(_ m: LensMatch) -> some View {
        HStack(spacing: 14) {
            WovenGrid(rows: m.pattern.rows, showsGrid: false)
                .frame(width: 64, height: 64)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            VStack(alignment: .leading, spacing: 6) {
                Text(m.pattern.name).font(Theme.serif(22))
                HStack(spacing: 8) {
                    ProgressView(value: m.confidence)
                        .tint(Theme.gold)
                        .frame(width: 100)
                    Text("\(Int((m.confidence * 100).rounded()))% match")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(Theme.sand)
                }
                if let other = m.runnerUp {
                    Text("Next closest: \(other.name)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 0)
            Button {
                frozen.toggle()
                Haptics.tap()
            } label: {
                Image(systemName: frozen ? "play.fill" : "pause.fill")
                    .padding(10)
                    .background(Circle().fill(Color.white.opacity(0.12)))
            }
            .accessibilityLabel(frozen ? "Resume live scanning" : "Hold this result")
        }
        Text(m.pattern.meaning)
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .lineLimit(2)
        HStack(spacing: 10) {
            Button {
                store.recordScan(m)
                Haptics.success()
            } label: {
                Label("Save", systemImage: "square.and.arrow.down")
            }
            .buttonStyle(SecondaryButtonStyle())
            if let lesson = store.lesson(forPattern: m.pattern.id) {
                Button {
                    lessonToOpen = lesson
                } label: {
                    Label("Learn this pattern", systemImage: "book")
                }
                .buttonStyle(PrimaryButtonStyle())
            }
        }
    }

    private var samplesRow: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("No Sadu nearby? Try a sample")
                .font(.caption)
                .foregroundStyle(.secondary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(store.patterns) { p in
                        Button {
                            analyzeSample(p)
                        } label: {
                            WovenGrid(rows: p.rows, showsGrid: false)
                                .frame(width: 44, height: 44)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        }
                        .accessibilityLabel("Sample: \(p.name)")
                    }
                }
            }
        }
    }

    // MARK: Logic

    private func analyzeSample(_ p: SaduPattern) {
        Haptics.tap()
        guard let cg = PatternRenderer.photoLike(p.rows) else { return }
        let result = PatternAnalyzer.analyze(cg, patterns: store.patterns)
        frozen = true
        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) { outcome = result }
    }

    private func analyzePhoto(_ item: PhotosPickerItem?) async {
        guard let item,
              let data = try? await item.loadTransferable(type: Data.self),
              let ui = UIImage(data: data),
              let cg = ui.cgImage else { return }
        let side = Int(Double(min(cg.width, cg.height)) * 0.7)
        let rect = CGRect(x: (cg.width - side) / 2, y: (cg.height - side) / 2, width: side, height: side)
        let cropped = cg.cropping(to: rect) ?? cg
        let result = PatternAnalyzer.analyze(cropped, patterns: store.patterns)
        await MainActor.run {
            frozen = true
            withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) { outcome = result }
        }
    }
}
