import Foundation
import SwiftUI

@MainActor
class ChatViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var isLoading = false

    var bookingStore: BookingStore?
    private var openAIService: OpenAIService?

    private let apiKeyKey = "OpenAIAPIKey"

    init() {
        // In a production app, you'd want to securely store and retrieve the API key
        // For now, we'll check UserDefaults
        if let savedKey = UserDefaults.standard.string(forKey: apiKeyKey), !savedKey.isEmpty {
            self.openAIService = OpenAIService(apiKey: savedKey)
        }
    }

    func setAPIKey(_ key: String) {
        UserDefaults.standard.set(key, forKey: apiKeyKey)
        self.openAIService = OpenAIService(apiKey: key)
    }

    func addSystemMessage() {
        let systemContent = """
        You are a helpful AI assistant designed specifically for dog sitters. You can help manage dog sitting bookings, check availability, and organize schedules.

        You have access to the following functions:
        - add_booking: Add a new dog sitting booking to the calendar
        - check_availability: Check if there's availability for new bookings
        - get_bookings: Get bookings for a specific date range
        - list_all_bookings: List all current bookings

        Be friendly, professional, and helpful. When discussing bookings, always confirm important details like dates, dog names, and owner information.
        """

        messages.append(ChatMessage(role: .system, content: systemContent))
    }

    func sendMessage(_ text: String) async {
        // Add user message
        messages.append(ChatMessage(role: .user, content: text))

        guard let openAIService = openAIService else {
            messages.append(ChatMessage(
                role: .assistant,
                content: "Please set your OpenAI API key first. You can do this in the app settings."
            ))
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            // Convert messages to API format
            let apiMessages = messages.map { message in
                ["role": message.role.rawValue, "content": message.content]
            }

            // Get response from OpenAI
            let response = try await openAIService.sendMessage(
                messages: apiMessages,
                functions: getFunctionDefinitions()
            )

            guard let choice = response.choices.first else {
                throw OpenAIError.invalidResponse
            }

            // Handle function call if present
            if let functionCall = choice.message.functionCall {
                try await handleFunctionCall(functionCall)
                // After executing function, send another request to get natural language response
                await sendMessage("") // Empty message to continue conversation
            } else if let content = choice.message.content {
                messages.append(ChatMessage(role: .assistant, content: content))
            }
        } catch {
            messages.append(ChatMessage(
                role: .assistant,
                content: "Sorry, I encountered an error: \(error.localizedDescription)"
            ))
        }
    }

    func clearChat() {
        messages.removeAll()
        addSystemMessage()
    }

    // MARK: - Function Calling

    private func getFunctionDefinitions() -> [[String: Any]] {
        return [
            [
                "name": "add_booking",
                "description": "Add a new dog sitting booking to the calendar",
                "parameters": [
                    "type": "object",
                    "properties": [
                        "dog_name": [
                            "type": "string",
                            "description": "The name of the dog"
                        ],
                        "owner_name": [
                            "type": "string",
                            "description": "The name of the dog's owner"
                        ],
                        "start_date": [
                            "type": "string",
                            "description": "Start date in YYYY-MM-DD format"
                        ],
                        "end_date": [
                            "type": "string",
                            "description": "End date in YYYY-MM-DD format"
                        ],
                        "notes": [
                            "type": "string",
                            "description": "Additional notes about the booking"
                        ],
                        "color": [
                            "type": "string",
                            "enum": ["blue", "green", "orange", "purple", "pink", "red", "yellow"],
                            "description": "Color code for the booking"
                        ]
                    ],
                    "required": ["dog_name", "owner_name", "start_date", "end_date"]
                ]
            ],
            [
                "name": "check_availability",
                "description": "Check if there's availability for dog sitting during a date range",
                "parameters": [
                    "type": "object",
                    "properties": [
                        "start_date": [
                            "type": "string",
                            "description": "Start date in YYYY-MM-DD format"
                        ],
                        "end_date": [
                            "type": "string",
                            "description": "End date in YYYY-MM-DD format"
                        ],
                        "max_dogs": [
                            "type": "integer",
                            "description": "Maximum number of dogs you can handle at once (default: 3)"
                        ]
                    ],
                    "required": ["start_date", "end_date"]
                ]
            ],
            [
                "name": "get_bookings",
                "description": "Get all bookings within a date range",
                "parameters": [
                    "type": "object",
                    "properties": [
                        "start_date": [
                            "type": "string",
                            "description": "Start date in YYYY-MM-DD format"
                        ],
                        "end_date": [
                            "type": "string",
                            "description": "End date in YYYY-MM-DD format"
                        ]
                    ],
                    "required": ["start_date", "end_date"]
                ]
            ],
            [
                "name": "list_all_bookings",
                "description": "List all current and upcoming bookings",
                "parameters": [
                    "type": "object",
                    "properties": [:]
                ]
            ]
        ]
    }

    private func handleFunctionCall(_ functionCall: OpenAIResponse.FunctionCall) async throws {
        guard let bookingStore = bookingStore else { return }

        let arguments = try JSONSerialization.jsonObject(with: Data(functionCall.arguments.utf8)) as? [String: Any] ?? [:]

        var result: String = ""

        switch functionCall.name {
        case "add_booking":
            result = try addBookingFunction(arguments: arguments, bookingStore: bookingStore)

        case "check_availability":
            result = try checkAvailabilityFunction(arguments: arguments, bookingStore: bookingStore)

        case "get_bookings":
            result = try getBookingsFunction(arguments: arguments, bookingStore: bookingStore)

        case "list_all_bookings":
            result = listAllBookingsFunction(bookingStore: bookingStore)

        default:
            result = "Unknown function: \(functionCall.name)"
        }

        // Add function result as a system message
        messages.append(ChatMessage(role: .system, content: "Function result: \(result)"))
    }

    // MARK: - Function Implementations

    private func addBookingFunction(arguments: [String: Any], bookingStore: BookingStore) throws -> String {
        guard let dogName = arguments["dog_name"] as? String,
              let ownerName = arguments["owner_name"] as? String,
              let startDateStr = arguments["start_date"] as? String,
              let endDateStr = arguments["end_date"] as? String else {
            throw NSError(domain: "ChatViewModel", code: 1, userInfo: [NSLocalizedDescriptionKey: "Missing required parameters"])
        }

        let dateFormatter = ISO8601DateFormatter()
        dateFormatter.formatOptions = [.withFullDate, .withDashSeparatorInDate]

        guard let startDate = dateFormatter.date(from: startDateStr),
              let endDate = dateFormatter.date(from: endDateStr) else {
            throw NSError(domain: "ChatViewModel", code: 2, userInfo: [NSLocalizedDescriptionKey: "Invalid date format"])
        }

        let notes = arguments["notes"] as? String ?? ""
        let colorStr = arguments["color"] as? String ?? "blue"
        let color = BookingColor(rawValue: colorStr) ?? .blue

        let booking = Booking(
            dogName: dogName,
            ownerName: ownerName,
            startDate: startDate,
            endDate: endDate,
            notes: notes,
            color: color
        )

        bookingStore.addBooking(booking)

        return "Successfully added booking for \(dogName) (owner: \(ownerName)) from \(startDateStr) to \(endDateStr)"
    }

    private func checkAvailabilityFunction(arguments: [String: Any], bookingStore: BookingStore) throws -> String {
        guard let startDateStr = arguments["start_date"] as? String,
              let endDateStr = arguments["end_date"] as? String else {
            throw NSError(domain: "ChatViewModel", code: 1, userInfo: [NSLocalizedDescriptionKey: "Missing required parameters"])
        }

        let dateFormatter = ISO8601DateFormatter()
        dateFormatter.formatOptions = [.withFullDate, .withDashSeparatorInDate]

        guard let startDate = dateFormatter.date(from: startDateStr),
              let endDate = dateFormatter.date(from: endDateStr) else {
            throw NSError(domain: "ChatViewModel", code: 2, userInfo: [NSLocalizedDescriptionKey: "Invalid date format"])
        }

        let maxDogs = arguments["max_dogs"] as? Int ?? 3
        let hasAvailability = bookingStore.hasAvailability(from: startDate, to: endDate, maxDogs: maxDogs)

        if hasAvailability {
            return "You have availability from \(startDateStr) to \(endDateStr)"
        } else {
            let bookings = bookingStore.getBookings(from: startDate, to: endDate)
            return "No availability from \(startDateStr) to \(endDateStr). You have \(bookings.count) booking(s) during this period."
        }
    }

    private func getBookingsFunction(arguments: [String: Any], bookingStore: BookingStore) throws -> String {
        guard let startDateStr = arguments["start_date"] as? String,
              let endDateStr = arguments["end_date"] as? String else {
            throw NSError(domain: "ChatViewModel", code: 1, userInfo: [NSLocalizedDescriptionKey: "Missing required parameters"])
        }

        let dateFormatter = ISO8601DateFormatter()
        dateFormatter.formatOptions = [.withFullDate, .withDashSeparatorInDate]

        guard let startDate = dateFormatter.date(from: startDateStr),
              let endDate = dateFormatter.date(from: endDateStr) else {
            throw NSError(domain: "ChatViewModel", code: 2, userInfo: [NSLocalizedDescriptionKey: "Invalid date format"])
        }

        let bookings = bookingStore.getBookings(from: startDate, to: endDate)

        if bookings.isEmpty {
            return "No bookings found from \(startDateStr) to \(endDateStr)"
        }

        let bookingDescriptions = bookings.map { booking in
            let start = dateFormatter.string(from: booking.startDate)
            let end = dateFormatter.string(from: booking.endDate)
            return "- \(booking.dogName) (owner: \(booking.ownerName)) from \(start) to \(end)"
        }.joined(separator: "\n")

        return "Found \(bookings.count) booking(s):\n\(bookingDescriptions)"
    }

    private func listAllBookingsFunction(bookingStore: BookingStore) -> String {
        let bookings = bookingStore.bookings.sorted { $0.startDate < $1.startDate }

        if bookings.isEmpty {
            return "No bookings found"
        }

        let dateFormatter = ISO8601DateFormatter()
        dateFormatter.formatOptions = [.withFullDate, .withDashSeparatorInDate]

        let bookingDescriptions = bookings.map { booking in
            let start = dateFormatter.string(from: booking.startDate)
            let end = dateFormatter.string(from: booking.endDate)
            var desc = "- \(booking.dogName) (owner: \(booking.ownerName)) from \(start) to \(end)"
            if !booking.notes.isEmpty {
                desc += " - Notes: \(booking.notes)"
            }
            return desc
        }.joined(separator: "\n")

        return "All bookings (\(bookings.count) total):\n\(bookingDescriptions)"
    }
}
