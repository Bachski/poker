import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    @State private var apiKey: String = ""
    @State private var showingSaved = false

    var body: some View {
        NavigationView {
            Form {
                Section {
                    Text("To use the AI assistant, you need to provide your OpenAI API key.")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    SecureField("OpenAI API Key", text: $apiKey)

                    Link("Get your API key from OpenAI", destination: URL(string: "https://platform.openai.com/api-keys")!)
                        .font(.caption)
                } header: {
                    Text("OpenAI Configuration")
                }

                Section {
                    Button("Save API Key") {
                        saveAPIKey()
                    }
                    .disabled(apiKey.isEmpty)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .alert("API Key Saved", isPresented: $showingSaved) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("Your OpenAI API key has been saved securely.")
            }
            .onAppear {
                loadAPIKey()
            }
        }
    }

    private func saveAPIKey() {
        UserDefaults.standard.set(apiKey, forKey: "OpenAIAPIKey")
        showingSaved = true
    }

    private func loadAPIKey() {
        if let savedKey = UserDefaults.standard.string(forKey: "OpenAIAPIKey") {
            apiKey = savedKey
        }
    }
}

#Preview {
    SettingsView()
}
