import SwiftUI

@main
struct MagiskUIApp: App {
    @StateObject private var toast = ToastCenter()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(toast)
        }
    }
}

/// 全局底部提示条（仿 Android Snackbar）
final class ToastCenter: ObservableObject {
    @Published var message: String? = nil
    private var work: DispatchWorkItem?

    func show(_ msg: String) {
        work?.cancel()
        withAnimation(.easeInOut(duration: 0.25)) { message = msg }
        let w = DispatchWorkItem { [weak self] in
            withAnimation(.easeInOut(duration: 0.25)) { self?.message = nil }
        }
        work = w
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5, execute: w)
    }
}
