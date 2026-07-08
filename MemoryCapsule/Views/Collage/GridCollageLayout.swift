import SwiftUI

struct GridCollageLayout: Layout {
    var spacing: CGFloat = 8.0
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let count = subviews.count
        guard count > 0 else { return }
        
        let width = bounds.width
        let height = bounds.height
        let x = bounds.minX
        let y = bounds.minY
        
        if count == 3 {
            // Mosaic: 1 Large Focal on Left, 2 Smaller Stacked on Right
            let leftWidth = (width - spacing) * 0.62
            let rightWidth = (width - spacing) * 0.38
            let cellHeight = (height - spacing) / 2.0
            
            // Focal Image
            subviews[0].place(
                at: CGPoint(x: x, y: y),
                proposal: ProposedViewSize(width: leftWidth, height: height)
            )
            
            // Top Right
            subviews[1].place(
                at: CGPoint(x: x + leftWidth + spacing, y: y),
                proposal: ProposedViewSize(width: rightWidth, height: cellHeight)
            )
            
            // Bottom Right
            subviews[2].place(
                at: CGPoint(x: x + leftWidth + spacing, y: y + cellHeight + spacing),
                proposal: ProposedViewSize(width: rightWidth, height: cellHeight)
            )
        } else if count == 6 {
            // Mosaic: 1 Large Focal (2x2 span), 2 Stacked on Right, 3 Across Bottom
            let cellWidth = (width - 2 * spacing) / 3.0
            let cellHeight = (height - 2 * spacing) / 3.0
            
            // Large Focal (Item 0)
            subviews[0].place(
                at: CGPoint(x: x, y: y),
                proposal: ProposedViewSize(width: cellWidth * 2 + spacing, height: cellHeight * 2 + spacing)
            )
            
            // Top Right (Item 1)
            subviews[1].place(
                at: CGPoint(x: x + cellWidth * 2 + 2 * spacing, y: y),
                proposal: ProposedViewSize(width: cellWidth, height: cellHeight)
            )
            
            // Middle Right (Item 2)
            subviews[2].place(
                at: CGPoint(x: x + cellWidth * 2 + 2 * spacing, y: y + cellHeight + spacing),
                proposal: ProposedViewSize(width: cellWidth, height: cellHeight)
            )
            
            // Bottom Row (Items 3, 4, 5)
            for i in 0..<3 {
                subviews[3 + i].place(
                    at: CGPoint(
                        x: x + CGFloat(i) * (cellWidth + spacing),
                        y: y + cellHeight * 2 + 2 * spacing
                    ),
                    proposal: ProposedViewSize(width: cellWidth, height: cellHeight)
                )
            }
        } else {
            // Standard grid mapping (handles 1, 2, 4, 5, 7, 8, 9 items)
            let cols: Int
            let rows: Int
            
            if count <= 2 {
                cols = count
                rows = 1
            } else if count <= 4 {
                cols = 2
                rows = 2
            } else {
                cols = 3
                rows = (count + 2) / 3
            }
            
            let cellWidth = (width - CGFloat(cols - 1) * spacing) / CGFloat(cols)
            let cellHeight = (height - CGFloat(rows - 1) * spacing) / CGFloat(rows)
            
            for i in 0..<count {
                let col = i % cols
                let row = i / cols
                
                let cellX = x + CGFloat(col) * (cellWidth + spacing)
                let cellY = y + CGFloat(row) * (cellHeight + spacing)
                
                subviews[i].place(
                    at: CGPoint(x: cellX, y: cellY),
                    proposal: ProposedViewSize(width: cellWidth, height: cellHeight)
                )
            }
        }
    }
}
