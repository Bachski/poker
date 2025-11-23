import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    @State private var showingSettings = false

    var body: some View {
        TabView(selection: $selectedTab) {
            ChatView()
                .tabItem {
                    Label("AI Assistant", systemImage: "message.fill")
                }
                .tag(0)

            CalendarView()
                .tabItem {
                    Label("Calendar", systemImage: "calendar")
                }
                .tag(1)
        }
        .overlay(alignment: .topTrailing) {
            if selectedTab == 0 {
                Button(action: { showingSettings = true }) {
                    Image(systemName: "gear")
                        .font(.title3)
                        .foregroundColor(.blue)
                        .padding()
                }
            }
        }
        .sheet(isPresented: $showingSettings) {
            SettingsView()
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(BookingStore())
}
