import SwiftUI

struct AddBookingView: View {
    @EnvironmentObject var bookingStore: BookingStore
    @Environment(\.dismiss) var dismiss

    @State private var dogName = ""
    @State private var ownerName = ""
    @State private var startDate = Date()
    @State private var endDate = Date()
    @State private var notes = ""
    @State private var selectedColor = BookingColor.blue

    var body: some View {
        NavigationView {
            Form {
                Section("Dog Information") {
                    TextField("Dog Name", text: $dogName)
                    TextField("Owner Name", text: $ownerName)
                }

                Section("Booking Dates") {
                    DatePicker("Start Date", selection: $startDate, displayedComponents: .date)
                    DatePicker("End Date", selection: $endDate, displayedComponents: .date)
                }

                Section("Color Code") {
                    Picker("Color", selection: $selectedColor) {
                        ForEach(BookingColor.allCases, id: \.self) { color in
                            HStack {
                                Circle()
                                    .fill(color.swiftUIColor)
                                    .frame(width: 20, height: 20)
                                Text(color.rawValue.capitalized)
                            }
                            .tag(color)
                        }
                    }
                }

                Section("Notes") {
                    TextEditor(text: $notes)
                        .frame(height: 100)
                }
            }
            .navigationTitle("New Booking")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveBooking()
                    }
                    .disabled(dogName.isEmpty || ownerName.isEmpty)
                }
            }
        }
    }

    private func saveBooking() {
        let booking = Booking(
            dogName: dogName,
            ownerName: ownerName,
            startDate: startDate,
            endDate: endDate,
            notes: notes,
            color: selectedColor
        )
        bookingStore.addBooking(booking)
        dismiss()
    }
}

#Preview {
    AddBookingView()
        .environmentObject(BookingStore())
}
