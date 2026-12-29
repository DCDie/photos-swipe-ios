import AVKit
import Photos
import SwiftUI

extension PHAsset: @retroactive Identifiable {
    public var id: String { localIdentifier }
}

struct ViewerView: View {
    let asset: PHAsset
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Color.black.ignoresSafeArea()
            Group {
                if asset.mediaType == .video {
                    VideoView(asset: asset)
                } else {
                    AssetImage(asset: asset, size: Media.fullSize) { ZoomView(image: $0) }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            // видеоплеер не должен залезать под кнопку закрытия
            .padding(.top, 52)
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .frame(width: 44, height: 44)
                    .background(Theme.card, in: Circle())
            }
            .buttonStyle(.plain)
            .padding(.trailing, 8)
            .accessibilityLabel("Закрыть")
        }
        .accessibilityAction(.escape) { dismiss() }
    }
}

private struct VideoView: View {
    let asset: PHAsset
    @State private var player: AVPlayer?
    @State private var failed = false
    @State private var attempt = 0

    var body: some View {
        ZStack {
            if failed {
                LoadError { attempt += 1 }
            } else if let player {
                VideoPlayer(player: player)
            } else {
                ProgressView("Загрузка…").tint(.white)
            }
        }
        .task(id: attempt) {
            failed = false
            let options = PHVideoRequestOptions()
            options.isNetworkAccessAllowed = true
            let item: AVPlayerItem? = await withCheckedContinuation { continuation in
                Media.manager.requestPlayerItem(forVideo: asset, options: options) { item, _ in
                    continuation.resume(returning: item)
                }
            }
            if Task.isCancelled { return }
            guard let item else { failed = true; return }
            try? AVAudioSession.sharedInstance().setCategory(.playback) // звук и при беззвучном режиме
            let new = AVPlayer(playerItem: item)
            player = new
            new.play()
        }
        .onDisappear { player?.pause() }
    }
}

/// Щипок и двойной тап — штатными средствами UIScrollView.
private struct ZoomView: UIViewRepresentable {
    let image: UIImage

    func makeUIView(context: Context) -> ZoomScrollView { ZoomScrollView() }
    func updateUIView(_ view: ZoomScrollView, context: Context) { view.imageView.image = image }
}

private final class ZoomScrollView: UIScrollView, UIScrollViewDelegate {
    let imageView = UIImageView()

    init() {
        super.init(frame: .zero)
        delegate = self
        maximumZoomScale = 5
        showsVerticalScrollIndicator = false
        showsHorizontalScrollIndicator = false
        contentInsetAdjustmentBehavior = .never
        imageView.contentMode = .scaleAspectFit
        imageView.isAccessibilityElement = true
        imageView.accessibilityLabel = String(localized: "Фото")
        addSubview(imageView)
        let tap = UITapGestureRecognizer(target: self, action: #selector(doubleTap))
        tap.numberOfTapsRequired = 2
        addGestureRecognizer(tap)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) не используется") }

    override func layoutSubviews() {
        super.layoutSubviews()
        if zoomScale == 1 {
            imageView.frame = CGRect(origin: .zero, size: bounds.size)
            contentSize = bounds.size
        }
    }

    func viewForZooming(in scrollView: UIScrollView) -> UIView? { imageView }

    @objc private func doubleTap(_ tap: UITapGestureRecognizer) {
        if zoomScale > 1 {
            setZoomScale(1, animated: true)
        } else {
            let p = tap.location(in: imageView)
            let size = CGSize(width: bounds.width / 2.5, height: bounds.height / 2.5)
            zoom(to: CGRect(x: p.x - size.width / 2, y: p.y - size.height / 2, width: size.width, height: size.height), animated: true)
        }
    }
}
