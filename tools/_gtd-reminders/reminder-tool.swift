#!/usr/bin/env swift
// EventKit operations that remindctl 0.1.1 cannot do. Invoked by lib/gtd/reminders/cli.rb.
// Mutating subcommands print nothing on success (exit status only); show-recurrence prints the rule(s) or "none".
//
// Usage:
//   reminder-tool.swift set-date-only-due <id-prefix> <YYYY-MM-DD>
//   reminder-tool.swift set-recurrence   <id-prefix> <RRULE>   e.g. FREQ=WEEKLY;INTERVAL=2;BYDAY=MO,WE
//   reminder-tool.swift clear-recurrence <id-prefix>
//   reminder-tool.swift show-recurrence  <id-prefix>
//
// Supported RRULE keys: FREQ (DAILY|WEEKLY|MONTHLY|YEARLY), INTERVAL, BYDAY (SU..SA), BYMONTHDAY, UNTIL (YYYY-MM-DD), COUNT.
import EventKit
import Foundation

let usage = """
Usage:
  reminder-tool.swift set-date-only-due <id-prefix> <YYYY-MM-DD>
  reminder-tool.swift set-recurrence <id-prefix> <RRULE>
  reminder-tool.swift clear-recurrence <id-prefix>
  reminder-tool.swift show-recurrence <id-prefix>
"""

func fail(_ message: String) -> Never {
    fputs(message + "\n", stderr)
    exit(1)
}

let dateFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.timeZone = TimeZone.current
    formatter.dateFormat = "yyyy-MM-dd"
    return formatter
}()

let weekdayCodes: [(String, EKWeekday)] = [
    ("SU", .sunday), ("MO", .monday), ("TU", .tuesday), ("WE", .wednesday),
    ("TH", .thursday), ("FR", .friday), ("SA", .saturday),
]

func parseRRule(_ rule: String) -> EKRecurrenceRule {
    var frequency: EKRecurrenceFrequency?
    var interval = 1
    var daysOfTheWeek: [EKRecurrenceDayOfWeek] = []
    var daysOfTheMonth: [NSNumber] = []
    var end: EKRecurrenceEnd?

    for part in rule.uppercased().split(separator: ";") {
        let pair = part.split(separator: "=", maxSplits: 1).map(String.init)
        guard pair.count == 2 else { fail("Malformed RRULE part: \(part)") }
        let (key, value) = (pair[0], pair[1])
        switch key {
        case "FREQ":
            switch value {
            case "DAILY": frequency = .daily
            case "WEEKLY": frequency = .weekly
            case "MONTHLY": frequency = .monthly
            case "YEARLY": frequency = .yearly
            default: fail("Unsupported FREQ: \(value)")
            }
        case "INTERVAL":
            guard let n = Int(value), n >= 1 else { fail("INTERVAL must be a positive integer: \(value)") }
            interval = n
        case "BYDAY":
            for code in value.split(separator: ",") {
                guard let match = weekdayCodes.first(where: { $0.0 == code }) else { fail("Unsupported BYDAY value: \(code)") }
                daysOfTheWeek.append(EKRecurrenceDayOfWeek(match.1))
            }
        case "BYMONTHDAY":
            for day in value.split(separator: ",") {
                guard let n = Int(day), (1...31).contains(n) else { fail("BYMONTHDAY must be 1-31: \(day)") }
                daysOfTheMonth.append(NSNumber(value: n))
            }
        case "UNTIL":
            guard let day = dateFormatter.date(from: value) else { fail("UNTIL must be YYYY-MM-DD: \(value)") }
            let endOfDay = Calendar.current.date(byAdding: DateComponents(day: 1, second: -1), to: day)!
            end = EKRecurrenceEnd(end: endOfDay)
        case "COUNT":
            guard let n = Int(value), n >= 1 else { fail("COUNT must be a positive integer: \(value)") }
            end = EKRecurrenceEnd(occurrenceCount: n)
        default:
            fail("Unsupported RRULE key: \(key)")
        }
    }

    guard let frequency else { fail("RRULE requires FREQ") }
    return EKRecurrenceRule(
        recurrenceWith: frequency,
        interval: interval,
        daysOfTheWeek: daysOfTheWeek.isEmpty ? nil : daysOfTheWeek,
        daysOfTheMonth: daysOfTheMonth.isEmpty ? nil : daysOfTheMonth,
        monthsOfTheYear: nil,
        weeksOfTheYear: nil,
        daysOfTheYear: nil,
        setPositions: nil,
        end: end
    )
}

func describe(_ rule: EKRecurrenceRule) -> String {
    var parts: [String] = []
    switch rule.frequency {
    case .daily: parts.append("FREQ=DAILY")
    case .weekly: parts.append("FREQ=WEEKLY")
    case .monthly: parts.append("FREQ=MONTHLY")
    case .yearly: parts.append("FREQ=YEARLY")
    @unknown default: parts.append("FREQ=UNKNOWN")
    }
    if rule.interval > 1 { parts.append("INTERVAL=\(rule.interval)") }
    if let days = rule.daysOfTheWeek, !days.isEmpty {
        let codes = days.compactMap { day in weekdayCodes.first(where: { $0.1 == day.dayOfTheWeek })?.0 }
        parts.append("BYDAY=" + codes.joined(separator: ","))
    }
    if let monthDays = rule.daysOfTheMonth, !monthDays.isEmpty {
        parts.append("BYMONTHDAY=" + monthDays.map { "\($0)" }.joined(separator: ","))
    }
    if let end = rule.recurrenceEnd {
        if let endDate = end.endDate {
            parts.append("UNTIL=" + dateFormatter.string(from: endDate))
        } else if end.occurrenceCount > 0 {
            parts.append("COUNT=\(end.occurrenceCount)")
        }
    }
    return parts.joined(separator: ";")
}

let arguments = CommandLine.arguments
guard arguments.count >= 3 else { fail(usage) }
let command = arguments[1]
let idPrefix = arguments[2].uppercased()

let store = EKEventStore()
let accessSemaphore = DispatchSemaphore(value: 0)
var accessGranted = false
var accessError: Error?

store.requestFullAccessToReminders { granted, error in
    accessGranted = granted
    accessError = error
    accessSemaphore.signal()
}
accessSemaphore.wait()

if let accessError { fail("Reminders access error: \(accessError)") }
if !accessGranted { fail("Reminders access denied") }

// Search all reminders: calendarItem(withIdentifier:) does not see items just created by another process.
func fetchReminder(prefix: String) -> EKReminder? {
    let predicate = store.predicateForReminders(in: store.calendars(for: .reminder))
    var matches: [EKReminder] = []
    let fetchSemaphore = DispatchSemaphore(value: 0)
    store.fetchReminders(matching: predicate) { reminders in
        matches = (reminders ?? []).filter { $0.calendarItemIdentifier.uppercased().hasPrefix(prefix) }
        fetchSemaphore.signal()
    }
    fetchSemaphore.wait()
    if matches.count > 1 { fail("Ambiguous reminder ID prefix \(prefix): matches \(matches.count) reminders") }
    return matches.first
}

var reminder: EKReminder?
for _ in 0..<10 {
    if let found = fetchReminder(prefix: idPrefix) {
        reminder = found
        break
    }
    Thread.sleep(forTimeInterval: 0.2)
}
guard let reminder else { fail("Reminder not found: \(idPrefix)") }

func save() {
    do {
        try store.save(reminder, commit: true)
    } catch {
        fail("Failed to save: \(error)")
    }
}

switch command {
case "set-date-only-due":
    guard arguments.count >= 4 else { fail(usage) }
    guard let dueDate = dateFormatter.date(from: arguments[3]) else { fail("Invalid due date format: \(arguments[3])") }
    // Year/month/day only, no hour/minute: an all-day reminder.
    var components = Calendar.current.dateComponents([.year, .month, .day], from: dueDate)
    components.timeZone = Calendar.current.timeZone
    reminder.dueDateComponents = components
    save()
case "set-recurrence":
    guard arguments.count >= 4 else { fail(usage) }
    guard reminder.dueDateComponents != nil else { fail("Reminder has no due date; set one before adding a recurrence rule") }
    reminder.recurrenceRules = [parseRRule(arguments[3])]
    save()
case "clear-recurrence":
    reminder.recurrenceRules = nil
    save()
case "show-recurrence":
    let rules = reminder.recurrenceRules ?? []
    print(rules.isEmpty ? "none" : rules.map(describe).joined(separator: "\n"))
default:
    fail(usage)
}
