import Photos
import SwiftUI

enum Media {
    static let manager = PHCachingImageManager()
    static let cardSize = CGSize(width: 1290, height: 2200)
    static let thumbSize = CGSize(width: 360, height: 360)
    static let fullSize = CGSize(width: 4096, height: 4096)

    static func options() -> PHImageRequestOptions {
        let options = PHImageRequestOptions()
        options.isNetworkAccessAllowed = true // оригиналы в iCloud
        options.deliveryMode = .opportunistic
        return options
    }

    struct Frame {
        let image: UIImage?
        let final: Bool
        let failed: Bool
    }

    /// Сначала может прийти черновая картинка, потом полная. Отмена задачи отменяет запрос.
    static func images(_ asset: PHAsset, size: CGSize, mode: PHImageContentMode) -> AsyncStream<Frame> {
        AsyncStream { stream in
            let request = manager.requestImage(for: asset, targetSize: size, contentMode: mode, options: options()) { image, info in
                let degraded = info?[PHImageResultIsDegradedKey] as? Bool ?? false
                let failed = info?[PHImageErrorKey] != nil || (image == nil && !degraded)
                stream.yield(Frame(image: image, final: !degraded, failed: failed))
                if failed || !degraded { stream.finish() }
            }
            stream.onTermination = { reason in
                if case .cancelled = reason { manager.cancelImageRequest(request) }
            }
        }
    }
}

/// Картинка ассета с загрузкой, ошибкой и повтором.
struct AssetImage<Content: View>: View {
    let asset: PHAsset
    let size: CGSize
    var mode: PHImageContentMode = .aspectFit
    var retryable = true
    @ViewBuilder let content: (UIImage) -> Content

    @State private var image: UIImage?
    @State private var loading = true
    @State private var failed = false
    @State private var attempt = 0

    var body: some View {
        ZStack {
            if let image { content(image) }
            if failed {
                if retryable {
                    LoadError { attempt += 1 }
                } else {
                    Image(systemName: "exclamationmark.icloud").foregroundStyle(Theme.muted)
                }
            } else if loading {
                ProgressView().tint(.white)
            }
        }
        .task(id: attempt) {
            loading = true
            failed = false
            for await frame in Media.images(asset, size: size, mode: mode) {
                if let new = frame.image { image = new }
                failed = frame.failed
                loading = !frame.final && !frame.failed
            }
        }
    }
}

struct LoadError: View {
    let retry: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            Text("Не удалось загрузить. Проверьте интернет: оригинал может быть в iCloud.")
                .multilineTextAlignment(.center)
            Button("Повторить", action: retry).buttonStyle(.borderedProminent)
        }
        .padding(16)
        .background(Theme.card.opacity(0.92), in: RoundedRectangle(cornerRadius: 12))
        .padding(12)
    }
}

extension Locale {
    /// Язык, на котором показано приложение, с регионом телефона: даты не расходятся с текстом.
    static var app: Locale {
        Locale(languageCode: .init(Bundle.main.preferredLocalizations.first ?? "en"), languageRegion: Locale.current.region)
    }
}

extension PHAsset {
    var dateText: String {
        creationDate?.formatted(.dateTime.day().month(.wide).year().locale(.app)) ?? ""
    }

    var durationText: String {
        Duration.seconds(duration.rounded()).formatted(.time(pattern: duration < 3600 ? .minuteSecond : .hourMinuteSecond))
    }

    var accessibilityText: String {
        [mediaType == .video ? String(localized: "Видео \(durationText)") : String(localized: "Фото"), dateText].filter { !$0.isEmpty }.joined(separator: ", ")
    }
}
