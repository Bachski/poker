import Foundation
import SwiftUI

class BookingStore: ObservableObject {
    @Published var bookings: [Booking] = []

    private let saveKey = "SavedBookings"

    init() {
        loadBookings()
    }

    func addBooking(_ booking: Booking) {
        bookings.append(booking)
        saveBookings()
    }

    func updateBooking(_ booking: Booking) {
        if let index = bookings.firstIndex(where: { $0.id == booking.id }) {
            bookings[index] = booking
            saveBookings()
        }
    }

    func deleteBooking(_ booking: Booking) {
        bookings.removeAll { $0.id == booking.id }
        saveBookings()
    }

    func getBookings(for date: Date) -> [Booking] {
        let calendar = Calendar.current
        return bookings.filter { booking in
            let bookingStart = calendar.startOfDay(for: booking.startDate)
            let bookingEnd = calendar.startOfDay(for: booking.endDate)
            let targetDate = calendar.startOfDay(for: date)
            return targetDate >= bookingStart && targetDate <= bookingEnd
        }
    }

    func getBookings(from startDate: Date, to endDate: Date) -> [Booking] {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: startDate)
        let end = calendar.startOfDay(for: endDate)

        return bookings.filter { booking in
            let bookingStart = calendar.startOfDay(for: booking.startDate)
            let bookingEnd = calendar.startOfDay(for: booking.endDate)

            // Check for any overlap
            return bookingStart <= end && bookingEnd >= start
        }
    }

    func hasAvailability(from startDate: Date, to endDate: Date, maxDogs: Int = 3) -> Bool {
        let calendar = Calendar.current
        var currentDate = calendar.startOfDay(for: startDate)
        let end = calendar.startOfDay(for: endDate)

        while currentDate <= end {
            let bookingsOnDay = getBookings(for: currentDate)
            if bookingsOnDay.count >= maxDogs {
                return false
            }
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate)!
        }

        return true
    }

    private func saveBookings() {
        if let encoded = try? JSONEncoder().encode(bookings) {
            UserDefaults.standard.set(encoded, forKey: saveKey)
        }
    }

    private func loadBookings() {
        if let data = UserDefaults.standard.data(forKey: saveKey),
           let decoded = try? JSONDecoder().decode([Booking].self, from: data) {
            bookings = decoded
        }
    }
}
