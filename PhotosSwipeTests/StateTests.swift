import XCTest
@testable import PhotosSwipe

final class StateTests: XCTestCase {
    private func ids(_ list: [Decision]) -> [String] { list.map(\.id) }

    func testKeepAndTrashNeverBoth() {
        var s = SwipeState()
        s.keep("a")
        s.trash("a")
        XCTAssertEqual(ids(s.kept), [])
        XCTAssertEqual(ids(s.pending), ["a"])
        s.keep("a")
        XCTAssertEqual(ids(s.kept), ["a"])
        XCTAssertEqual(ids(s.pending), [])
    }

    func testUndo() {
        var s = SwipeState()
        s.keep("a")
        s.trash("b")
        XCTAssertEqual(s.undo(), "b")
        XCTAssertEqual(s.undo(), "a")
        XCTAssertNil(s.undo())
        XCTAssertTrue(s.decided.isEmpty)
    }

    func testTakeBackAndMoveToPending() {
        var s = SwipeState()
        s.keep("a")
        s.moveToPending("a")
        XCTAssertEqual(ids(s.pending), ["a"])
        XCTAssertNil(s.undo(), "действие из списка не отменяется кнопкой свайпов")
        s.takeBack("a")
        XCTAssertTrue(s.decided.isEmpty)
    }

    func testDelete() {
        var s = SwipeState()
        s.trash("a")
        s.trash("hidden")
        let before = s
        s.finishDelete(["a"], success: false)
        XCTAssertEqual(s, before)
        s.finishDelete(["a"], success: true)
        XCTAssertEqual(ids(s.pending), ["hidden"], "невидимое при ограниченном доступе не стирается")
        XCTAssertEqual(s.history, ["hidden"])
    }

    private func temporaryFile() -> StateFile {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        addTeardownBlock { try? FileManager.default.removeItem(at: dir) }
        return StateFile(url: dir.appendingPathComponent("state.json"))
    }

    func testSaveLoad() throws {
        let file = temporaryFile()
        XCTAssertTrue(file.load().writable)
        var s = SwipeState()
        s.keep("a", at: Date(timeIntervalSince1970: 1))
        s.trash("b", at: Date(timeIntervalSince1970: 2))
        try file.save(s)
        let loaded = file.load()
        XCTAssertNil(loaded.problem)
        XCTAssertEqual(loaded.state.kept, s.kept)
        XCTAssertEqual(loaded.state.pending, s.pending)
    }

    func testCorruptFileMovedAside() throws {
        let file = temporaryFile()
        try file.save(SwipeState())
        try Data("мусор".utf8).write(to: file.url)
        let loaded = file.load()
        XCTAssertNotNil(loaded.problem)
        XCTAssertTrue(loaded.writable)
        let names = try FileManager.default.contentsOfDirectory(atPath: file.url.deletingLastPathComponent().path)
        XCTAssertEqual(names.count, 1)
        XCTAssertTrue(names[0].hasPrefix("state.broken-"))
    }

    func testUnreadableFileNotOverwritable() throws {
        let file = temporaryFile()
        // каталог вместо файла: прочитать нельзя
        try FileManager.default.createDirectory(at: file.url, withIntermediateDirectories: true)
        XCTAssertFalse(file.load().writable)
    }

    func testMergeQueue() {
        let q = mergeQueue([], undecided: ["a", "b", "c"])
        XCTAssertEqual(q.sorted(), ["a", "b", "c"])
        let next = mergeQueue(q, undecided: q + ["d"])
        XCTAssertEqual(Array(next.prefix(2)), Array(q.prefix(2)))
        XCTAssertEqual(next.sorted(), ["a", "b", "c", "d"])
        XCTAssertEqual(mergeQueue(q, undecided: [q[2]]), [q[2]])
    }

    func testSwipeThreshold() {
        XCTAssertNil(decide(dx: 100, dy: 0, vx: 0, width: 400))
        XCTAssertEqual(decide(dx: 111, dy: 0, vx: 0, width: 400), .right)
        XCTAssertEqual(decide(dx: -111, dy: 0, vx: 0, width: 400), .left)
        XCTAssertEqual(decide(dx: 57, dy: 0, vx: 0, width: 200), .right)
        XCTAssertEqual(decide(dx: -41, dy: 0, vx: -0.6, width: 400), .left)
        XCTAssertNil(decide(dx: -41, dy: 0, vx: 0.6, width: 400), "рывок в обратную сторону")
        XCTAssertNil(decide(dx: 39, dy: 0, vx: 2, width: 400))
        XCTAssertNil(decide(dx: 120, dy: 130, vx: 0, width: 400), "вертикальный жест")
    }
}
