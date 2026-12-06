import SwiftUI
import UniformTypeIdentifiers
import UIKit

private enum WEROTab: String, CaseIterable {
    case sign = "Firmar"
    case certificates = "Certificados"
    case library = "Biblioteca"
    case settings = "Ajustes"

    var symbol: String {
        switch self {
        case .sign: "signature"
        case .certificates: "key.horizontal.fill"
        case .library: "square.stack.3d.up.fill"
        case .settings: "gearshape.fill"
        }
    }
}

struct RootView: View {
    @Environment(WEROAppModel.self) private var model
    @State private var tab: WEROTab = .sign
    @State private var importKind: WEROAssetKind = .ipa
    @State private var showingImporter = false
    @State private var p12Password = ""
    @State private var isSigning = false
    @State private var signingMessage: String?
    @State private var signedIPAURL: URL?
    @State private var showingInstallSheet = false

    private let ink = Color(red: 0.035, green: 0.045, blue: 0.075)
    private let violet = Color(red: 0.55, green: 0.42, blue: 1.0)

    var body: some View {
        ZStack {
            ink.ignoresSafeArea()
            VStack(spacing: 0) {
                header
                Group {
                    switch tab {
                    case .sign: signScreen
                    case .certificates: certificatesScreen
                    case .library: libraryScreen
                    case .settings: settingsScreen
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                tabBar
            }
        }
        .preferredColorScheme(.dark)
        .tint(violet)
        .sheet(isPresented: $showingImporter) {
            WERODocumentPicker(isPresented: $showingImporter) { url in
                do {
                    try model.importFile(from: url, kind: importKind)
                } catch {
                    model.lastError = "No se pudo importar el archivo: \(error.localizedDescription)"
                }
            }
            .ignoresSafeArea()
        }
        .sheet(isPresented: $showingInstallSheet) {
            if let signedIPAURL {
                WEROInstallShareSheet(fileURL: signedIPAURL)
                    .ignoresSafeArea()
            }
        }
        .alert("Error al importar", isPresented: Binding(
            get: { model.lastError != nil },
            set: { if !$0 { model.lastError = nil } }
        )) {
            Button("Aceptar", role: .cancel) { model.lastError = nil }
        } message: {
            Text(model.lastError ?? "Intenta seleccionar el archivo otra vez.")
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 14).fill(LinearGradient(colors: [violet, .blue], startPoint: .topLeading, endPoint: .bottomTrailing))
                Image(systemName: "checkmark.seal.fill").font(.system(size: 20, weight: .black)).foregroundStyle(.white)
            }.frame(width: 44, height: 44)
            VStack(alignment: .leading, spacing: 3) {
                Text("WERO SIGN").font(.system(size: 19, weight: .black, design: .rounded)).tracking(1.7)
                Text("IPA SIGNING STUDIO").font(.system(size: 9, weight: .bold)).tracking(2.0).foregroundStyle(.white.opacity(0.45))
            }
            Spacer()
            HStack(spacing: 6) {
                Circle().fill(.orange).frame(width: 7, height: 7)
                Text("EN DESARROLLO").font(.system(size: 9, weight: .bold)).tracking(0.7).foregroundStyle(.orange)
            }.padding(.horizontal, 10).padding(.vertical, 8).background(.orange.opacity(0.1), in: Capsule())
        }.padding(.horizontal, 20).padding(.top, 12).padding(.bottom, 16)
    }

    private var signScreen: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 7) {
                    Text("FIRMA LOCAL").font(.system(size: 10, weight: .bold)).tracking(2).foregroundStyle(violet)
                    Text("Tu IPA.\nTu certificado.").font(.system(size: 32, weight: .bold, design: .rounded))
                    Text("Prepara tus archivos para firmar directamente en el iPhone.").font(.system(size: 13)).foregroundStyle(.white.opacity(0.55))
                }.padding(.top, 8)

                VStack(spacing: 11) {
                    importCard(title: "Archivo IPA", subtitle: model.ipaName ?? "Selecciona la aplicación .ipa", symbol: "app.badge", kind: .ipa, ready: model.ipaName != nil)
                    importCard(title: "Certificado P12", subtitle: model.certificateName ?? "Selecciona tu certificado .p12", symbol: "key.fill", kind: .certificate, ready: model.certificateName != nil)
                    importCard(title: "Perfil de provisión", subtitle: model.profileName ?? "Selecciona el .mobileprovision", symbol: "doc.text.fill", kind: .profile, ready: model.profileName != nil)
                }

                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Image(systemName: "lock.shield.fill").foregroundStyle(.green)
                        Text("PRIVACIDAD").font(.system(size: 10, weight: .bold)).tracking(1.5)
                        Spacer()
                        Text("EN EL DISPOSITIVO").font(.system(size: 9, weight: .bold)).foregroundStyle(.green)
                    }
                    Text("Los archivos importados se guardan en el almacenamiento privado de WERO. No introduzcas ni compartas tu contraseña del P12 fuera de la app.")
                        .font(.system(size: 12)).foregroundStyle(.white.opacity(0.58)).fixedSize(horizontal: false, vertical: true)
                }.padding(15).background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 17))

                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 8) {
                        Image(systemName: "lock.fill").foregroundStyle(violet)
                        Text("CONTRASEÑA DEL P12").font(.system(size: 10, weight: .bold)).tracking(1.4)
                    }
                    SecureField("Contraseña del certificado", text: $p12Password)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .padding(13)
                        .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 12))
                    Button {
                        startSigning()
                    } label: {
                        HStack(spacing: 9) {
                            if isSigning { ProgressView().tint(.white) }
                            else { Image(systemName: "signature") }
                            Text(isSigning ? "Firmando IPA…" : "Firmar aplicación")
                                .font(.system(size: 15, weight: .bold))
                        }
                        .frame(maxWidth: .infinity).padding(16)
                        .background(canSign ? LinearGradient(colors: [violet, .blue], startPoint: .leading, endPoint: .trailing) : LinearGradient(colors: [.gray.opacity(0.35), .gray.opacity(0.25)], startPoint: .leading, endPoint: .trailing), in: RoundedRectangle(cornerRadius: 15))
                    }
                    .disabled(!canSign)
                    if let signingMessage {
                        Text(signingMessage).font(.system(size: 12)).foregroundStyle(signedIPAURL == nil ? .orange : .green)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if let signedIPAURL {
                        Button {
                            showingInstallSheet = true
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "arrow.down.app.fill")
                                Text("INSTALAR / COMPARTIR IPA")
                                    .font(.system(size: 14, weight: .bold))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(16)
                            .foregroundStyle(.white)
                            .background(LinearGradient(colors: [Color(red: 0.12, green: 0.62, blue: 0.38), Color(red: 0.08, green: 0.45, blue: 0.32)], startPoint: .leading, endPoint: .trailing), in: RoundedRectangle(cornerRadius: 15))
                        }
                        Text("En el menú de iOS, selecciona KSign u otro instalador compatible. WERO SIGN no puede instalar apps silenciosamente.")
                            .font(.system(size: 11))
                            .foregroundStyle(.white.opacity(0.52))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Text("El P12 se procesa localmente. La contraseña solo se mantiene en memoria durante esta operación y no se guarda.")
                        .font(.system(size: 11)).foregroundStyle(.white.opacity(0.48))
                }.padding(15).background(.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 17))
            }.padding(.horizontal, 20).padding(.bottom, 28)
        }
    }

    private var canSign: Bool {
        model.fileURL(for: .ipa) != nil && model.fileURL(for: .certificate) != nil &&
        model.fileURL(for: .profile) != nil && !p12Password.isEmpty && !isSigning
    }

    private func startSigning() {
        guard let ipa = model.fileURL(for: .ipa),
              let p12 = model.fileURL(for: .certificate),
              let profile = model.fileURL(for: .profile) else { return }
        isSigning = true
        signingMessage = "Validando certificado y perfil…"
        signedIPAURL = nil
        let password = p12Password
        Task.detached(priority: .userInitiated) {
            let result = WEROSigningEngine.sign(ipa: ipa, p12: p12, password: password, profile: profile)
            await MainActor.run {
                isSigning = false
                signingMessage = result.message
                signedIPAURL = result.outputURL
                if result.ok { p12Password = "" }
            }
        }
    }

    private func importCard(title: String, subtitle: String, symbol: String, kind: WEROAssetKind, ready: Bool) -> some View {
        Button {
            importKind = kind
            showingImporter = true
        } label: {
            HStack(spacing: 13) {
                Image(systemName: symbol).font(.system(size: 17, weight: .semibold)).foregroundStyle(violet)
                    .frame(width: 44, height: 44).background(violet.opacity(0.13), in: RoundedRectangle(cornerRadius: 13))
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.system(size: 14, weight: .semibold)).foregroundStyle(.white)
                    Text(subtitle).font(.system(size: 11)).foregroundStyle(.white.opacity(0.48)).lineLimit(1)
                }
                Spacer()
                Image(systemName: ready ? "checkmark.circle.fill" : "plus.circle").font(.system(size: 20)).foregroundStyle(ready ? .green : violet)
            }.padding(14).background(.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 17))
                .overlay(RoundedRectangle(cornerRadius: 17).stroke(.white.opacity(0.07), lineWidth: 1))
        }.buttonStyle(.plain)
    }

    private var certificatesScreen: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                pageTitle("Certificados", subtitle: "Gestiona los archivos que usarás para firmar.")
                importCard(title: "Certificado P12", subtitle: model.certificateName ?? "No hay certificado importado", symbol: "key.fill", kind: .certificate, ready: model.certificateName != nil)
                importCard(title: "Perfil de provisión", subtitle: model.profileName ?? "No hay perfil importado", symbol: "doc.text.fill", kind: .profile, ready: model.profileName != nil)
                Text("El motor zsign y OpenSSL 3 están enlazados en la compilación de dispositivo. La comprobación de certificado y perfil se ejecuta antes de firmar.")
                    .font(.system(size: 12)).foregroundStyle(.white.opacity(0.5)).padding(14)
            }.padding(20)
        }
    }

    private var libraryScreen: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                pageTitle("Biblioteca", subtitle: "Tus archivos importados en este dispositivo.")
                if model.importedFiles.isEmpty {
                    ContentUnavailableView("Todavía no hay archivos", systemImage: "square.stack.3d.up", description: Text("Importa un IPA, certificado o perfil desde la pestaña Firmar."))
                } else {
                    ForEach(model.importedFiles) { item in
                        HStack(spacing: 12) {
                            Image(systemName: item.kind.symbol).foregroundStyle(violet).frame(width: 40, height: 40).background(violet.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
                            VStack(alignment: .leading, spacing: 3) {
                                Text(item.name).font(.system(size: 13, weight: .semibold)).lineLimit(1)
                                Text(item.kind.title).font(.system(size: 10)).foregroundStyle(.white.opacity(0.45))
                            }
                            Spacer()
                            Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                        }.padding(12).background(.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 15))
                    }
                }
            }.padding(20)
        }
    }

    private var settingsScreen: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                pageTitle("Ajustes", subtitle: "WERO SIGN · versión inicial")
                infoRow("Aplicación", value: "WERO SIGN")
                infoRow("Motor", value: "zsign + OpenSSL 3")
                infoRow("Procesamiento", value: "Local en el dispositivo")
                infoRow("Archivos", value: "Almacenamiento privado")
                Button(role: .destructive) { model.clearImports() } label: {
                    Label("Eliminar archivos importados", systemImage: "trash").frame(maxWidth: .infinity).padding(14)
                }.buttonStyle(.bordered)
            }.padding(20)
        }
    }

    private func pageTitle(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.system(size: 28, weight: .bold, design: .rounded))
            Text(subtitle).font(.system(size: 12)).foregroundStyle(.white.opacity(0.5))
        }.frame(maxWidth: .infinity, alignment: .leading).padding(.bottom, 8)
    }

    private func infoRow(_ title: String, value: String) -> some View {
        HStack {
            Text(title).foregroundStyle(.white.opacity(0.55))
            Spacer()
            Text(value).fontWeight(.semibold)
        }.font(.system(size: 13)).padding(14).background(.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 13))
    }

    private var tabBar: some View {
        HStack(spacing: 0) {
            ForEach(WEROTab.allCases, id: \.self) { item in
                Button { tab = item } label: {
                    VStack(spacing: 5) {
                        Image(systemName: item.symbol).font(.system(size: 17, weight: .semibold))
                        Text(item.rawValue).font(.system(size: 9, weight: .semibold))
                    }.foregroundStyle(tab == item ? violet : .white.opacity(0.38))
                        .frame(maxWidth: .infinity).padding(.top, 12).padding(.bottom, 8)
                }.buttonStyle(.plain)
            }
        }.background(ink.opacity(0.98)).overlay(alignment: .top) { Rectangle().fill(.white.opacity(0.08)).frame(height: 1) }
    }
}


private struct WERODocumentPicker: UIViewControllerRepresentable {
    @Binding var isPresented: Bool
    let onPick: (URL) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.item], asCopy: true)
        picker.allowsMultipleSelection = false
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ controller: UIDocumentPickerViewController, context: Context) {}

    final class Coordinator: NSObject, UIDocumentPickerDelegate {
        private let parent: WERODocumentPicker

        init(_ parent: WERODocumentPicker) {
            self.parent = parent
        }

        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            guard let url = urls.first else {
                parent.isPresented = false
                return
            }
            parent.isPresented = false
            parent.onPick(url)
        }

        func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
            parent.isPresented = false
        }
    }
}


private struct WEROInstallShareSheet: UIViewControllerRepresentable {
    let fileURL: URL

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: [fileURL], applicationActivities: nil)
        if let popover = controller.popoverPresentationController {
            popover.sourceView = controller.view
            popover.sourceRect = CGRect(x: controller.view.bounds.midX, y: controller.view.bounds.midY, width: 0, height: 0)
            popover.permittedArrowDirections = []
        }
        return controller
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}
