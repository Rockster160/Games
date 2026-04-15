import EventKit
import Foundation

let store = EKEventStore()
let semaphore = DispatchSemaphore(value: 0)

store.requestFullAccessToEvents { granted, error in
    defer { semaphore.signal() }

    guard granted, error == nil else {
        let msg = error?.localizedDescription ?? "Access denied"
        fputs("Calendar access error: \(msg)\n", stderr)
        exit(1)
    }

    let excludedCalendars: Set<String> = [
        "Bills", "Birthdays", "Siri Suggestions",
        "Scheduled Reminders", "US Holidays", "Default", "Death",
    ]

    let now = Date()
    let calendar = Foundation.Calendar.current
    let startOfToday = calendar.startOfDay(for: now)
    let endDate = calendar.date(byAdding: .day, value: 10, to: startOfToday)!

    let predicate = store.predicateForEvents(withStart: startOfToday, end: endDate, calendars: nil)
    let events = store.events(matching: predicate)

    let dateFormatter = DateFormatter()
    dateFormatter.dateFormat = "MMM d, yyyy"

    let isoFormatter = ISO8601DateFormatter()
    isoFormatter.formatOptions = [.withInternetDateTime]

    let timeFormatter = DateFormatter()
    timeFormatter.dateFormat = "h:mm a"

    var grouped: [String: [[String: Any]]] = [:]

    for event in events {
        let calName = event.calendar.title
        if excludedCalendars.contains(calName) { continue }

        let dayKey = dateFormatter.string(from: event.startDate)

        var entry: [String: Any] = [
            "name": event.title ?? "",
            "calendar": calName,
            "uid": event.calendarItemIdentifier,
            "start_time": event.isAllDay ? "" : timeFormatter.string(from: event.startDate),
            "end_time": event.isAllDay ? "" : timeFormatter.string(from: event.endDate),
            "notes": event.notes ?? "",
            "location": event.location ?? "",
            "all_day": event.isAllDay,
            "start_date": isoFormatter.string(from: event.startDate),
        ]

        // Strip nil-like empty strings for cleaner output
        for (key, value) in entry {
            if let str = value as? String, str.isEmpty {
                entry[key] = NSNull()
            }
        }

        grouped[dayKey, default: []].append(entry)
    }

    // Sort events within each day by start_date
    for (key, events) in grouped {
        grouped[key] = events.sorted {
            let a = $0["start_date"] as? String ?? ""
            let b = $1["start_date"] as? String ?? ""
            return a < b
        }
    }

    do {
        let jsonData = try JSONSerialization.data(withJSONObject: grouped, options: [.prettyPrinted, .sortedKeys])
        if let jsonString = String(data: jsonData, encoding: .utf8) {
            print(jsonString)
        }
    } catch {
        fputs("JSON serialization error: \(error)\n", stderr)
        exit(1)
    }
}

semaphore.wait()
