import Foundation

/// Builds Sadu-style pattern grids. Every grid is 12 threads wide (the practice loom width).
/// Pattern names are working titles until confirmed with Al Dhafra's master weavers.
enum PatternFactory {
    /// Warp-faced stripes run along the length, so every row repeats the one before.
    static func stripes(width: Int = 12, height: Int = 12) -> [[ThreadColor]] {
        let bands: [ThreadColor] = [.red, .red, .cream, .black, .black, .cream]
        return (0..<height).map { (_: Int) -> [ThreadColor] in
            (0..<width).map { (x: Int) -> ThreadColor in bands[x % bands.count] }
        }
    }

    static func grains(width: Int = 12, height: Int = 12) -> [[ThreadColor]] {
        (0..<height).map { (y: Int) -> [ThreadColor] in
            (0..<width).map { (x: Int) -> ThreadColor in
                if x == 0 || x == width - 1 { return .black }
                return (x + 2 * y) % 4 == 0 ? .cream : .red
            }
        }
    }

    static func teeth(width: Int = 12, height: Int = 12) -> [[ThreadColor]] {
        (0..<height).map { (y: Int) -> [ThreadColor] in
            let band = y / 4
            let r = y % 4
            return (0..<width).map { (x: Int) -> ThreadColor in
                let local = Double(x % 8)
                let inside = abs(local - 3.5) <= Double(r) + 0.5
                if inside { return band % 2 == 0 ? .red : .black }
                return .cream
            }
        }
    }

    static func chevron(width: Int = 12, height: Int = 12) -> [[ThreadColor]] {
        (0..<height).map { (y: Int) -> [ThreadColor] in
            (0..<width).map { (x: Int) -> ThreadColor in
                let m = x < width / 2 ? x : width - 1 - x
                let k = (m + y) % 6
                if k < 2 { return .red }
                if k == 3 { return .black }
                return .cream
            }
        }
    }

    static func diamond(width: Int = 12, height: Int = 12) -> [[ThreadColor]] {
        (0..<height).map { (y: Int) -> [ThreadColor] in
            (0..<width).map { (x: Int) -> ThreadColor in
                let cx = Double(x % 6) - 2.5
                let cy = Double(y % 6) - 2.5
                let d = abs(cx) + abs(cy)
                if d <= 1 { return .cream }
                if d <= 2 { return .red }
                if d <= 3 { return .black }
                return .red
            }
        }
    }

    static func ghaf(width: Int = 12, height: Int = 12) -> [[ThreadColor]] {
        (0..<height).map { (y: Int) -> [ThreadColor] in
            if y == 0 || y == height - 1 { return Array(repeating: ThreadColor.sand, count: width) }
            let k = (height - 1 - y) % 4
            return (0..<width).map { (x: Int) -> ThreadColor in
                if x == 5 || x == 6 { return .black }
                if x == 4 - k || x == 7 + k { return .red }
                return .cream
            }
        }
    }
}

enum SampleData {
    static let patterns: [SaduPattern] = [
        SaduPattern(id: "stripes", name: "Lengthwise Stripes",
                    meaning: "Every Sadu weaver begins with stripes. Each row repeats the one before, so your hands learn the rhythm.",
                    rows: PatternFactory.stripes()),
        SaduPattern(id: "grains", name: "Desert Grains",
                    meaning: "Small light dots scattered across red ground, like seeds carried by the wind.",
                    rows: PatternFactory.grains()),
        SaduPattern(id: "teeth", name: "Desert Teeth",
                    meaning: "Rows of triangles that grow one thread wider each row, used to build bands and borders.",
                    rows: PatternFactory.teeth()),
        SaduPattern(id: "chevron", name: "Dune Chevron",
                    meaning: "Mirrored arrows that echo the ridges of the dunes.",
                    rows: PatternFactory.chevron()),
        SaduPattern(id: "diamond", name: "Diamond Eye",
                    meaning: "Nested diamonds with a light centre, one of the most recognisable shapes in Sadu.",
                    rows: PatternFactory.diamond()),
        SaduPattern(id: "ghaf", name: "Ghaf Branch",
                    meaning: "A branching motif inspired by the ghaf, the UAE's national tree.",
                    rows: PatternFactory.ghaf())
    ]

    static let weavers: [Weaver] = [
        Weaver(id: "umm-rashid", name: "Umm Rashid", town: "Liwa", yearsWeaving: 45,
               quote: "The pattern lives in the hands, not on paper.",
               story: [
                "Umm Rashid learned Al Sadu as a girl in Liwa, sitting beside her mother at the ground loom through long winter afternoons.",
                "She weaves bold stripes and rows of triangles. On Naseej she records every lesson row by row, so her patterns can never be lost."
               ],
               patternIDs: ["stripes", "teeth"], isSample: true),
        Weaver(id: "umm-saeed", name: "Umm Saeed", town: "Madinat Zayed", yearsWeaving: 38,
               quote: "One row at a time, and the diamond finds you.",
               story: [
                "In Madinat Zayed, Umm Saeed is known for fine diamonds with a light centre.",
                "She teaches patience first. Every time a student finishes one of her lessons, she earns a learning royalty."
               ],
               patternIDs: ["grains", "diamond"], isSample: true),
        Weaver(id: "mariam", name: "Mariam", town: "Ghayathi", yearsWeaving: 22,
               quote: "Every thread you add keeps someone's story alive.",
               story: [
                "Mariam learned from her grandmother in Ghayathi and now weaves branching motifs inspired by the ghaf tree.",
                "During the winter season she runs sunset weaving circles for visitors, and most of each ticket goes to her."
               ],
               patternIDs: ["chevron", "ghaf"], isSample: true)
    ]

    static let lessons: [Lesson] = [
        Lesson(id: "l1", title: "First Stripes", level: .beginner, patternID: "stripes", masterID: "umm-rashid",
               minutes: 10, xp: 40, rowsToWeave: 6,
               steps: [
                "Choose red and drag across the first two threads on the left.",
                "Follow the order across the row: red, red, cream, black, black, cream.",
                "Press Beat row to pack the thread tight. Thread Check outlines any thread that doesn't match.",
                "Stripes repeat every row, so use Repeat to copy your last row."
               ]),
        Lesson(id: "l2", title: "Desert Grains", level: .beginner, patternID: "grains", masterID: "umm-saeed",
               minutes: 12, xp: 50, rowsToWeave: 6,
               steps: [
                "Start with the black edge threads on both sides.",
                "Fill the row with red, then place cream dots every four threads.",
                "Each row shifts the dots, so watch the highlighted row on the pattern card.",
                "Beat each row and let Thread Check guide you."
               ]),
        Lesson(id: "l3", title: "Desert Teeth", level: .intermediate, patternID: "teeth", masterID: "umm-rashid",
               minutes: 15, xp: 70, rowsToWeave: 8,
               steps: [
                "The triangle starts as two threads at its point.",
                "Each new row grows the triangle by one thread on each side.",
                "After four rows the colour switches from red to black.",
                "Keep the cream background clean between the triangles."
               ]),
        Lesson(id: "l4", title: "Dune Chevron", level: .intermediate, patternID: "chevron", masterID: "mariam",
               minutes: 15, xp: 70, rowsToWeave: 8,
               steps: [
                "The left half and the right half mirror each other.",
                "Weave the left half first, then copy it backwards on the right.",
                "Each row moves the arrow one thread along.",
                "A thin black line follows every red band."
               ]),
        Lesson(id: "l5", title: "Diamond Eye", level: .advanced, patternID: "diamond", masterID: "umm-saeed",
               minutes: 20, xp: 100, rowsToWeave: 12,
               steps: [
                "Each diamond is six threads wide, with a cream eye at its centre.",
                "Around the eye comes a red ring, then a black ring.",
                "Two diamonds sit side by side across the loom.",
                "Count from the centre outwards and the diamond builds itself."
               ]),
        Lesson(id: "l6", title: "Ghaf Branch", level: .advanced, patternID: "ghaf", masterID: "mariam",
               minutes: 20, xp: 100, rowsToWeave: 12,
               steps: [
                "Start and finish with a sand border row.",
                "Two black threads in the middle form the trunk.",
                "Red branches step outwards one thread per row, then start again.",
                "Keep both branches the same distance from the trunk."
               ])
    ]

    static let lineage: [LineageNode] = [
        LineageNode(id: "umm-rashid", name: "Umm Rashid", town: "Liwa", role: .master, teacherID: nil),
        LineageNode(id: "umm-saeed", name: "Umm Saeed", town: "Madinat Zayed", role: .master, teacherID: nil),
        LineageNode(id: "mariam", name: "Mariam", town: "Ghayathi", role: .master, teacherID: nil),
        LineageNode(id: "hessa", name: "Hessa", town: "Liwa", role: .learner, teacherID: "umm-rashid"),
        LineageNode(id: "fatima", name: "Fatima", town: "Liwa", role: .learner, teacherID: "umm-rashid"),
        LineageNode(id: "noor", name: "Noor", town: "Liwa", role: .learner, teacherID: "hessa"),
        LineageNode(id: "aisha", name: "Aisha", town: "Madinat Zayed", role: .learner, teacherID: "umm-saeed"),
        LineageNode(id: "shamsa", name: "Shamsa", town: "Ghayathi", role: .learner, teacherID: "mariam"),
        LineageNode(id: "latifa", name: "Latifa", town: "Ghayathi", role: .learner, teacherID: "shamsa")
    ]

    static let products: [Product] = [
        Product(id: "p1", title: "Diamond Eye bookmark", patternID: "diamond", makerName: "Hessa", masterID: "umm-saeed", price: 40, hours: 2.5, stock: 4),
        Product(id: "p2", title: "Desert Teeth keychain", patternID: "teeth", makerName: "Fatima", masterID: "umm-rashid", price: 35, hours: 2, stock: 6),
        Product(id: "p3", title: "Ghaf Branch phone strap", patternID: "ghaf", makerName: "Shamsa", masterID: "mariam", price: 45, hours: 3, stock: 3),
        Product(id: "p4", title: "Desert Grains coaster set", patternID: "grains", makerName: "Aisha", masterID: "umm-saeed", price: 60, hours: 4, stock: 5),
        Product(id: "p5", title: "Stripe bracelet", patternID: "stripes", makerName: "Noor", masterID: "umm-rashid", price: 25, hours: 1.5, stock: 8),
        Product(id: "p6", title: "Dune Chevron pouch", patternID: "chevron", makerName: "Latifa", masterID: "mariam", price: 85, hours: 6, stock: 1)
    ]

    static func workshops(from now: Date) -> [Workshop] {
        let cal = Calendar.current
        func day(_ offset: Int, _ hour: Int) -> Date {
            let base = cal.date(byAdding: .day, value: offset, to: cal.startOfDay(for: now)) ?? now
            return cal.date(byAdding: .hour, value: hour, to: base) ?? base
        }
        return [
            Workshop(id: "w1", title: "Weave your own bookmark", weaverID: "umm-rashid", town: "Liwa",
                     date: day(3, 10), durationMinutes: 60, price: 120, capacity: 8, booked: 3),
            Workshop(id: "w2", title: "Sadu for families", weaverID: "umm-saeed", town: "Madinat Zayed",
                     date: day(6, 16), durationMinutes: 90, price: 90, capacity: 12, booked: 9),
            Workshop(id: "w3", title: "Sunset Sadu circle", weaverID: "mariam", town: "Ghayathi",
                     date: day(9, 17), durationMinutes: 75, price: 100, capacity: 6, booked: 6),
            Workshop(id: "w4", title: "Diamond Eye masterclass", weaverID: "umm-saeed", town: "Madinat Zayed",
                     date: day(14, 10), durationMinutes: 120, price: 180, capacity: 6, booked: 1)
        ]
    }

    static func ledger(from now: Date) -> [LedgerEntry] {
        [
            LedgerEntry(date: now.addingTimeInterval(-3_600 * 5), recipientID: "umm-saeed", recipientName: "Umm Saeed",
                        amount: 4, reason: "Royalty: her pattern in “Diamond Eye bookmark”", kind: .saleRoyalty),
            LedgerEntry(date: now.addingTimeInterval(-86_400), recipientID: "mariam", recipientName: "Mariam",
                        amount: 255, reason: "Workshop: Sunset Sadu circle × 3", kind: .workshopFee),
            LedgerEntry(date: now.addingTimeInterval(-86_400 * 2), recipientID: "umm-rashid", recipientName: "Umm Rashid",
                        amount: 2, reason: "Taught “First Stripes” to Hessa", kind: .learningRoyalty)
        ]
    }
}
