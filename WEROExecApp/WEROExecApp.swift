import SwiftUI

@main
struct WEROExecApp: App {
    @State private var model = WEROAppModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .preferredColorScheme(.dark)
        }
    }
}
