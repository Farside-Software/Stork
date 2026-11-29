//
//  CalendarGridView.swift
//  StorkFeatureDashboard
//
//  A month grid with per-day delivery indicator dots, or — Stork Pro — a heat map that
//  shades each day by how many deliveries it holds relative to the busiest day shown.
//

#if os(iOS)
import SwiftUI
import StorkCore
import StorkDesignSystem

struct CalendarGridView: View {
    let displayedMonth: Date
    @Binding var selectedDate: Date
    let deliveries: [Delivery]
    var showsHeatMap: Bool = false

    private let calendar = Calendar.current
    private let columns = Array(repeating: GridItem(.flexible()), count: 7)
    private let weekdaySymbols = Calendar.current.shortWeekdaySymbols

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                ForEach(weekdaySymbols, id: \.self) { symbol in
                    Text(symbol).font(.caption).fontWeight(.medium).foregroundStyle(.secondary).frame(maxWidth: .infinity)
                }
            }
            LazyVGrid(columns: columns, spacing: 8) {
                // Identify by grid position, not the date: the leading/trailing blanks are all
                // nil, so `id: \.self` collides those slots to one ID (undefined layout).
                let busiestDay = maxDeliveriesInMonth()
                ForEach(Array(daysInMonth().enumerated()), id: \.offset) { _, date in
                    if let date {
                        let dayDeliveries = deliveriesOn(date)
                        DayCell(
                            date: date,
                            isSelected: calendar.isDate(date, inSameDayAs: selectedDate),
                            isToday: calendar.isDateInToday(date),
                            deliveriesForDay: dayDeliveries,
                            heatIntensity: showsHeatMap ? heatIntensity(count: dayDeliveries.count, max: busiestDay) : nil,
                            onTap: { selectedDate = date }
                        )
                    } else {
                        Color.clear.frame(height: 44)
                    }
                }
            }
        }
    }

    private func daysInMonth() -> [Date?] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: displayedMonth),
              let monthFirstWeek = calendar.dateInterval(of: .weekOfMonth, for: monthInterval.start) else {
            return []
        }
        var days: [Date?] = []
        var current = monthFirstWeek.start
        for _ in 0..<42 {
            days.append(calendar.isDate(current, equalTo: displayedMonth, toGranularity: .month) ? current : nil)
            current = calendar.date(byAdding: .day, value: 1, to: current) ?? current
        }
        while days.count > 7 && days.suffix(7).allSatisfy({ $0 == nil }) {
            days.removeLast(7)
        }
        return days
    }

    private func deliveriesOn(_ date: Date) -> [Delivery] {
        deliveries.filter { calendar.isDate($0.date, inSameDayAs: date) }
    }

    private func maxDeliveriesInMonth() -> Int {
        var counts: [Date: Int] = [:]
        for delivery in deliveries where calendar.isDate(delivery.date, equalTo: displayedMonth, toGranularity: .month) {
            counts[calendar.startOfDay(for: delivery.date), default: 0] += 1
        }
        return counts.values.max() ?? 0
    }

    /// 0 for an empty day, otherwise 0.25…1 scaled against the month's busiest day.
    static func heatIntensity(count: Int, max: Int) -> Double {
        guard count > 0, max > 0 else { return 0 }
        return 0.25 + 0.75 * (Double(count) / Double(max))
    }

    private func heatIntensity(count: Int, max: Int) -> Double {
        Self.heatIntensity(count: count, max: max)
    }
}

/// A small calendar marker whose shape, as well as its colour, says what it stands for.
private struct DeliveryMarker: View {
    enum Shape { case circle, diamond, square, pill }
    let shape: Shape
    let style: AnyShapeStyle

    var body: some View {
        Group {
            switch shape {
            case .circle: Circle().fill(style).frame(width: 7, height: 7)
            case .diamond: RoundedRectangle(cornerRadius: 1).fill(style).frame(width: 6, height: 6).rotationEffect(.degrees(45))
            case .square: RoundedRectangle(cornerRadius: 1).fill(style).frame(width: 6, height: 6)
            case .pill: Capsule().fill(style).frame(width: 11, height: 6)
            }
        }
        .accessibilityHidden(true)
    }
}

private struct DayCell: View {
    let date: Date
    let isSelected: Bool
    let isToday: Bool
    let deliveriesForDay: [Delivery]
    /// Heat-map shading (0…1) when the Pro heat map is on; `nil` draws dots.
    var heatIntensity: Double? = nil
    let onTap: () -> Void

    private let calendar = Calendar.current

    private var heatFill: Color? {
        guard let heatIntensity, heatIntensity > 0, !isSelected else { return nil }
        return Color.storkPurple.opacity(heatIntensity * 0.75)
    }

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                Text("\(calendar.component(.day, from: date))", bundle: .module)
                    .font(.body)
                    .fontWeight(isToday ? .bold : .regular)
                    .foregroundStyle(isSelected ? .white : (isToday ? .storkPurpleInk : .primary))

                if heatIntensity != nil {
                    if !deliveriesForDay.isEmpty {
                        Text("\(deliveriesForDay.count)", bundle: .module)
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundStyle(isSelected ? .white : .primary)
                            .frame(height: 6)
                    } else {
                        Color.clear.frame(height: 6)
                    }
                } else if !deliveriesForDay.isEmpty {
                    HStack(spacing: 2) {
                        ForEach(deliveriesForDay.prefix(3).indices, id: \.self) { index in
                            DeliveryMarker(shape: markerShape(for: deliveriesForDay[index]), style: dotStyle(for: deliveriesForDay[index]))
                        }
                        if deliveriesForDay.count > 3 {
                            Text("+", bundle: .module).font(.system(size: 8)).foregroundStyle(.secondary)
                        }
                    }
                } else {
                    Color.clear.frame(height: 6)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(RoundedRectangle(cornerRadius: 8).fill(isSelected ? Color.storkPurpleFill : (heatFill ?? Color.clear)))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }

    /// Same rule as the list row's gradient: blue for boys, pink for girls, purple for a loss,
    /// blended when a delivery has several. A single colour is solid.
    private func dotStyle(for delivery: Delivery) -> AnyShapeStyle {
        let babies = delivery.babies ?? []
        let colors = Array(repeating: Color.storkBlue, count: babies.count { $0.sex == .male })
            + Array(repeating: Color.storkPink, count: babies.count { $0.sex == .female })
            + Array(repeating: Color.storkPurple, count: babies.count { $0.sex == .loss })
        guard let first = colors.first else { return AnyShapeStyle(Color.gray) }
        if Set(colors.map { "\($0)" }).count == 1 { return AnyShapeStyle(first) }
        return AnyShapeStyle(LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing))
    }

    /// The colour dots are also told apart by shape, so sex is not carried by colour alone:
    /// circle = boys, diamond = girls, square = loss, a wider pill when a delivery has more than one.
    private func markerShape(for delivery: Delivery) -> DeliveryMarker.Shape {
        let babies = delivery.babies ?? []
        let kinds = Set(babies.map(\.sex))
        guard kinds.count == 1, let only = kinds.first else { return babies.isEmpty ? .circle : .pill }
        switch only {
        case .male: return .circle
        case .female: return .diamond
        case .loss: return .square
        }
    }

    /// "2 boys, 1 girl" for a day's deliveries, so VoiceOver gets what the dot colours show.
    private var sexSummary: String {
        let babies = deliveriesForDay.flatMap { $0.babies ?? [] }
        var parts: [String] = []
        let boys = babies.count { $0.sex == .male }, girls = babies.count { $0.sex == .female }, losses = babies.count { $0.sex == .loss }
        if boys > 0 { parts.append(String(localized: "^[\(boys) boy](inflect: true)", bundle: .module)) }
        if girls > 0 { parts.append(String(localized: "^[\(girls) girl](inflect: true)", bundle: .module)) }
        if losses > 0 { parts.append(String(localized: "^[\(losses) loss](inflect: true)", bundle: .module)) }
        return parts.joined(separator: ", ")
    }

    private var accessibilityLabel: String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        var dateString = dateFormatter.string(from: date)
        if isToday { dateString = "Today, \(dateString)" }
        if deliveriesForDay.isEmpty { return dateString }
        let babyCount = deliveriesForDay.reduce(0) { $0 + ($1.babies?.count ?? $1.babyCount) }
        let deliveryPart = deliveriesForDay.count == 1 ? String(localized: "1 delivery", bundle: .module) : String(localized: "\(deliveriesForDay.count) deliveries", bundle: .module)
        let babyPart = babyCount == 1 ? String(localized: "1 baby", bundle: .module) : String(localized: "\(babyCount) babies", bundle: .module)
        let sexPart = sexSummary
        return sexPart.isEmpty ? "\(dateString), \(deliveryPart), \(babyPart)" : "\(dateString), \(deliveryPart), \(babyPart): \(sexPart)"
    }
}
#endif
