import Foundation
import UserNotifications

@MainActor
final class NotificationManager {
    static let shared = NotificationManager()

    private init() {}

    func requestPermission() async {
        do {
            try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            print("Failed to request notification permission: \(error)")
        }
    }

    // MARK: - Anniversary Reminders

    func scheduleAnniversaryReminder(for capsule: TimeCapsule) {
        cancelAnniversaryReminder(for: capsule)

        guard let sealedDate = capsule.sealedDate else { return }

        let content = UNMutableNotificationContent()
        content.title = "A year ago today 🌌"

        // Build body with memory count and dominant emotion
        let memoryCount = capsule.memories.count
        let dominantEmotion = findDominantEmotion(in: capsule)
        let emotionEmoji = dominantEmotion?.emoji ?? "🌟"

        content.body = "You sealed your \(capsule.name) capsule. \(memoryCount) memories, \(emotionEmoji). Relive how it felt."
        content.sound = .default
        content.userInfo = ["capsuleID": capsule.id.uuidString]
        content.categoryIdentifier = "CAPSULE_ANNIVERSARY"

        // Schedule annually on the seal date at 9 AM
        var components = Calendar.current.dateComponents([.month, .day], from: sealedDate)
        components.hour = 9

        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)

        let request = UNNotificationRequest(
            identifier: "anniversary-\(capsule.id.uuidString)",
            content: content,
            trigger: trigger
        )

        Task {
            do {
                try await UNUserNotificationCenter.current().add(request)
            } catch {
                print("Error scheduling anniversary notification: \(error)")
            }
        }
    }

    func cancelAnniversaryReminder(for capsule: TimeCapsule) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [
                capsule.id.uuidString,
                "anniversary-\(capsule.id.uuidString)"
            ])
    }

    // MARK: - General Reminders

    func scheduleReminder(reminder: CapsuleReminder, capsule: TimeCapsule) {
        cancelReminder(reminder: reminder)

        guard reminder.reminderDate > .now else { return }

        let content = UNMutableNotificationContent()
        content.title = reminder.title
        content.body = reminder.message.trimmingCharacters(in: .whitespaces).isEmpty
            ? "You have a reminder for \(capsule.name)"
            : reminder.message
        content.sound = .default

        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: reminder.reminderDate
        )
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let request = UNNotificationRequest(
            identifier: "reminder-\(reminder.id.uuidString)",
            content: content,
            trigger: trigger
        )

        Task {
            do {
                try await UNUserNotificationCenter.current().add(request)
            } catch {
                print("Error scheduling general reminder: \(error)")
            }
        }
    }

    func cancelReminder(reminder: CapsuleReminder) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: ["reminder-\(reminder.id.uuidString)"])
    }

    func cancelAllReminders(for capsule: TimeCapsule) {
        let identifiers = capsule.reminders.map { "reminder-\($0.id.uuidString)" }
        if !identifiers.isEmpty {
            UNUserNotificationCenter.current()
                .removePendingNotificationRequests(withIdentifiers: identifiers)
        }
    }

    // MARK: - Reunion Reminders

    func scheduleReunionReminder(for capsule: TimeCapsule) {
        cancelReunionReminder(for: capsule)

        guard capsule.isReunion,
              let reunionDate = capsule.reunionDate
        else { return }

        let content = UNMutableNotificationContent()
        content.title = "🤝 MemoryCapsule — \(capsule.name)"
        content.body = "It's been a year since your reunion. Relive the moment."
        content.sound = .default
        content.userInfo = [
            "capsuleID": capsule.id.uuidString,
            "type": "reunion"
        ]

        var components = Calendar.current.dateComponents([.month, .day], from: reunionDate)
        components.hour = 9
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)

        let request = UNNotificationRequest(
            identifier: "reunion-\(capsule.id.uuidString)",
            content: content,
            trigger: trigger
        )

        Task {
            do {
                try await UNUserNotificationCenter.current().add(request)
            } catch {
                print("Error scheduling reunion notification: \(error)")
            }
        }
    }

    func cancelReunionReminder(for capsule: TimeCapsule) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(
                withIdentifiers: ["reunion-\(capsule.id.uuidString)"]
            )
    }

    // MARK: - Global Toggle

    func removeAllPendingNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }

    // MARK: - Helpers

    private func findDominantEmotion(in capsule: TimeCapsule) -> Emotion? {
        let emotions = capsule.memories.map { $0.emotion }
        guard !emotions.isEmpty else { return nil }

        var counts: [Emotion: Int] = [:]
        for emotion in emotions {
            counts[emotion, default: 0] += 1
        }

        return counts.max(by: { $0.value < $1.value })?.key
    }
}
