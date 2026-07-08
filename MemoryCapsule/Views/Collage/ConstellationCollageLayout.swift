import SwiftUI

/// Predefined edges for a constellation layout of up to 9 nodes
struct ConstellationConnection: Hashable, Sendable {
    let fromIndex: Int
    let toIndex: Int
}

struct ConstellationCollageLayout: Layout {
    static func nodePositions(in bounds: CGRect, count: Int) -> [CGPoint] {
        guard count > 0 else { return [] }
        
        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        let radiusX = bounds.width * 0.35
        let radiusY = bounds.height * 0.35
        
        var positions: [CGPoint] = []
        
        for i in 0..<count {
            if i == 0 {
                // The central star is placed slightly off-center for a natural constellation look
                positions.append(CGPoint(
                    x: center.x - bounds.width * 0.04,
                    y: center.y - bounds.height * 0.04
                ))
            } else {
                // Staggered rings using golden angle spiral layout
                let angle = Double(i) * 2.39996 + Double(i) * 0.1 // Golden angle rotation
                let fraction = 0.25 + 0.65 * sqrt(Double(i) / Double(count))
                let xOffset = cos(angle) * radiusX * fraction
                let yOffset = sin(angle) * radiusY * fraction
                positions.append(CGPoint(
                    x: center.x + CGFloat(xOffset),
                    y: center.y + CGFloat(yOffset)
                ))
            }
        }
        return positions
    }
    
    /// Returns the connection lines (edges) to draw based on node count
    static func connections(for count: Int) -> [ConstellationConnection] {
        guard count > 1 else { return [] }
        var list: [ConstellationConnection] = []
        
        // 1. Primary chain connecting sequential nodes
        for i in 1..<count {
            list.append(ConstellationConnection(fromIndex: i - 1, toIndex: i))
        }
        
        // 2. Secondary branches to form constellation cycles/loops
        if count >= 3 {
            list.append(ConstellationConnection(fromIndex: 0, toIndex: 2))
        }
        if count >= 5 {
            list.append(ConstellationConnection(fromIndex: 1, toIndex: 4))
        }
        if count >= 7 {
            list.append(ConstellationConnection(fromIndex: 2, toIndex: 6))
            list.append(ConstellationConnection(fromIndex: 3, toIndex: 5))
        }
        if count >= 9 {
            list.append(ConstellationConnection(fromIndex: 4, toIndex: 8))
            list.append(ConstellationConnection(fromIndex: 5, toIndex: 7))
        }
        
        return list
    }
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let count = subviews.count
        guard count > 0 else { return }
        
        let positions = Self.nodePositions(in: bounds, count: count)
        
        for i in 0..<count {
            let subview = subviews[i]
            let position = positions[i]
            let subviewSize = subview.sizeThatFits(proposal)
            
            subview.place(
                at: CGPoint(
                    x: position.x - subviewSize.width / 2,
                    y: position.y - subviewSize.height / 2
                ),
                proposal: ProposedViewSize(subviewSize)
            )
        }
    }
}
