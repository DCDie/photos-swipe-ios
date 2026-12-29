import Photos
import SwiftUI

struct DeckView: View {
    @Environment(Library.self) private var library
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @GestureState private var drag = CGSize.zero
    @State private var fly = CGSize.zero
    @State private var flying = false
    @State private var width: CGFloat = 390

    private var top: PHAsset? { library.queue.first.flatMap { library.assets[$0] } }
    private var offset: CGSize { CGSize(width: fly.width + drag.width, height: fly.height + drag.height) }
    private var progress: CGFloat { min(1, abs(offset.width) / min(110, width * 0.28)) }

    var body: some View {
        VStack(spacing: 0) {
            if library.status == .limited {
                Button("Выбрать ещё") { library.chooseMore() }
                    .frame(minHeight: 44)
                    .accessibilityHint("Доступ открыт только к выбранным фото")
            }
            if top == nil {
                emptyState
            } else {
                stage
                actions
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background)
        .navigationTitle(library.queue.isEmpty ? appName : String(localized: "\(library.queue.count) в очереди"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Отменить решение", systemImage: "arrow.uturn.backward") { library.undo() }
                    .disabled(!library.canUndo || flying)
            }
            ToolbarItemGroup(placement: .topBarTrailing) {
                NavigationLink { KeptView() } label: { Image(systemName: "checkmark.circle") }
                    .accessibilityLabel("Оставленные")
                NavigationLink { PendingView() } label: {
                    HStack(spacing: 2) {
                        Image(systemName: "trash")
                        if !library.pending.isEmpty { Text("\(library.pending.count)").monospacedDigit() }
                    }
                }
                .accessibilityLabel("К удалению: \(library.pending.count)")
            }
        }
    }

    private var stage: some View {
        ZStack {
            // сверху первый; id сохраняется, поэтому нижняя карточка не грузится заново
            ForEach(library.queue.prefix(2).reversed(), id: \.self) { id in
                if let asset = library.assets[id] {
                    let isTop = id == library.queue.first
                    CardView(asset: asset, offset: isTop ? offset.width : 0, progress: isTop ? progress : 0)
                        .scaleEffect(isTop || reduceMotion ? 1 : 0.95 + 0.05 * progress)
                        .brightness(isTop ? 0 : -0.25 * (1 - progress))
                        .rotationEffect(.degrees(isTop && !reduceMotion ? offset.width / 22 : 0))
                        .offset(x: isTop && !reduceMotion ? offset.width : 0, y: isTop && !reduceMotion ? offset.height / 3 : 0)
                        .opacity(isTop && reduceMotion ? 1 - progress * 0.4 : 1)
                        .onTapGesture { if isTop && !flying { library.viewing = asset } }
                        .gesture(swipe, including: isTop && !flying ? .all : .subviews)
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel(asset.accessibilityText)
                        .accessibilityAddTraits(.isButton)
                        .accessibilityHidden(!isTop)
                        .accessibilityAction { library.viewing = asset }
                        .accessibilityAction(named: "Оставить") { act(.right) }
                        .accessibilityAction(named: "Удалить") { act(.left) }
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
    }

    private var swipe: some Gesture {
        DragGesture(minimumDistance: 10)
            .updating($drag) { value, state, _ in state = value.translation }
            .onEnded { value in
                let t = value.translation
                if let direction = decide(dx: t.width, dy: t.height, vx: value.velocity.width / 1000, width: width) {
                    fly = t
                    act(direction)
                } else {
                    fly = t
                    withAnimation(.easeOut(duration: 0.22)) { fly = .zero }
                }
            }
    }

    private var actions: some View {
        HStack(spacing: 56) {
            round("Удалить", "trash", Theme.red) { act(.left) }
            round("Оставить", "checkmark", Theme.green) { act(.right) }
        }
        .padding(.vertical, 14)
        .disabled(flying)
    }

    private func round(_ title: LocalizedStringKey, _ icon: String, _ color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(color)
                    .frame(width: 68, height: 68)
                    .background(Theme.card, in: Circle())
                    .overlay(Circle().stroke(Theme.border))
                Text(title).font(.caption).foregroundStyle(Theme.muted)
            }
        }
        .accessibilityLabel(title)
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            (library.assets.isEmpty ? Text("Фото не найдены") : Text("Всё разобрано")).font(.title2)
            if !library.pending.isEmpty {
                NavigationLink("К удалению: \(library.pending.count)") { PendingView() }
                    .buttonStyle(.borderedProminent)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func act(_ direction: SwipeDirection) {
        guard !flying, let id = library.queue.first else { return }
        flying = true
        withAnimation(.easeIn(duration: 0.22)) {
            fly.width = (direction == .left ? -1 : 1) * width * 1.5
        } completion: {
            library.decide(id, direction)
            fly = .zero
            flying = false
        }
    }
}

struct CardView: View {
    let asset: PHAsset
    let offset: CGFloat
    let progress: CGFloat

    var body: some View {
        Theme.card
            .overlay {
                AssetImage(asset: asset, size: Media.cardSize) {
                    Image(uiImage: $0).resizable().scaledToFit()
                }
            }
            .overlay {
                if asset.mediaType == .video {
                    Image(systemName: "play.fill")
                        .font(.title)
                        .frame(width: 64, height: 64)
                        .background(.black.opacity(0.6), in: Circle())
                        .allowsHitTesting(false)
                }
            }
            .overlay(alignment: .bottomLeading) {
                HStack(spacing: 8) {
                    Text(asset.dateText)
                    if asset.mediaType == .video { Label("Видео \(asset.durationText)", systemImage: "play.fill") }
                }
                .font(.caption)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Theme.background.opacity(0.8), in: Capsule())
                .padding(14)
            }
            .overlay { (offset < 0 ? Theme.red : Theme.green).opacity(progress * 0.25).allowsHitTesting(false) }
            .overlay(alignment: .topTrailing) {
                stamp("УДАЛИТЬ", Theme.red, angle: 10).opacity(offset < 0 ? progress : 0)
            }
            .overlay(alignment: .topLeading) {
                stamp("ОСТАВИТЬ", Theme.green, angle: -10).opacity(offset > 0 ? progress : 0)
            }
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .overlay(RoundedRectangle(cornerRadius: 24).stroke(Theme.border))
            .contentShape(RoundedRectangle(cornerRadius: 24))
    }

    private func stamp(_ text: LocalizedStringKey, _ color: Color, angle: Double) -> some View {
        Text(text)
            .font(.title2.bold())
            .foregroundStyle(color)
            .padding(.horizontal, 14)
            .padding(.vertical, 6)
            .background(Theme.background.opacity(0.8), in: RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(color, lineWidth: 3))
            .rotationEffect(.degrees(angle))
            .padding(18)
            .accessibilityHidden(true)
    }
}
