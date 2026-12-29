import Observation
import Photos
import PhotosUI
import UIKit

@MainActor @Observable
final class Library: NSObject, PHPhotoLibraryChangeObserver {
    private(set) var status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
    private(set) var state: SwipeState
    /// Неразобранные id в случайном порядке; первый — верхняя карточка.
    private(set) var queue: [String] = []
    private(set) var assets: [String: PHAsset] = [:]
    private(set) var deleting = false
    var problem: String?
    /// Открыто на весь экран.
    var viewing: PHAsset?

    @ObservationIgnored private let file = StateFile(url: URL.applicationSupportDirectory.appendingPathComponent("state.json"))
    @ObservationIgnored private var writable: Bool
    @ObservationIgnored private var fetch: PHFetchResult<PHAsset>?
    @ObservationIgnored private var cached: [PHAsset] = []

    override init() {
        let loaded = file.load()
        state = loaded.state
        writable = loaded.writable
        problem = loaded.problem
        super.init()
    }

    var authorized: Bool { status == .authorized || status == .limited }
    /// Id, которых нет в текущей выборке (ограниченный доступ), скрыты, но не стираются.
    var kept: [PHAsset] { state.kept.reversed().compactMap { assets[$0.id] } }
    var pending: [PHAsset] { state.pending.reversed().compactMap { assets[$0.id] } }
    var canUndo: Bool { !state.history.isEmpty }

    func requestAccess() async {
        _ = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
        start()
    }

    func start() {
        status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        guard authorized, fetch == nil else { return }
        PHPhotoLibrary.shared().register(self)
        let options = PHFetchOptions()
        options.includeAssetSourceTypes = .typeUserLibrary
        options.predicate = NSPredicate(format: "mediaType == %d OR mediaType == %d",
                                        PHAssetMediaType.image.rawValue, PHAssetMediaType.video.rawValue)
        apply(PHAsset.fetchAssets(with: options))
    }

    nonisolated func photoLibraryDidChange(_ change: PHChange) {
        Task { @MainActor in
            guard let fetch, let details = change.changeDetails(for: fetch) else { return }
            apply(details.fetchResultAfterChanges)
        }
    }

    // shortcut: перебирает всю выборку на главном потоке (только метаданные); вынести, если большая медиатека тормозит
    private func apply(_ result: PHFetchResult<PHAsset>) {
        fetch = result
        var all: [String: PHAsset] = [:]
        var ids: [String] = []
        result.enumerateObjects { asset, _, _ in
            all[asset.localIdentifier] = asset
            ids.append(asset.localIdentifier)
        }
        assets = all
        let decided = state.decided
        queue = mergeQueue(queue, undecided: ids.filter { !decided.contains($0) })
        preload()
    }

    func decide(_ id: String, _ direction: SwipeDirection) {
        if direction == .left { state.trash(id) } else { state.keep(id) }
        queue.removeAll { $0 == id }
        save()
        preload()
    }

    func undo() {
        guard let id = state.undo() else { return }
        if assets[id] != nil { queue.insert(id, at: 0) }
        save()
        preload()
    }

    func takeBack(_ id: String) {
        state.takeBack(id)
        if assets[id] != nil, !queue.contains(id) {
            queue.insert(id, at: Int.random(in: min(2, queue.count)...queue.count))
        }
        save()
        preload()
    }

    func moveToPending(_ id: String) {
        state.moveToPending(id)
        save()
    }

    /// Один вызов deleteAssets на всё — одно системное подтверждение.
    func deletePending() async {
        let batch = pending
        guard !batch.isEmpty, !deleting else { return }
        deleting = true
        defer { deleting = false }
        var success = false
        do {
            try await PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.deleteAssets(batch as NSArray)
            }
            success = true
        } catch PHPhotosError.userCancelled {
        } catch {
            problem = String(localized: "Не удалось удалить: \(error.localizedDescription)")
        }
        state.finishDelete(Set(batch.map(\.localIdentifier)), success: success)
        if success { save() }
    }

    func chooseMore() {
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        var controller = scene?.keyWindow?.rootViewController
        while let presented = controller?.presentedViewController { controller = presented }
        if let controller { PHPhotoLibrary.shared().presentLimitedLibraryPicker(from: controller) }
    }

    private func save() {
        guard writable else { return }
        do {
            try file.save(state)
        } catch {
            problem = String(localized: "Не удалось сохранить решения: \(error.localizedDescription)")
        }
    }

    /// Заранее готовит только несколько следующих карточек.
    private func preload() {
        let next = queue.prefix(5).compactMap { assets[$0] }
        let old = cached.filter { !next.contains($0) }
        cached = next
        Media.manager.stopCachingImages(for: old, targetSize: Media.cardSize, contentMode: .aspectFit, options: Media.options())
        Media.manager.startCachingImages(for: next, targetSize: Media.cardSize, contentMode: .aspectFit, options: Media.options())
    }
}
