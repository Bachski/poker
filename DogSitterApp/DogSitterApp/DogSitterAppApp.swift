import SwiftUI

@main
struct DogSitterAppApp: App {
    @StateObject private var bookingStore = BookingStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(bookingStore)
        }
    }
}
