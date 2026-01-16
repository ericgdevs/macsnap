import Foundation
import CoreGraphics

/// Pure layout math helpers
enum LayoutMath {
    
    // MARK: - Splitting Functions
    
    /// Split a rect into N equal columns
    static func splitColumns(rect: CGRect, count: Int) -> [CGRect] {
        guard count > 0 else { return [] }
        
        let totalWidth = rect.width
        let baseWidth = floor(totalWidth / CGFloat(count))
        let remainder = Int(totalWidth) - (Int(baseWidth) * count)
        
        var columns: [CGRect] = []
        var currentX = rect.origin.x
        
        for i in 0..<count {
            // Distribute remainder pixels to first N columns
            let width = baseWidth + (i < remainder ? 1 : 0)
            
            let column = CGRect(
                x: currentX,
                y: rect.origin.y,
                width: width,
                height: rect.height
            )
            
            columns.append(column)
            currentX += width
        }
        
        return columns
    }
    
    /// Split a rect into N equal rows
    static func splitRows(rect: CGRect, count: Int) -> [CGRect] {
        guard count > 0 else { return [] }
        
        let totalHeight = rect.height
        let baseHeight = floor(totalHeight / CGFloat(count))
        let remainder = Int(totalHeight) - (Int(baseHeight) * count)
        
        var rows: [CGRect] = []
        var currentY = rect.origin.y
        
        for i in 0..<count {
            // Distribute remainder pixels to first N rows
            let height = baseHeight + (i < remainder ? 1 : 0)
            
            let row = CGRect(
                x: rect.origin.x,
                y: currentY,
                width: rect.width,
                height: height
            )
            
            rows.append(row)
            currentY += height
        }
        
        return rows
    }
    
    /// Create a 2x2 grid of equal rectangles
    static func grid2x2(rect: CGRect) -> [CGRect] {
        let rows = splitRows(rect: rect, count: 2)
        
        var grid: [CGRect] = []
        for row in rows {
            let cols = splitColumns(rect: row, count: 2)
            grid.append(contentsOf: cols)
        }
        
        return grid
    }
    
    // MARK: - Pixel Rounding
    
    /// Round rect to integer pixel boundaries
    static func roundToPixel(_ rect: CGRect) -> CGRect {
        return CGRect(
            x: round(rect.origin.x),
            y: round(rect.origin.y),
            width: round(rect.width),
            height: round(rect.height)
        )
    }
    
    /// Ensure rects fully tile the parent rect (adjust last rect to fill any gap)
    static func ensureTiling(rects: [CGRect], within parent: CGRect, axis: Axis) -> [CGRect] {
        guard var last = rects.last, rects.count > 0 else { return rects }
        
        var adjusted = rects
        
        switch axis {
        case .horizontal:
            // Extend last rect to right edge
            let expectedRight = parent.origin.x + parent.width
            let currentRight = last.origin.x + last.width
            if currentRight < expectedRight {
                last.size.width += (expectedRight - currentRight)
                adjusted[adjusted.count - 1] = last
            }
            
        case .vertical:
            // Extend last rect to bottom edge
            let expectedBottom = parent.origin.y + parent.height
            let currentBottom = last.origin.y + last.height
            if currentBottom < expectedBottom {
                last.size.height += (expectedBottom - currentBottom)
                adjusted[adjusted.count - 1] = last
            }
        }
        
        return adjusted
    }
    
    enum Axis {
        case horizontal
        case vertical
    }
}
