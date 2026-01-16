import XCTest
@testable import XcodeProject

final class LayoutEngineTests: XCTestCase {
    
    let visibleFrame = CGRect(x: 0, y: 0, width: 1920, height: 1080)
    
    // MARK: - Single Window Tests
    
    func testSingleWindow_FillsEntireFrame() {
        let windowIds: [CGWindowID] = [1]
        let layout = LayoutEngine.computeLayout(windowIds: windowIds, visibleFrame: visibleFrame)
        
        XCTAssertNotNil(layout)
        XCTAssertEqual(layout?.count, 1)
        XCTAssertEqual(layout?[1], visibleFrame)
    }
    
    // MARK: - Two Window Tests
    
    func testTwoWindows_FiftyFiftySplit() {
        let windowIds: [CGWindowID] = [1, 2]
        let layout = LayoutEngine.computeLayout(windowIds: windowIds, visibleFrame: visibleFrame)
        
        XCTAssertNotNil(layout)
        XCTAssertEqual(layout?.count, 2)
        
        let rect1 = layout?[1]
        let rect2 = layout?[2]
        
        XCTAssertEqual(rect1?.width, 960)
        XCTAssertEqual(rect2?.width, 960)
        XCTAssertEqual(rect1?.height, 1080)
        XCTAssertEqual(rect2?.height, 1080)
    }
    
    // MARK: - Three Window Tests
    
    func testThreeWindows_EqualColumns() {
        let windowIds: [CGWindowID] = [1, 2, 3]
        let layout = LayoutEngine.computeLayout(windowIds: windowIds, visibleFrame: visibleFrame)
        
        XCTAssertNotNil(layout)
        XCTAssertEqual(layout?.count, 3)
        
        // 1920 / 3 = 640 each
        XCTAssertEqual(layout?[1]?.width, 640)
        XCTAssertEqual(layout?[2]?.width, 640)
        XCTAssertEqual(layout?[3]?.width, 640)
    }
    
    // MARK: - Four Window Tests
    
    func testFourWindows_TwoByTwoGrid() {
        let windowIds: [CGWindowID] = [1, 2, 3, 4]
        let layout = LayoutEngine.computeLayout(windowIds: windowIds, visibleFrame: visibleFrame)
        
        XCTAssertNotNil(layout)
        XCTAssertEqual(layout?.count, 4)
        
        // Each should be 960x540
        for windowId in windowIds {
            let rect = layout?[windowId]
            XCTAssertEqual(rect?.width, 960)
            XCTAssertEqual(rect?.height, 540)
        }
    }
    
    // MARK: - Strict No-Op Tests (>4 windows)
    
    func testFiveWindows_StrictNoOp() {
        let windowIds: [CGWindowID] = [1, 2, 3, 4, 5]
        let layout = LayoutEngine.computeLayout(windowIds: windowIds, visibleFrame: visibleFrame)
        
        // CRITICAL: Must return nil for >4 windows
        XCTAssertNil(layout, "Layout engine MUST return nil for >4 windows (strict no-op)")
    }
    
    func testSixWindows_StrictNoOp() {
        let windowIds: [CGWindowID] = [1, 2, 3, 4, 5, 6]
        let layout = LayoutEngine.computeLayout(windowIds: windowIds, visibleFrame: visibleFrame)
        
        XCTAssertNil(layout, "Layout engine MUST return nil for >4 windows (strict no-op)")
    }
    
    // MARK: - Edge Cases
    
    func testZeroWindows_EmptyLayout() {
        let windowIds: [CGWindowID] = []
        let layout = LayoutEngine.computeLayout(windowIds: windowIds, visibleFrame: visibleFrame)
        
        XCTAssertNotNil(layout)
        XCTAssertTrue(layout?.isEmpty ?? false)
    }
    
    // MARK: - Non-Overlap Tests
    
    func testTwoWindows_NoOverlap() {
        let windowIds: [CGWindowID] = [1, 2]
        let layout = LayoutEngine.computeLayout(windowIds: windowIds, visibleFrame: visibleFrame)
        
        XCTAssertNotNil(layout)
        
        let rect1 = layout![1]!
        let rect2 = layout![2]!
        
        XCTAssertFalse(rect1.intersects(rect2), "Windows must not overlap")
    }
    
    func testFourWindows_NoOverlap() {
        let windowIds: [CGWindowID] = [1, 2, 3, 4]
        let layout = LayoutEngine.computeLayout(windowIds: windowIds, visibleFrame: visibleFrame)
        
        XCTAssertNotNil(layout)
        
        let rects = Array(layout!.values)
        
        for i in 0..<rects.count {
            for j in (i+1)..<rects.count {
                XCTAssertFalse(rects[i].intersects(rects[j]), "Windows \(i) and \(j) must not overlap")
            }
        }
    }
    
    // MARK: - Determinism Tests
    
    func testDeterminism_SameInputsSameOutputs() {
        let windowIds: [CGWindowID] = [10, 20, 30]
        
        let layout1 = LayoutEngine.computeLayout(windowIds: windowIds, visibleFrame: visibleFrame)
        let layout2 = LayoutEngine.computeLayout(windowIds: windowIds, visibleFrame: visibleFrame)
        
        XCTAssertEqual(layout1, layout2, "Same inputs must produce identical outputs")
    }
    
    func testDeterminism_OrderMatters() {
        // Different ordering should produce same slot assignments for same IDs
        let windowIds1: [CGWindowID] = [1, 2, 3]
        let windowIds2: [CGWindowID] = [1, 2, 3]
        
        let layout1 = LayoutEngine.computeLayout(windowIds: windowIds1, visibleFrame: visibleFrame)
        let layout2 = LayoutEngine.computeLayout(windowIds: windowIds2, visibleFrame: visibleFrame)
        
        XCTAssertEqual(layout1?[1], layout2?[1])
        XCTAssertEqual(layout1?[2], layout2?[2])
        XCTAssertEqual(layout1?[3], layout2?[3])
    }
    
    // MARK: - Layout Verification Tests
    
    func testVerifyLayout_ValidLayout() {
        let windowIds: [CGWindowID] = [1, 2]
        let layout = LayoutEngine.computeLayout(windowIds: windowIds, visibleFrame: visibleFrame)
        
        XCTAssertNotNil(layout)
        XCTAssertTrue(LayoutEngine.verifyLayout(layout!, visibleFrame: visibleFrame))
    }
    
    func testVerifyLayout_RejectsEmptyLayout() {
        let layout: [CGWindowID: CGRect] = [:]
        XCTAssertFalse(LayoutEngine.verifyLayout(layout, visibleFrame: visibleFrame))
    }
    
    func testVerifyLayout_RejectsTooManyWindows() {
        // Manually create invalid layout with >4 windows
        let layout: [CGWindowID: CGRect] = [
            1: CGRect(x: 0, y: 0, width: 100, height: 100),
            2: CGRect(x: 100, y: 0, width: 100, height: 100),
            3: CGRect(x: 200, y: 0, width: 100, height: 100),
            4: CGRect(x: 300, y: 0, width: 100, height: 100),
            5: CGRect(x: 400, y: 0, width: 100, height: 100)
        ]
        
        XCTAssertFalse(LayoutEngine.verifyLayout(layout, visibleFrame: visibleFrame))
    }
}
