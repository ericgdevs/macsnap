import XCTest
@testable import XcodeProject

final class GroupManagerTests: XCTestCase {
    var groupManager: GroupManager!
    let testDisplayId: DisplayId = 1
    
    override func setUp() {
        super.setUp()
        groupManager = GroupManager.shared
        // Note: GroupManager is a singleton, so tests may interact
        // In production, consider making it non-singleton for better testability
    }
    
    // MARK: - Group Ordering Tests
    
    func testLeftIntent_AddsToLeftmostSlot() {
        let windowId1: CGWindowID = 100
        let windowId2: CGWindowID = 200
        
        // Add first window with left intent
        let added1 = groupManager.proposeJoin(windowId: windowId1, displayId: testDisplayId, intent: .left)
        XCTAssertTrue(added1)
        
        // Add second window with left intent
        let added2 = groupManager.proposeJoin(windowId: windowId2, displayId: testDisplayId, intent: .left)
        XCTAssertTrue(added2)
        
        // Check order: newest left intent should be leftmost
        let group = groupManager.getGroup(for: testDisplayId)
        XCTAssertEqual(group?.windowIds.first, windowId2, "Left intent should place window at leftmost position")
    }
    
    func testRightIntent_AddsToRightmostSlot() {
        let windowId1: CGWindowID = 101
        let windowId2: CGWindowID = 201
        
        // Add first window with right intent
        let added1 = groupManager.proposeJoin(windowId: windowId1, displayId: testDisplayId, intent: .right)
        XCTAssertTrue(added1)
        
        // Add second window with right intent
        let added2 = groupManager.proposeJoin(windowId: windowId2, displayId: testDisplayId, intent: .right)
        XCTAssertTrue(added2)
        
        // Check order: newest right intent should be rightmost
        let group = groupManager.getGroup(for: testDisplayId)
        XCTAssertEqual(group?.windowIds.last, windowId2, "Right intent should place window at rightmost position")
    }
    
    // MARK: - Strict No-Op Tests
    
    func testStrictNoOp_FifthWindow() {
        let display2: DisplayId = 2
        
        // Add 4 windows
        _ = groupManager.proposeJoin(windowId: 1001, displayId: display2, intent: .left)
        _ = groupManager.proposeJoin(windowId: 1002, displayId: display2, intent: .left)
        _ = groupManager.proposeJoin(windowId: 1003, displayId: display2, intent: .left)
        _ = groupManager.proposeJoin(windowId: 1004, displayId: display2, intent: .left)
        
        let group = groupManager.getGroup(for: display2)
        XCTAssertEqual(group?.count, 4, "Group should have 4 windows")
        
        // Attempt to add 5th window - should be refused
        let added5th = groupManager.proposeJoin(windowId: 1005, displayId: display2, intent: .left)
        XCTAssertFalse(added5th, "5th window MUST be refused (strict no-op)")
        
        // Verify group unchanged
        let groupAfter = groupManager.getGroup(for: display2)
        XCTAssertEqual(groupAfter?.count, 4, "Group count must remain 4 after refused join")
        XCTAssertEqual(groupAfter?.windowIds, group?.windowIds, "Window IDs must be unchanged")
    }
    
    func testStrictNoOp_NoFramesChanged() {
        let display3: DisplayId = 3
        
        // Add 4 windows
        _ = groupManager.proposeJoin(windowId: 2001, displayId: display3, intent: .left)
        _ = groupManager.proposeJoin(windowId: 2002, displayId: display3, intent: .left)
        _ = groupManager.proposeJoin(windowId: 2003, displayId: display3, intent: .left)
        _ = groupManager.proposeJoin(windowId: 2004, displayId: display3, intent: .left)
        
        let groupBefore = groupManager.getGroup(for: display3)
        let windowIdsBefore = groupBefore?.windowIds ?? []
        
        // Attempt to add 5th window
        _ = groupManager.proposeJoin(windowId: 2005, displayId: display3, intent: .left)
        
        let groupAfter = groupManager.getGroup(for: display3)
        let windowIdsAfter = groupAfter?.windowIds ?? []
        
        // Verify strict no-op: no changes to existing windows
        XCTAssertEqual(windowIdsBefore, windowIdsAfter, "Strict no-op: existing window list must be unchanged")
    }
    
    // MARK: - Group Management Tests
    
    func testRemoveWindow() {
        let display4: DisplayId = 4
        let windowId: CGWindowID = 3001
        
        _ = groupManager.proposeJoin(windowId: windowId, displayId: display4, intent: .left)
        
        var group = groupManager.getGroup(for: display4)
        XCTAssertTrue(group?.contains(windowId) ?? false)
        
        groupManager.remove(windowId: windowId, fromDisplay: display4)
        
        group = groupManager.getGroup(for: display4)
        XCTAssertFalse(group?.contains(windowId) ?? false)
    }
    
    func testMaximizeRemovesFromGroup() {
        let display5: DisplayId = 5
        let windowId: CGWindowID = 4001
        
        // Setup: enable maximize-removes-from-group
        let settingsBackup = Settings.shared.maximizeRemovesFromGroup
        Settings.shared.maximizeRemovesFromGroup = true
        
        _ = groupManager.proposeJoin(windowId: windowId, displayId: display5, intent: .left)
        
        var group = groupManager.getGroup(for: display5)
        XCTAssertTrue(group?.contains(windowId) ?? false)
        
        groupManager.handleMaximize(windowId: windowId, displayId: display5)
        
        group = groupManager.getGroup(for: display5)
        XCTAssertNil(group, "Group should be removed when last window is removed")
        
        // Restore setting
        Settings.shared.maximizeRemovesFromGroup = settingsBackup
    }
    
    // MARK: - Multi-Display Tests
    
    func testIndependentDisplayGroups() {
        let display6: DisplayId = 6
        let display7: DisplayId = 7
        
        _ = groupManager.proposeJoin(windowId: 5001, displayId: display6, intent: .left)
        _ = groupManager.proposeJoin(windowId: 5002, displayId: display7, intent: .left)
        
        let group6 = groupManager.getGroup(for: display6)
        let group7 = groupManager.getGroup(for: display7)
        
        XCTAssertEqual(group6?.count, 1)
        XCTAssertEqual(group7?.count, 1)
        XCTAssertTrue(group6?.contains(5001) ?? false)
        XCTAssertTrue(group7?.contains(5002) ?? false)
    }
}
