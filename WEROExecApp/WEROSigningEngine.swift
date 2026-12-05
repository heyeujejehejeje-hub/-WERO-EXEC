import Foundation

enum WEROSigningEngine {
    static func sign(ipa: URL, p12: URL, password: String, profile: URL)
        -> (ok: Bool, message: String, outputURL: URL?) {
        let manager = FileManager.default
        let caches = manager.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        let work = caches.appendingPathComponent("WERO-Sign-Work", isDirectory: true)
        let temp = work.appendingPathComponent("tmp", isDirectory: true)
        let outputFolder = manager.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("WERO Signed", isDirectory: true)
        do {
            try manager.createDirectory(at: temp, withIntermediateDirectories: true)
            try manager.createDirectory(at: outputFolder, withIntermediateDirectories: true)
            let output = outputFolder.appendingPathComponent(
                ipa.deletingPathExtension().lastPathComponent + "-WERO.ipa")
            try? manager.removeItem(at: output)

            var validation = [CChar](repeating: 0, count: 1024)
            let valid = forgesign_validate_signing_asset(
                p12.path, password, profile.path, &validation, Int32(validation.count))
            guard valid == 0 else {
                return (false, Self.string(validation, fallback: "El certificado y el perfil no son compatibles."), nil)
            }

            var message = [CChar](repeating: 0, count: 2048)
            var bundleID = [CChar](repeating: 0, count: 512)
            var version = [CChar](repeating: 0, count: 128)
            let profilePaths = profile.path
            let status = forgesign_sign_ipa_profiles(
                ipa.path, p12.path, password, profilePaths, nil,
                output.path, temp.path, 0, 1, 1, 0,
                &message, Int32(message.count),
                &bundleID, Int32(bundleID.count),
                &version, Int32(version.count))
            guard status == 0, manager.fileExists(atPath: output.path) else {
                return (false, Self.string(message, fallback: "zsign no pudo firmar el IPA."), nil)
            }

            var verification = [CChar](repeating: 0, count: 1024)
            let verified = forgesign_verify_ipa(output.path, temp.path,
                                                &verification, Int32(verification.count))
            guard verified == 0 else {
                try? manager.removeItem(at: output)
                return (false, Self.string(verification, fallback: "La verificación de la IPA firmada falló."), nil)
            }
            return (true, "Firma completada y verificada. Bundle: " +
                        Self.string(bundleID, fallback: "OK") + " · Versión: " +
                        Self.string(version, fallback: "—"), output)
        } catch {
            return (false, "Error preparando la firma: " + error.localizedDescription, nil)
        }
    }

    private static func string(_ buffer: [CChar], fallback: String) -> String {
        let value = String(decoding: buffer.prefix(while: { $0 != 0 })
            .map { UInt8(bitPattern: $0) }, as: UTF8.self)
        return value.isEmpty ? fallback : value
    }
}
