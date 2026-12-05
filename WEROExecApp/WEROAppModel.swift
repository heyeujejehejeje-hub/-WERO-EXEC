import Foundation
import Observation
import UniformTypeIdentifiers

enum WEROAssetKind: String, Codable {
    case ipa, certificate, profile

    var title: String {
        switch self {
        case .ipa: "Aplicación IPA"
        case .certificate: "Certificado P12"
        case .profile: "Perfil de provisión"
        }
    }
    var symbol: String {
        switch self {
        case .ipa: "app.badge"
        case .certificate: "key.fill"
        case .profile: "doc.text.fill"
        }
    }
    var contentType: UTType {
        switch self {
        case .ipa: UTType(filenameExtension: "ipa") ?? .zip
        case .certificate: UTType("com.rsa.pkcs-12") ?? .data
        case .profile: UTType(filenameExtension: "mobileprovision") ?? .data
        }
    }
}

struct WEROImportedFile: Identifiable, Codable {
    var id: UUID
    var name: String
    var kind: WEROAssetKind
    var storedName: String
}

@Observable
final class WEROAppModel {
    var importedFiles: [WEROImportedFile] = []
    var lastError: String?
    private let folder: URL
    private let defaultsKey = "wero.sign.imported.files"

    init() {
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        folder = support.appendingPathComponent("WeroSignImports", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        if let data = UserDefaults.standard.data(forKey: defaultsKey),
           let saved = try? JSONDecoder().decode([WEROImportedFile].self, from: data) {
            importedFiles = saved.filter { FileManager.default.fileExists(atPath: folder.appendingPathComponent($0.storedName).path) }
        }
    }

    var ipaName: String? { importedFiles.last(where: { $0.kind == .ipa })?.name }
    var certificateName: String? { importedFiles.last(where: { $0.kind == .certificate })?.name }
    var profileName: String? { importedFiles.last(where: { $0.kind == .profile })?.name }

    func importFile(from source: URL, kind: WEROAssetKind) throws {
        let accessed = source.startAccessingSecurityScopedResource()
        defer { if accessed { source.stopAccessingSecurityScopedResource() } }

        let ext = source.pathExtension.lowercased()
        let allowedExtensions: Set<String>
        switch kind {
        case .ipa: allowedExtensions = ["ipa"]
        case .certificate: allowedExtensions = ["p12"]
        case .profile: allowedExtensions = ["mobileprovision"]
        }
        guard allowedExtensions.contains(ext) else {
            throw NSError(domain: "WEROImport", code: 1, userInfo: [NSLocalizedDescriptionKey: "Selecciona un archivo con extensión ." + allowedExtensions.sorted().joined(separator: " o .")])
        }
        let storedName = UUID().uuidString + "." + ext
        let destination = folder.appendingPathComponent(storedName)

        let coordinator = NSFileCoordinator()
        var coordinationError: NSError?
        var copyError: Error?
        coordinator.coordinate(readingItemAt: source, options: [], error: &coordinationError) { readableURL in
            do {
                try FileManager.default.copyItem(at: readableURL, to: destination)
            } catch {
                copyError = error
            }
        }
        if let coordinationError { throw coordinationError }
        if let copyError { throw copyError }

        importedFiles.removeAll { $0.kind == kind }
        importedFiles.append(WEROImportedFile(id: UUID(), name: source.lastPathComponent, kind: kind, storedName: storedName))
        persist()
        lastError = nil
    }

    func fileURL(for kind: WEROAssetKind) -> URL? {
        guard let item = importedFiles.last(where: { $0.kind == kind }) else { return nil }
        return folder.appendingPathComponent(item.storedName)
    }

    func clearImports() {
        try? FileManager.default.removeItem(at: folder)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        importedFiles = []
        persist()
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(importedFiles) {
            UserDefaults.standard.set(data, forKey: defaultsKey)
        }
    }
}
