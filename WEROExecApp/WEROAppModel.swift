import Foundation
import Observation
import SwiftUI

struct WEROScript: Identifiable, Hashable {
    var id = UUID()
    var title: String
    var code: String
    var updatedAt = Date()
    var isFavorite = false
}

@Observable
final class WEROAppModel {
    var scripts: [WEROScript] = [
        WEROScript(title: "Welcome.luau", code: "-- Welcome to WERO EXEC\n-- Write and organize Luau scripts here.\n\nprint(\"Hello, WERO!\")", isFavorite: true),
        WEROScript(title: "New Script.luau", code: "-- Your next idea starts here\n")
    ]
    var selectedScriptID: UUID?
    var consoleLines: [String] = ["WERO EXEC ready.", "Standalone Luau workspace initialized."]

    var selectedScript: WEROScript? {
        get { scripts.first(where: { $0.id == selectedScriptID }) ?? scripts.first }
        set {
            guard let newValue, let index = scripts.firstIndex(where: { $0.id == newValue.id }) else { return }
            scripts[index] = newValue
        }
    }

    func addScript() {
        let script = WEROScript(title: "Untitled.luau", code: "-- New Luau script\n")
        scripts.insert(script, at: 0)
        selectedScriptID = script.id
    }

    func updateCode(_ code: String, for id: UUID) {
        guard let index = scripts.firstIndex(where: { $0.id == id }) else { return }
        scripts[index].code = code
        scripts[index].updatedAt = .now
    }

    func log(_ message: String) {
        consoleLines.append(message)
    }
}
