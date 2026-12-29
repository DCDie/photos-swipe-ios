// Решения пользователя и правила свайпа. Без Photos и UI — покрыто тестами.
import Foundation

struct Decision: Codable, Equatable {
    let id: String
    let date: Date
}

struct SwipeState: Codable, Equatable {
    /// Оба списка — от старых решений к новым; один id не бывает в обоих.
    private(set) var kept: [Decision] = []
    private(set) var pending: [Decision] = []
    /// Свайпы этого запуска для отмены; на диск не пишется.
    private(set) var history: [String] = []

    private enum CodingKeys: String, CodingKey { case kept, pending }

    var decided: Set<String> { Set((kept + pending).map(\.id)) }

    mutating func keep(_ id: String, at date: Date = .now) {
        takeBack(id)
        kept.append(Decision(id: id, date: date))
        history.append(id)
    }

    mutating func trash(_ id: String, at date: Date = .now) {
        takeBack(id)
        pending.append(Decision(id: id, date: date))
        history.append(id)
    }

    /// Из «Оставленных» в «К удалению».
    mutating func moveToPending(_ id: String, at date: Date = .now) {
        takeBack(id)
        pending.append(Decision(id: id, date: date))
    }

    /// Вернуть в неразобранные.
    mutating func takeBack(_ id: String) {
        forget([id])
    }

    mutating func undo() -> String? {
        guard let id = history.last else { return nil }
        takeBack(id)
        return id
    }

    /// Отмена или ошибка удаления (success == false) ничего не меняет.
    mutating func finishDelete(_ ids: Set<String>, success: Bool) {
        if success { forget(ids) }
    }

    private mutating func forget(_ ids: Set<String>) {
        kept.removeAll { ids.contains($0.id) }
        pending.removeAll { ids.contains($0.id) }
        history.removeAll { ids.contains($0) }
    }
}

struct StateFile {
    let url: URL

    /// writable == false: файл есть, но его не удалось ни прочитать, ни отложить — затирать нельзя.
    func load() -> (state: SwipeState, writable: Bool, problem: String?) {
        let data: Data
        do {
            data = try Data(contentsOf: url)
        } catch CocoaError.fileReadNoSuchFile {
            return (SwipeState(), true, nil)
        } catch {
            return (SwipeState(), false, String(localized: "Не удалось прочитать сохранённые решения. Новые решения не сохраняются."))
        }
        if let state = try? JSONDecoder().decode(SwipeState.self, from: data) { return (state, true, nil) }
        let aside = url.deletingLastPathComponent()
            .appendingPathComponent("state.broken-\(Int(Date.now.timeIntervalSince1970)).json")
        do {
            try FileManager.default.moveItem(at: url, to: aside)
            return (SwipeState(), true, String(localized: "Файл с решениями повреждён. Он сохранён как \(aside.lastPathComponent), разбор начат заново."))
        } catch {
            return (SwipeState(), false, String(localized: "Файл с решениями повреждён. Новые решения не сохраняются."))
        }
    }

    func save(_ state: SwipeState) throws {
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(state).write(to: url, options: .atomic)
    }
}

/// Новый порядок очереди: две видимые карточки остаются на месте, новые id перемешиваются с остальными.
func mergeQueue(_ old: [String], undecided: [String]) -> [String] {
    let available = Set(undecided)
    let queue = old.filter(available.contains)
    let known = Set(queue)
    let new = undecided.filter { !known.contains($0) }
    if new.isEmpty { return queue }
    return Array(queue.prefix(2)) + (Array(queue.dropFirst(2)) + new).shuffled()
}

enum SwipeDirection { case left, right }

/// Порог как `decide` в swipe.js; vx — в точках за миллисекунду.
func decide(dx: CGFloat, dy: CGFloat, vx: CGFloat, width: CGFloat) -> SwipeDirection? {
    let ax = abs(dx)
    let far = ax > min(110, width * 0.28)
    let flick = ax > 40 && vx * (dx < 0 ? -1 : 1) > 0.5
    guard far || flick, ax > abs(dy) else { return nil }
    return dx < 0 ? .left : .right
}
