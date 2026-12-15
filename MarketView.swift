import SwiftUI
import Charts

struct MarketView: View {
    enum MarketTab: String, CaseIterable, Identifiable {
        case shop = "Shop"
        case workshops = "Workshops"
        case royalties = "Royalties"
        var id: String { rawValue }
    }

    @State private var tab: MarketTab = .shop
    @State private var showCalculator = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 10) {
                Picker("Market section", selection: $tab) {
                    ForEach(MarketTab.allCases) { t in
                        Text(t.rawValue).tag(t)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .onChange(of: tab) { _, _ in Haptics.select() }

                ZStack {
                    switch tab {
                    case .shop:
                        ShopView().transition(.opacity)
                    case .workshops:
                        WorkshopsView().transition(.opacity)
                    case .royalties:
                        RoyaltiesView().transition(.opacity)
                    }
                }
                .animation(.easeInOut(duration: 0.2), value: tab)
            }
            .background(Theme.backgroundGradient.ignoresSafeArea())
            .navigationTitle("Market")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showCalculator = true
                    } label: {
                        Label("Fair price", systemImage: "function")
                    }
                }
            }
            .sheet(isPresented: $showCalculator) { FairPriceView() }
        }
    }
}

// MARK: - Shop

struct ShopView: View {
    @Environment(AppStore.self) private var store
    @State private var selected: Product?
    private let columns = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 14) {
                ForEach(store.data.products) { product in
                    Button {
                        Haptics.tap()
                        selected = product
                    } label: {
                        ProductCard(product: product)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
            Text("Every sale pays the maker 85% and gives the master weaver whose pattern it uses a 10% royalty.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .padding(.horizontal)
                .padding(.bottom)
        }
        .sheet(item: $selected) { p in
            ProductDetailView(productID: p.id)
        }
    }
}

struct ProductCard: View {
    @Environment(AppStore.self) private var store
    let product: Product

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let p = store.pattern(product.patternID) {
                WovenGrid(rows: p.rows, showsGrid: false)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            Text(product.title)
                .font(.subheadline.weight(.semibold))
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text("by \(product.makerName)").font(.caption).foregroundStyle(.secondary)
            HStack {
                Text(aed(product.price)).font(.headline).foregroundStyle(Theme.gold)
                Spacer()
                Text(product.stock > 0 ? "\(product.stock) left" : "Sold out")
                    .font(.caption2)
                    .foregroundStyle(product.stock > 0 ? Theme.sand : .red)
            }
        }
        .card(padding: 12)
    }
}

struct ProductDetailView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let productID: String
    @State private var confirm = false
    @State private var errorText: String?

    private var product: Product? { store.data.products.first { $0.id == productID } }

    var body: some View {
        NavigationStack {
            ScrollView {
                if let product {
                    content(product)
                }
            }
            .background(Theme.backgroundGradient.ignoresSafeArea())
            .navigationTitle(product?.title ?? "")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") { dismiss() }
                }
            }
            .confirmationDialog("Buy this piece for \(aed(product?.price ?? 0))?", isPresented: $confirm, titleVisibility: .visible) {
                Button("Buy (demo)") { buy() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This is a demo checkout. No real payment is taken.")
            }
        }
    }

    @ViewBuilder
    private func content(_ product: Product) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            if let p = store.pattern(product.patternID) {
                WovenGrid(rows: p.rows)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .shadow(color: .black.opacity(0.4), radius: 14, y: 8)
            }
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(product.title).font(Theme.serif(24))
                    Text(aed(product.price)).font(.title3.weight(.bold)).foregroundStyle(Theme.gold)
                }
                Spacer()
                Chip(text: product.stock > 0 ? "\(product.stock) in stock" : "Sold out",
                     color: product.stock > 0 ? Theme.sand : .red)
            }
            provenance(product)
            moneySplit(product)
            if let errorText {
                Text(errorText).font(.caption).foregroundStyle(.red)
            }
            Button {
                confirm = true
            } label: {
                Label(product.stock > 0 ? "Buy this piece" : "Sold out", systemImage: "bag")
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(product.stock == 0)
        }
        .padding()
    }

    private func provenance(_ product: Product) -> some View {
        let master = store.weaver(product.masterID)
        return HStack(spacing: 16) {
            if let qr = QRCode.image(for: "naseej://piece/\(product.id)?maker=\(product.makerName)&master=\(product.masterID)") {
                Image(uiImage: qr)
                    .interpolation(.none)
                    .resizable()
                    .frame(width: 96, height: 96)
                    .padding(6)
                    .background(RoundedRectangle(cornerRadius: 10).fill(Color.white))
            }
            VStack(alignment: .leading, spacing: 6) {
                Text("Scan to meet the makers").font(.caption).foregroundStyle(.secondary)
                Label("Made by \(product.makerName)", systemImage: "hand.raised")
                Label("Taught by \(master?.name ?? "a master weaver")", systemImage: "person.crop.circle.badge.checkmark")
                Label(String(format: "%.1f hours of weaving", product.hours), systemImage: "clock")
            }
            .font(.subheadline)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }

    private func moneySplit(_ product: Product) -> some View {
        let parts: [(name: String, share: Double, color: Color)] = [
            ("Maker", AppStore.makerShare, Theme.gold),
            ("Master's royalty", AppStore.masterRoyalty, Theme.crimson),
            ("Naseej", AppStore.platformShare, Theme.sand)
        ]
        return VStack(alignment: .leading, spacing: 10) {
            Text("Where your money goes").font(.headline)
            GeometryReader { geo in
                HStack(spacing: 2) {
                    ForEach(parts, id: \.name) { part in
                        RoundedRectangle(cornerRadius: 4)
                            .fill(part.color)
                            .frame(width: max(2, geo.size.width * part.share - 2))
                    }
                }
            }
            .frame(height: 14)
            ForEach(parts, id: \.name) { part in
                HStack {
                    Circle().fill(part.color).frame(width: 8, height: 8)
                    Text(part.name)
                    Spacer()
                    Text(aed(product.price * part.share, decimals: 2)).monospacedDigit()
                }
                .font(.subheadline)
            }
        }
        .card()
    }

    private func buy() {
        guard let product else { return }
        switch store.purchase(product) {
        case .success:
            Haptics.success()
            errorText = nil
        case .failure(let error):
            Haptics.error()
            errorText = error.localizedDescription
        }
    }
}

// MARK: - Workshops

struct WorkshopsView: View {
    @Environment(AppStore.self) private var store
    @State private var booking: Workshop?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Visitor workshops").font(Theme.serif(21))
                Text("Book a session with a master weaver during the winter season. 85% of every ticket goes straight to her.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                ForEach(store.data.workshops) { w in
                    WorkshopRow(workshop: w) {
                        Haptics.tap()
                        booking = w
                    }
                }
                if !store.data.bookings.isEmpty {
                    Text("My bookings").font(Theme.serif(21)).padding(.top, 8)
                    ForEach(store.data.bookings) { b in
                        if let w = store.data.workshops.first(where: { $0.id == b.workshopID }) {
                            HStack {
                                Image(systemName: "ticket.fill").foregroundStyle(Theme.gold)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(w.title).font(.subheadline.weight(.semibold))
                                    Text("\(b.guestName) · \(b.seats) seat\(b.seats == 1 ? "" : "s") · \(w.date.formatted(date: .abbreviated, time: .shortened))")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text(aed(b.total)).font(.subheadline.monospacedDigit()).foregroundStyle(Theme.gold)
                            }
                            .card(padding: 12)
                        }
                    }
                }
            }
            .padding()
        }
        .sheet(item: $booking) { w in
            BookingSheet(workshopID: w.id)
                .presentationDetents([.medium])
        }
    }
}

struct WorkshopRow: View {
    @Environment(AppStore.self) private var store
    let workshop: Workshop
    var onBook: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(spacing: 2) {
                Text(workshop.date.formatted(.dateTime.day())).font(.title2.weight(.bold))
                Text(workshop.date.formatted(.dateTime.month(.abbreviated)))
                    .font(.caption)
                    .textCase(.uppercase)
            }
            .frame(width: 54, height: 62)
            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Theme.crimson))
            VStack(alignment: .leading, spacing: 4) {
                Text(workshop.title).font(.headline)
                Text("\(store.weaver(workshop.weaverID)?.name ?? "") · \(workshop.town)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("\(workshop.date.formatted(date: .omitted, time: .shortened)) · \(workshop.durationMinutes) min · \(aed(workshop.price))")
                    .font(.caption)
                    .foregroundStyle(Theme.sand)
                ProgressView(value: Double(workshop.booked), total: Double(workshop.capacity))
                    .tint(Theme.gold)
                    .animation(.spring(response: 0.5, dampingFraction: 0.8), value: workshop.booked)
                Text(workshop.seatsLeft > 0 ? "\(workshop.seatsLeft) of \(workshop.capacity) seats left" : "Fully booked")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
            Button("Book", action: onBook)
                .buttonStyle(SecondaryButtonStyle())
                .disabled(workshop.seatsLeft == 0)
        }
        .card(padding: 12)
    }
}

struct BookingSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let workshopID: String
    @State private var seats = 1
    @State private var name = ""
    @State private var errorText: String?

    var body: some View {
        if let w = store.data.workshops.first(where: { $0.id == workshopID }) {
            VStack(alignment: .leading, spacing: 16) {
                Text(w.title).font(Theme.serif(24))
                Text("\(store.weaver(w.weaverID)?.name ?? "") · \(w.town) · \(w.date.formatted(date: .abbreviated, time: .shortened))")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                TextField("Your name", text: $name)
                    .textFieldStyle(.roundedBorder)
                Stepper("Seats: \(seats)", value: $seats, in: 1...max(1, w.seatsLeft))
                HStack {
                    Text("Total")
                    Spacer()
                    Text(aed(Double(seats) * w.price))
                        .font(.headline)
                        .foregroundStyle(Theme.gold)
                        .contentTransition(.numericText())
                        .animation(.snappy, value: seats)
                }
                if let errorText {
                    Text(errorText).font(.caption).foregroundStyle(.red)
                }
                Button("Confirm booking (demo)") { confirm(w) }
                    .buttonStyle(PrimaryButtonStyle())
            }
            .padding(24)
            .presentationBackground(Theme.night)
            .onAppear {
                if name.isEmpty { name = store.data.userName }
            }
        }
    }

    private func confirm(_ w: Workshop) {
        switch store.book(w, seats: seats, guestName: name) {
        case .success:
            Haptics.success()
            dismiss()
        case .failure(let error):
            Haptics.error()
            errorText = error.localizedDescription
        }
    }
}

// MARK: - Royalties

struct RoyaltiesView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("How master weavers earn").font(Theme.serif(20))
                    Label("10% of every piece sold that uses her pattern", systemImage: "bag")
                    Label("AED 2 each time a student finishes one of her lessons (sponsor pool)", systemImage: "book")
                    Label("85% of every workshop ticket", systemImage: "ticket")
                }
                .font(.subheadline)
                .frame(maxWidth: .infinity, alignment: .leading)
                .card()

                VStack(alignment: .leading, spacing: 10) {
                    Text("Earned so far").font(.headline)
                    Chart(store.masterTotals, id: \.weaver.id) { item in
                        BarMark(x: .value("AED", item.total), y: .value("Weaver", item.weaver.name))
                            .foregroundStyle(Theme.gold.gradient)
                            .cornerRadius(4)
                            .annotation(position: .trailing) {
                                Text(aed(item.total, decimals: 2)).font(.caption2).foregroundStyle(.secondary)
                            }
                    }
                    .chartXAxis(.hidden)
                    .frame(height: 170)
                }
                .card()

                Text("Recent payouts").font(Theme.serif(20))
                ForEach(store.data.ledger.prefix(30)) { entry in
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: entry.kind.icon)
                            .foregroundStyle(Theme.gold)
                            .frame(width: 24)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(entry.recipientName).font(.subheadline.weight(.semibold))
                            Text(entry.reason).font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("+" + aed(entry.amount, decimals: 2))
                                .font(.subheadline.monospacedDigit())
                                .foregroundStyle(Theme.gold)
                            Text(entry.date.formatted(.relative(presentation: .named)))
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .card(padding: 12)
                }
            }
            .padding()
        }
    }
}

// MARK: - Fair price calculator

struct FairPriceView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var hours: Double = 3
    @State private var materials: Double = 15
    @State private var rate: Double = 25

    private var labour: Double { hours * rate }
    /// The maker keeps 85%, so the listing price is set so that 85% covers labour + materials in full.
    private var listPrice: Double { (labour + materials) / AppStore.makerShare }

    var body: some View {
        NavigationStack {
            Form {
                Section("Your work") {
                    VStack(alignment: .leading) {
                        Text("Hours weaving: \(hours, specifier: "%.1f")")
                        Slider(value: $hours, in: 0.5...20, step: 0.5)
                    }
                    VStack(alignment: .leading) {
                        Text("Hourly rate: \(aed(rate))")
                        Slider(value: $rate, in: 10...80, step: 5)
                    }
                    Stepper("Materials: \(aed(materials))", value: $materials, in: 0...300, step: 5)
                }
                Section("Suggested price") {
                    row("Your labour", labour)
                    row("Materials", materials)
                    row("Master's royalty (10%)", listPrice * AppStore.masterRoyalty)
                    row("Naseej (5%)", listPrice * AppStore.platformShare)
                    HStack {
                        Text("List it for").font(.headline)
                        Spacer()
                        Text(aed(listPrice))
                            .font(.title3.weight(.bold))
                            .foregroundStyle(Theme.gold)
                            .contentTransition(.numericText())
                            .animation(.snappy, value: listPrice)
                    }
                }
                Section {
                    Text("This price pays for your time and wool in full. The royalty goes to the master weaver whose pattern you used.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.backgroundGradient.ignoresSafeArea())
            .navigationTitle("Fair price")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func row(_ label: String, _ value: Double) -> some View {
        HStack {
            Text(label)
            Spacer()
            Text(aed(value, decimals: 2)).monospacedDigit().foregroundStyle(.secondary)
        }
    }
}
