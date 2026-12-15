import SwiftUI

// MARK: - Threads and patterns

enum ThreadColor: Int, Codable, CaseIterable, Identifiable {
    case cream = 0, red, black, sand

    var id: Int { rawValue }

    var rgb: (r: Double, g: Double, b: Double) {
        switch self {
        case .cream: return (0.96, 0.90, 0.80)
        case .red: return (0.62, 0.08, 0.10)
        case .black: return (0.10, 0.08, 0.07)
        case .sand: return (0.84, 0.70, 0.50)
        }
    }

    var color: Color { Color(red: rgb.r, green: rgb.g, blue: rgb.b) }

    var name: String {
        switch self {
        case .cream: return "Cream"
        case .red: return "Red"
        case .black: return "Black"
        case .sand: return "Sand"
        }
    }
}

enum SkillLevel: String, Codable, CaseIterable, Identifiable {
    case beginner, intermediate, advanced

    var id: String { rawValue }
    var title: String { rawValue.capitalized }

    var subtitle: String {
        switch self {
        case .beginner: return "Stripes and grains: your first rows"
        case .intermediate: return "Triangles and chevrons"
        case .advanced: return "Diamonds and branches: full Sadu motifs"
        }
    }

    var previous: SkillLevel? {
        switch self {
        case .beginner: return nil
        case .intermediate: return .beginner
        case .advanced: return .intermediate
        }
    }
}

struct SaduPattern: Identifiable, Hashable {
    let id: String
    let name: String
    let meaning: String
    let rows: [[ThreadColor]]
    /// Colour and geometry fingerprint used by Sadu Lens to recognise this pattern.
    let features: PatternFeatures

    var width: Int { rows.first?.count ?? 0 }
    var height: Int { rows.count }

    init(id: String, name: String, meaning: String, rows: [[ThreadColor]]) {
        self.id = id
        self.name = name
        self.meaning = meaning
        self.rows = rows
        self.features = PatternAnalyzer.features(of: rows)
    }

    static func == (lhs: SaduPattern, rhs: SaduPattern) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

// MARK: - Learning

struct Lesson: Identifiable, Hashable {
    let id: String
    let title: String
    let level: SkillLevel
    let patternID: String
    let masterID: String
    let minutes: Int
    let xp: Int
    let rowsToWeave: Int
    let steps: [String]
}

struct Weaver: Identifiable, Hashable {
    let id: String
    let name: String
    let town: String
    let yearsWeaving: Int
    let quote: String
    let story: [String]
    let patternIDs: [String]
    /// Sample profiles are placeholders until real master weavers agree to take part.
    let isSample: Bool
}

// MARK: - Lineage

struct LineageNode: Identifiable, Codable, Hashable {
    enum Role: String, Codable { case master, learner, you }
    static let youID = "you"

    let id: String
    var name: String
    var town: String
    var role: Role
    var teacherID: String?
}

// MARK: - Market

struct Product: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let patternID: String
    let makerName: String
    let masterID: String
    let price: Double
    let hours: Double
    var stock: Int
}

struct Workshop: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let weaverID: String
    let town: String
    let date: Date
    let durationMinutes: Int
    let price: Double
    let capacity: Int
    var booked: Int

    var seatsLeft: Int { max(0, capacity - booked) }
}

struct Booking: Identifiable, Codable, Hashable {
    var id = UUID()
    let workshopID: String
    let guestName: String
    let seats: Int
    let total: Double
    var createdAt = Date()
}

struct LedgerEntry: Identifiable, Codable, Hashable {
    enum Kind: String, Codable {
        case saleRoyalty, learningRoyalty, makerShare, workshopFee

        var icon: String {
            switch self {
            case .saleRoyalty: return "bag.fill"
            case .learningRoyalty: return "book.fill"
            case .makerShare: return "hand.raised.fill"
            case .workshopFee: return "ticket.fill"
            }
        }
    }

    var id = UUID()
    var date = Date()
    let recipientID: String
    let recipientName: String
    let amount: Double
    let reason: String
    let kind: Kind
}

struct ScanRecord: Identifiable, Codable, Hashable {
    var id = UUID()
    var date = Date()
    let patternID: String
    let confidence: Double
}

// MARK: - Badges

enum Badge: String, Codable, CaseIterable, Identifiable {
    case firstThread, beginnerDone, intermediateDone, certified, patternKeeper, passedThread, supporter, visitor

    var id: String { rawValue }

    var title: String {
        switch self {
        case .firstThread: return "First Thread"
        case .beginnerDone: return "Beginner Weaver"
        case .intermediateDone: return "Pattern Maker"
        case .certified: return "Certified Weaver"
        case .patternKeeper: return "Pattern Keeper"
        case .passedThread: return "Passed the Thread"
        case .supporter: return "Supporter"
        case .visitor: return "Workshop Guest"
        }
    }

    var detail: String {
        switch self {
        case .firstThread: return "Finish your first lesson"
        case .beginnerDone: return "Finish every Beginner lesson"
        case .intermediateDone: return "Finish every Intermediate lesson"
        case .certified: return "Finish every lesson in Naseej"
        case .patternKeeper: return "Save 3 Sadu Lens scans"
        case .passedThread: return "Invite someone to learn"
        case .supporter: return "Buy a woven piece"
        case .visitor: return "Book a workshop"
        }
    }

    var icon: String {
        switch self {
        case .firstThread: return "scribble.variable"
        case .beginnerDone: return "1.circle.fill"
        case .intermediateDone: return "2.circle.fill"
        case .certified: return "rosette"
        case .patternKeeper: return "camera.viewfinder"
        case .passedThread: return "point.3.connected.trianglepath.dotted"
        case .supporter: return "bag.fill"
        case .visitor: return "ticket.fill"
        }
    }
}

// MARK: - Everything that is saved on the device

struct AppData: Codable {
    var userName: String
    var completedLessons: Set<String>
    var xp: Int
    var streak: Int
    var lastActive: Date?
    var badges: Set<Badge>
    var scans: [ScanRecord]
    var lineage: [LineageNode]
    var products: [Product]
    var workshops: [Workshop]
    var bookings: [Booking]
    var ledger: [LedgerEntry]
    var purchases: [String]
    var unlockAll: Bool

    static func fresh() -> AppData {
        AppData(
            userName: "Student",
            completedLessons: [],
            xp: 0,
            streak: 0,
            lastActive: nil,
            badges: [],
            scans: [],
            lineage: SampleData.lineage,
            products: SampleData.products,
            workshops: SampleData.workshops(from: Date()),
            bookings: [],
            ledger: SampleData.ledger(from: Date()),
            purchases: [],
            unlockAll: false
        )
    }
}
