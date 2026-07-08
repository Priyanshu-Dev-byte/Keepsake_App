import Foundation
import SwiftUI
import UniformTypeIdentifiers

struct CapsuleTransferPayload: Codable {
    let name: String
    let milestoneTypeRaw: String
    let accentColorHex: String
    let anniversaryMessage: String?
    let isReunion: Bool
    let reunionDate: Date?
    let memories: [MemoryTransferPayload]
    
    var version: Int = 1
}

struct MemoryTransferPayload: Codable {
    let textNote: String
    let emotionRaw: String
    let createdDate: Date
    let photosData: [Data]
    let audioData: Data?
}

struct MemoryCapsuleDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    
    var data: Data
    
    init(data: Data) {
        self.data = data
    }
    
    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else {
            throw CocoaError(.fileReadCorruptFile)
        }
        self.data = data
    }
    
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}
