import SwiftUI
import Observation

struct ToastMessage: Identifiable, Equatable {
    let id = UUID()
    let text: String
    let icon: String
}

enum StoreError: LocalizedError {
    case soldOut, notEnoughSeats, invalidName, notInLineage

    var errorDescription: String? {
        switch self {
        case .soldOut: return "This piece is sold out."
        case .notEnoughSeats: return "Not enough seats left for that booking."
        case .invalidName: return "Please enter a name."
        case .notInLineage: return "Finish your first lesson to join the lineage, then you can pass the thread."
        }
    }
}

/// The single source of truth for the app. All rules live here: progress, unlocking,
/// badges, the lineage tree, royalties, purchases and bookings. Saved to disk on every change.
@Observable
final class AppStore {
    // Royalty rules
    static let makerShare = 0.85
    static let masterRoyalty = 0.10
    static let platformShare = 0.05
    static let learningRoyalty = 2.0

    private(set) var data: AppData
    var toast: ToastMessage?
    var replayIntroToken = 0

    let patterns: [SaduPattern] = SampleData.patterns
    let lessons: [Lesson] = SampleData.lessons
    let weavers: [Weaver] = SampleData.weavers

    init() {
        data = AppStore.load() ?? AppData.fresh()
    }

    // MARK: Persistence

    private static var fileURL: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("naseej-data.json")
    }

    private static func load() -> AppData? {
        guard let raw = try? Data(contentsOf: fileURL) else { return nil }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try? decoder.decode(AppData.self, from: raw)
    }

    private func save() {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        if let raw = try? encoder.encode(data) {
            try? raw.write(to: AppStore.fileURL, options: .atomic)
        }
    }

    /// Every change goes through here so it is always saved.
    func update(_ change: (inout AppData) -> Void) {
        change(&data)
        save()
    }

    // MARK: Lookups

    func pattern(_ id: String) -> SaduPattern? { patterns.first { $0.id == id } }
    func lesson(_ id: String) -> Lesson? { lessons.first { $0.id == id } }
    func lesson(forPattern id: String) -> Lesson? { lessons.first { $0.patternID == id } }
    func weaver(_ id: String) -> Weaver? { weavers.first { $0.id == id } }
    func lessons(for level: SkillLevel) -> [Lesson] { lessons.filter { $0.level == level } }
    func isCompleted(_ lesson: Lesson) -> Bool { data.completedLessons.contains(lesson.id) }
    func completedCount(_ level: SkillLevel) -> Int { lessons(for: level).filter { isCompleted($0) }.count }

    func isUnlocked(_ level: SkillLevel) -> Bool {
        if data.unlockAll { return true }
        guard let previous = level.previous else { return true }
        return completedCount(previous) == lessons(for: previous).count
    }

    var level: Int { data.xp / 100 + 1 }
    var levelProgress: Double { Double(data.xp % 100) / 100 }

    var isInLineage: Bool { data.lineage.contains { $0.id == LineageNode.youID } }
    func node(_ id: String) -> LineageNode? { data.lineage.first { $0.id == id } }
    func learners(of id: String) -> [LineageNode] { data.lineage.filter { $0.teacherID == id } }

    func earnings(for id: String) -> Double {
        data.ledger.filter { $0.recipientID == id }.reduce(0) { $0 + $1.amount }
    }

    var masterTotals: [(weaver: Weaver, total: Double)] {
        weavers
            .map { (weaver: $0, total: earnings(for: $0.id)) }
            .sorted { $0.total > $1.total }
    }

    // MARK: Learning

    /// Marks a lesson complete, pays the teaching master a learning royalty,
    /// and ties the student into the lineage under that master. Returns new badges.
    @discardableResult
    func completeLesson(_ lesson: Lesson) -> [Badge] {
        guard !data.completedLessons.contains(lesson.id) else { return [] }
        let master = weaver(lesson.masterID)
        let userName = data.userName
        let alreadyInTree = isInLineage

        update { d in
            d.completedLessons.insert(lesson.id)
            d.xp += lesson.xp
            AppStore.registerActivity(&d)
            if let m = master {
                d.ledger.insert(
                    LedgerEntry(recipientID: m.id, recipientName: m.name, amount: AppStore.learningRoyalty,
                                reason: "Taught “\(lesson.title)” to \(userName)", kind: .learningRoyalty),
                    at: 0)
            }
            if !alreadyInTree {
                d.lineage.append(LineageNode(id: LineageNode.youID, name: userName, town: "Al Dhafra",
                                             role: .you, teacherID: lesson.masterID))
            }
        }
        let earned = evaluateBadges()
        if earned.isEmpty {
            toast = ToastMessage(text: "Lesson complete · +\(lesson.xp) XP", icon: "checkmark.seal.fill")
        }
        return earned
    }

    private static func registerActivity(_ d: inout AppData) {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        if let last = d.lastActive {
            let days = cal.dateComponents([.day], from: cal.startOfDay(for: last), to: today).day ?? 0
            if days == 1 { d.streak += 1 } else if days > 1 { d.streak = 1 }
            if d.streak == 0 { d.streak = 1 }
        } else {
            d.streak = 1
        }
        d.lastActive = Date()
    }

    // MARK: Badges

    @discardableResult
    func evaluateBadges() -> [Badge] {
        var earned: [Badge] = []
        func check(_ badge: Badge, _ condition: Bool) {
            if condition && !data.badges.contains(badge) { earned.append(badge) }
        }
        check(.firstThread, !data.completedLessons.isEmpty)
        check(.beginnerDone, completedCount(.beginner) == lessons(for: .beginner).count)
        check(.intermediateDone, completedCount(.intermediate) == lessons(for: .intermediate).count)
        check(.certified, data.completedLessons.count == lessons.count)
        check(.patternKeeper, data.scans.count >= 3)
        check(.passedThread, data.lineage.contains { $0.teacherID == LineageNode.youID })
        check(.supporter, !data.purchases.isEmpty)
        check(.visitor, !data.bookings.isEmpty)

        if !earned.isEmpty {
            let newOnes = earned
            update { d in
                for b in newOnes { d.badges.insert(b) }
            }
            if let first = newOnes.first {
                toast = ToastMessage(text: "Badge earned: \(first.title)", icon: first.icon)
            }
        }
        return earned
    }

    // MARK: Sadu Lens

    func recordScan(_ match: LensMatch) {
        let record = ScanRecord(patternID: match.pattern.id, confidence: match.confidence)
        update { d in d.scans.insert(record, at: 0) }
        if evaluateBadges().isEmpty {
            toast = ToastMessage(text: "Saved \(match.pattern.name) to your scans", icon: "camera.viewfinder")
        }
    }

    // MARK: Lineage

    func invite(name raw: String) -> Result<Void, StoreError> {
        let name = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return .failure(.invalidName) }
        guard isInLineage else { return .failure(.notInLineage) }
        let node = LineageNode(id: UUID().uuidString, name: name, town: "Al Dhafra", role: .learner, teacherID: LineageNode.youID)
        update { d in d.lineage.append(node) }
        if evaluateBadges().isEmpty {
            toast = ToastMessage(text: "You passed the thread to \(name)", icon: "point.3.connected.trianglepath.dotted")
        }
        return .success(())
    }

    // MARK: Market

    /// Demo purchase: the maker gets 85%, the master whose pattern was used gets a 10% royalty.
    func purchase(_ product: Product) -> Result<Void, StoreError> {
        guard let idx = data.products.firstIndex(where: { $0.id == product.id }),
              data.products[idx].stock > 0 else { return .failure(.soldOut) }
        let masterName = weaver(product.masterID)?.name ?? "Master weaver"
        let makerEntry = LedgerEntry(recipientID: "maker-\(product.makerName.lowercased())", recipientName: product.makerName,
                                     amount: product.price * AppStore.makerShare,
                                     reason: "Sold “\(product.title)”", kind: .makerShare)
        let royaltyEntry = LedgerEntry(recipientID: product.masterID, recipientName: masterName,
                                       amount: product.price * AppStore.masterRoyalty,
                                       reason: "Royalty: her pattern in “\(product.title)”", kind: .saleRoyalty)
        update { d in
            d.products[idx].stock -= 1
            d.purchases.append(product.id)
            d.ledger.insert(makerEntry, at: 0)
            d.ledger.insert(royaltyEntry, at: 0)
        }
        if evaluateBadges().isEmpty {
            toast = ToastMessage(text: "Purchased · \(masterName) earned a royalty", icon: "bag.fill")
        }
        return .success(())
    }

    /// Demo booking: seats are checked and reserved, and the weaver receives 85% of the fee.
    func book(_ workshop: Workshop, seats: Int, guestName: String) -> Result<Booking, StoreError> {
        let name = guestName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return .failure(.invalidName) }
        guard let idx = data.workshops.firstIndex(where: { $0.id == workshop.id }),
              seats > 0, seats <= data.workshops[idx].seatsLeft else { return .failure(.notEnoughSeats) }
        let total = Double(seats) * workshop.price
        let booking = Booking(workshopID: workshop.id, guestName: name, seats: seats, total: total)
        var feeEntry: LedgerEntry?
        if let teacher = weaver(workshop.weaverID) {
            feeEntry = LedgerEntry(recipientID: teacher.id, recipientName: teacher.name,
                                   amount: total * AppStore.makerShare,
                                   reason: "Workshop: \(workshop.title) × \(seats)", kind: .workshopFee)
        }
        update { d in
            d.workshops[idx].booked += seats
            d.bookings.insert(booking, at: 0)
            if let feeEntry { d.ledger.insert(feeEntry, at: 0) }
        }
        if evaluateBadges().isEmpty {
            toast = ToastMessage(text: "Booked \(seats) seat\(seats == 1 ? "" : "s")", icon: "ticket.fill")
        }
        return .success(booking)
    }

    // MARK: Settings

    func rename(_ name: String) {
        update { d in
            d.userName = name
            if let i = d.lineage.firstIndex(where: { $0.id == LineageNode.youID }) {
                d.lineage[i].name = name.isEmpty ? "You" : name
            }
        }
    }

    func setUnlockAll(_ on: Bool) {
        update { d in d.unlockAll = on }
    }

    func resetAll() {
        data = AppData.fresh()
        save()
        toast = ToastMessage(text: "Progress reset", icon: "arrow.counterclockwise")
    }

    func replayIntro() { replayIntroToken += 1 }
}
