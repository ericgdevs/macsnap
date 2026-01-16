import XCTest
@testable import XcodeProject

final class LayoutMathTests: XCTestCase {
    
    // MARK: - Column Splitting Tests
    
    func testSplitColumns_TwoEqual() {
        let rect = CGRect(x: 0, y: 0, width: 1000, height: 600)
        let columns = LayoutMath.splitColumns(rect: rect, count: 2)
        
        XCTAssertEqual(columns.count, 2)
        XCTAssertEqual(columns[0].width, 500)
        XCTAssertEqual(columns[1].width, 500)
        XCTAssertEqual(columns[0].origin.x, 0)
        XCTAssertEqual(columns[1].origin.x, 500)
    }
    
    func testSplitColumns_ThreeEqual() {
        let rect = CGRect(x: 0, y: 0, width: 1200, height: 600)
        let columns = LayoutMath.splitColumns(rect: rect, count: 3)
        
        XCTAssertEqual(columns.count, 3)
        XCTAssertEqual(columns[0].width, 400)
        XCTAssertEqual(columns[1].width, 400)
        XCTAssertEqual(columns[2].width, 400)
    }
    
    func testSplitColumns_WithRemainder() {
        // 1000 / 3 = 333.33 → 334, 333, 333 (remainder distributed to first column)
        let rect = CGRect(x: 0, y: 0, width: 1000, height: 600)
        let columns = LayoutMath.splitColumns(rect: rect, count: 3)
        
        XCTAssertEqual(columns.count, 3)
        XCTAssertEqual(columns[0].width, 334) // Gets remainder pixel
        XCTAssertEqual(columns[1].width, 333)
        XCTAssertEqual(columns[2].width, 333)
        
        // Verify total width
        let totalWidth = columns.reduce(0) { $0 + $1.width }
        XCTAssertEqual(totalWidth, 1000)
    }
    
    func testSplitColumns_ZeroCount() {
        let rect = CGRect(x: 0, y: 0, width: 1000, height: 600)
        let columns = LayoutMath.splitColumns(rect: rect, count: 0)
        XCTAssertTrue(columns.isEmpty)
    }
    
    // MARK: - Row Splitting Tests
    
    func testSplitRows_TwoEqual() {
        let rect = CGRect(x: 0, y: 0, width: 1000, height: 800)
        let rows = LayoutMath.splitRows(rect: rect, count: 2)
        
        XCTAssertEqual(rows.count, 2)
        XCTAssertEqual(rows[0].height, 400)
        XCTAssertEqual(rows[1].height, 400)
        XCTAssertEqual(rows[0].origin.y, 0)
        XCTAssertEqual(rows[1].origin.y, 400)
    }
    
    func testSplitRows_WithRemainder() {
        let rect = CGRect(x: 0, y: 0, width: 1000, height: 700)
        let rows = LayoutMath.splitRows(rect: rect, count: 2)
        
        XCTAssertEqual(rows.count, 2)
        XCTAssertEqual(rows[0].height, 350)
        XCTAssertEqual(rows[1].height, 350)
        
        let totalHeight = rows.reduce(0) { $0 + $1.height }
        XCTAssertEqual(totalHeight, 700)
    }
    
    // MARK: - Grid 2x2 Tests
    
    func testGrid2x2() {
        let rect = CGRect(x: 0, y: 0, width: 1000, height: 800)
        let grid = LayoutMath.grid2x2(rect: rect)
        
        XCTAssertEqual(grid.count, 4)
        
        // Check dimensions
        XCTAssertEqual(grid[0].width, 500) // Top-left
        XCTAssertEqual(grid[0].height, 400)
        XCTAssertEqual(grid[1].width, 500) // Top-right
        XCTAssertEqual(grid[2].width, 500) // Bottom-left
        XCTAssertEqual(grid[3].width, 500) // Bottom-right
    }
    
    // MARK: - Pixel Rounding Tests
    
    func testRoundToPixel() {
        let rect = CGRect(x: 10.4, y: 20.6, width: 100.3, height: 200.7)
        let rounded = LayoutMath.roundToPixel(rect)
        
        XCTAssertEqual(rounded.origin.x, 10)
        XCTAssertEqual(rounded.origin.y, 21)
        XCTAssertEqual(rounded.width, 100)
        XCTAssertEqual(rounded.height, 201)
    }
    
    // MARK: - Tiling Verification
    
    func testEnsureTiling_Horizontal() {
        let parent = CGRect(x: 0, y: 0, width: 1000, height: 600)
        let rects = [
            CGRect(x: 0, y: 0, width: 333, height: 600),
            CGRect(x: 333, y: 0, width: 333, height: 600),
            CGRect(x: 666, y: 0, width: 333, height: 600) // Missing 1px
        ]
        
        let adjusted = LayoutMath.ensureTiling(rects: rects, within: parent, axis: .horizontal)
        
        // Last rect should be extended to fill gap
        XCTAssertEqual(adjusted[2].width, 334)
        XCTAssertEqual(adjusted[2].origin.x + adjusted[2].width, parent.width)
    }
    
    // MARK: - Determinism Tests
    
    func testDeterminism_SameInputsSameOutputs() {
        let rect = CGRect(x: 0, y: 0, width: 1920, height: 1080)
        
        let columns1 = LayoutMath.splitColumns(rect: rect, count: 3)
        let columns2 = LayoutMath.splitColumns(rect: rect, count: 3)
        
        XCTAssertEqual(columns1, columns2)
        
        let grid1 = LayoutMath.grid2x2(rect: rect)
        let grid2 = LayoutMath.grid2x2(rect: rect)
        
        XCTAssertEqual(grid1, grid2)
    }
}
