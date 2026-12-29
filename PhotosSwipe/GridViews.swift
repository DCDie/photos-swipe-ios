import Photos
import SwiftUI

struct PendingView: View {
    @Environment(Library.self) private var library

    var body: some View {
        let items = library.pending
        AssetGrid(assets: items, empty: "Пока нечего удалять", action: String(localized: "Вернуть в неразобранные"), icon: "arrow.uturn.backward") {
            library.takeBack($0.localIdentifier)
        }
        .disabled(library.deleting)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 10) {
                Text("Удалённое лежит в «Недавно удалённых» в приложении «Фото» до 30 дней. Восстановить можно там.")
                    .font(.footnote)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
                if !items.isEmpty {
                    Button(role: .destructive) {
                        Task { await library.deletePending() }
                    } label: {
                        Text("Удалить \(items.count)").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.red)
                    .controlSize(.large)
                    .disabled(library.deleting)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity)
            .background(Theme.background)
        }
        .navigationTitle("К удалению")
    }
}

struct KeptView: View {
    @Environment(Library.self) private var library

    var body: some View {
        AssetGrid(assets: library.kept, empty: "Пока ничего не оставлено", action: String(localized: "К удалению"), icon: "trash") {
            library.moveToPending($0.localIdentifier)
        }
        .navigationTitle("Оставленные")
    }
}

struct AssetGrid: View {
    let assets: [PHAsset]
    let empty: LocalizedStringKey
    let action: String
    let icon: String
    let perform: (PHAsset) -> Void

    @Environment(Library.self) private var library

    var body: some View {
        ScrollView {
            if assets.isEmpty {
                Text(empty).foregroundStyle(Theme.muted).padding(24)
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 3), spacing: 6) {
                ForEach(assets, id: \.localIdentifier) { tile($0) }
            }
            .padding(6)
        }
        .background(Theme.background)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func tile(_ asset: PHAsset) -> some View {
        Button { library.viewing = asset } label: {
            Theme.card
                .aspectRatio(1, contentMode: .fit)
                .overlay {
                    AssetImage(asset: asset, size: Media.thumbSize, mode: .aspectFill, retryable: false) {
                        Image(uiImage: $0).resizable().scaledToFill()
                    }
                }
                .overlay(alignment: .topLeading) {
                    if asset.mediaType == .video {
                        Image(systemName: "play.fill").font(.caption).shadow(color: .black, radius: 3).padding(6)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .contentShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(asset.accessibilityText)
        .overlay(alignment: .bottomTrailing) {
            Button { perform(asset) } label: {
                Image(systemName: icon)
                    .frame(width: 44, height: 44)
                    .background(Theme.background.opacity(0.75), in: Circle())
            }
            .buttonStyle(.plain)
            .padding(4)
            .accessibilityLabel(Text(verbatim: "\(action): \(asset.accessibilityText)"))
        }
    }
}
