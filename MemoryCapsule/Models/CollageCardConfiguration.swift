import Foundation
import SwiftUI

/// Supported collage visual templates
enum CollageCardTemplate: String, Codable, CaseIterable, Identifiable, Sendable {
    case constellation
    case grid
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .constellation: "Constellation"
        case .grid: "Mosaic Grid"
        }
    }
}

/// Supported export sizes and aspect ratios
enum CollageCardSize: String, Codable, CaseIterable, Identifiable, Sendable {
    case instagramStory
    case squarePost
    case cameraRoll
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .instagramStory: "Story (9:16)"
        case .squarePost: "Square (1:1)"
        case .cameraRoll: "Portrait (4:5)"
        }
    }
    
    var aspectRatio: CGFloat {
        switch self {
        case .instagramStory: 9.0 / 16.0
        case .squarePost: 1.0
        case .cameraRoll: 4.0 / 5.0
        }
    }
    
    /// Target dimension when rendering for export
    var targetWidth: CGFloat {
        return 1080.0
    }
    
    var targetHeight: CGFloat {
        return targetWidth / aspectRatio
    }
}

/// Configuration settings for generating a Memory Collage Card
struct CollageCardConfiguration {
    let capsule: TimeCapsule
    var selectedMemoryIDs: [UUID]
    var template: CollageCardTemplate
    var size: CollageCardSize
    var customCaption: String?
    
    init(
        capsule: TimeCapsule,
        selectedMemoryIDs: [UUID] = [],
        template: CollageCardTemplate = .constellation,
        size: CollageCardSize = .squarePost,
        customCaption: String? = nil
    ) {
        self.capsule = capsule
        self.selectedMemoryIDs = selectedMemoryIDs
        self.template = template
        self.size = size
        self.customCaption = customCaption
    }
}
