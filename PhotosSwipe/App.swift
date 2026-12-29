import SwiftUI

enum Theme {
    static let background = color(0x0d0f12)
    static let card = color(0x16181c)
    static let border = color(0x23272e)
    static let text = color(0xe6e8eb)
    static let muted = color(0x9aa3af)
    static let blue = color(0x2f6feb)
    static let red = color(0xff5c5c)
    static let green = color(0x34d399)

    private static func color(_ hex: Int) -> Color {
        Color(red: Double(hex >> 16 & 0xff) / 255, green: Double(hex >> 8 & 0xff) / 255, blue: Double(hex & 0xff) / 255)
    }
}

/// Имя приложения задаётся только в INFOPLIST_KEY_CFBundleDisplayName.
let appName = Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String ?? ""

@main
struct PhotosSwipeApp: App {
    @State private var library = Library()
    @Environment(\.scenePhase) private var phase

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(library)
                .preferredColorScheme(.dark)
                .tint(Theme.blue)
                .onChange(of: phase, initial: true) { _, new in
                    if new == .active { library.start() }
                }
        }
    }
}

struct RootView: View {
    @Environment(Library.self) private var library

    var body: some View {
        @Bindable var library = library
        Group {
            if library.authorized {
                NavigationStack { DeckView() }
            } else {
                AccessView()
            }
        }
        // на уровне Group: внутри стека «Оставленные» и «К удалению» были пустыми после перезапуска,
        // а на самом стеке экран оставался чёрным сразу после выдачи доступа (iOS 27.3)
        .fullScreenCover(item: $library.viewing) { ViewerView(asset: $0) }
        .foregroundStyle(Theme.text)
        .alert("Внимание", isPresented: Binding(get: { library.problem != nil }, set: { if !$0 { library.problem = nil } })) {
            Button("Понятно", role: .cancel) {}
        } message: {
            Text(library.problem ?? "")
        }
    }
}

struct AccessView: View {
    @Environment(Library.self) private var library
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(spacing: 20) {
            Text(appName).font(.title.bold())
            Text("Разбирайте фото и видео свайпами: влево — удалить, вправо — оставить. Для этого нужен доступ к медиатеке. Фото не покидают телефон через это приложение, а удаление всегда подтверждаете вы.")
                .multilineTextAlignment(.center)
            if library.status == .notDetermined {
                Button("Продолжить") { Task { await library.requestAccess() } }
                    .buttonStyle(.borderedProminent)
            } else {
                Text("Доступ к фото запрещён. Разрешите его в Настройках.")
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
                Button("Открыть Настройки") {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .controlSize(.large)
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background)
    }
}
