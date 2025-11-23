import Foundation
import SwiftUI

struct Booking: Identifiable, Codable {
    var id: UUID
    var dogName: String
    var ownerName: String
    var startDate: Date
    var endDate: Date
    var notes: String
    var color: BookingColor

    init(
        id: UUID = UUID(),
        dogName: String,
        ownerName: String,
        startDate: Date,
        endDate: Date,
        notes: String = "",
        color: BookingColor = .blue
    ) {
        self.id = id
        self.dogName = dogName
        self.ownerName = ownerName
        self.startDate = startDate
        self.endDate = endDate
        self.notes = notes
        self.color = color
    }
}

enum BookingColor: String, Codable, CaseIterable {
    case blue = "blue"
    case green = "green"
    case orange = "orange"
    case purple = "purple"
    case pink = "pink"
    case red = "red"
    case yellow = "yellow"

    var swiftUIColor: Color {
        switch self {
        case .blue: return .blue
        case .green: return .green
        case .orange: return .orange
        case .purple: return .purple
        case .pink: return .pink
        case .red: return .red
        case .yellow: return .yellow
        }
    }
}
