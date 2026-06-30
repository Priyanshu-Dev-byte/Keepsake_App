import Foundation
import SwiftData

@Model final class TimeCapsule {
    var id: UUID
    var name: String
    var milestoneTypeRaw: String
    var createdDate: Date
    var isSealed: Bool
    var accentColorHex: String
    var sealedDate: Date?
    var anniversaryDate: Date?
    var anniversaryMessage: String?
    var reunionDate: Date?
    var isReunion: Bool = false
    @Relationship(deleteRule: .cascade) var reminders: [CapsuleReminder] = []
    @Relationship(deleteRule: .cascade, inverse: \Memory.capsule) var memories: [Memory]
    init(name: String, milestoneTypeRaw: String, accentColorHex: String = "#A78BFA") {
        self.id = UUID(); self.name = name; self.milestoneTypeRaw = milestoneTypeRaw
        self.createdDate = .now; self.isSealed = false; self.accentColorHex = accentColorHex
        self.memories = []
    }
}

@Model final class Memory {
    var id: UUID
    var textNote: String
    var emotionRaw: String
    var createdDate: Date
    @Attribute(.externalStorage) var photosData: [Data] = []
    @Attribute(.externalStorage) var audioData: Data?
    var capsule: TimeCapsule?
    init(textNote: String, emotionRaw: String, photosData: [Data] = [], audioData: Data? = nil, capsule: TimeCapsule? = nil) {
        self.id = UUID(); self.textNote = textNote; self.emotionRaw = emotionRaw
        self.createdDate = .now; self.photosData = photosData; self.audioData = audioData
        self.capsule = capsule
    }
}

@Model final class CapsuleReminder {
    var id: UUID
    var title: String
    var reminderDate: Date
    var message: String
    var isDelivered: Bool
    @Relationship(inverse: \TimeCapsule.reminders) var capsule: TimeCapsule?
    init(title: String, reminderDate: Date, message: String = "") {
        self.id = UUID(); self.title = title; self.reminderDate = reminderDate
        self.message = message; self.isDelivered = false
    }
}

let schema = Schema([TimeCapsule.self, Memory.self, CapsuleReminder.self])
let localConfig = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true, cloudKitDatabase: .none)
do {
    let container = try ModelContainer(for: schema, configurations: [localConfig])
    print("Success")
} catch {
    print("Error: \(error)")
}
