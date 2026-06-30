import Foundation

struct FeaturedMemorySelector {
    /// Selects a representative set of memories from a time capsule for use in a collage.
    /// Prioritizes memories with photos and distributes them across a variety of emotions.
    static func selectFeaturedMemories(from capsule: TimeCapsule, max maxCount: Int = 9) -> [Memory] {
        let allMemories = capsule.memories
        guard !allMemories.isEmpty else { return [] }
        
        // Split candidates based on photo availability
        let withPhotos = allMemories.filter { $0.hasPhoto }
        let withoutPhotos = allMemories.filter { !$0.hasPhoto }
        
        var selected: [Memory] = []
        
        // Distribute selections across emotions using round-robin
        func selectRoundRobin(from candidates: [Memory], remainingLimit: Int) -> [Memory] {
            guard remainingLimit > 0, !candidates.isEmpty else { return [] }
            
            // Group memories by emotion
            let groupedByEmotion = Dictionary(grouping: candidates) { $0.emotion }
            let sortedEmotions = groupedByEmotion.keys.sorted { $0.rawValue < $1.rawValue }
            
            // Sort queues within each emotion category by created date (newest first)
            var emotionQueues = sortedEmotions.map { emotion in
                groupedByEmotion[emotion]?.sorted { $0.createdDate > $1.createdDate } ?? []
            }
            
            var selection: [Memory] = []
            var stepIndex = 0
            
            while selection.count < remainingLimit {
                let allQueuesEmpty = emotionQueues.allSatisfy { $0.isEmpty }
                if allQueuesEmpty { break }
                
                let queueIndex = stepIndex % emotionQueues.count
                if !emotionQueues[queueIndex].isEmpty {
                    let memory = emotionQueues[queueIndex].removeFirst()
                    selection.append(memory)
                }
                stepIndex += 1
            }
            
            return selection
        }
        
        // 1. Select as many photo memories as possible up to maxCount
        let photoSelection = selectRoundRobin(from: withPhotos, remainingLimit: maxCount)
        selected.append(contentsOf: photoSelection)
        
        // 2. If we haven't reached the maxCount limit, fill in with text-only memories
        let remainingCount = maxCount - selected.count
        if remainingCount > 0 && !withoutPhotos.isEmpty {
            let textSelection = selectRoundRobin(from: withoutPhotos, remainingLimit: remainingCount)
            selected.append(contentsOf: textSelection)
        }
        
        // Sort final selection by date descending for logical layout ordering
        return selected.sorted { $0.createdDate > $1.createdDate }
    }
}
