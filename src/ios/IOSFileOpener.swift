import Foundation

@objc(IOSFileOpener) class IOSFileOpener : CDVPlugin {
    @objc(copyToTemp:)
    func copyToTemp(command: CDVInvokedUrlCommand) {
        let urlString = command.arguments[0] as? String ?? ""
        let fileURL = URL(string: urlString)

        guard let url = fileURL else {
            self.commandDelegate!.send(CDVPluginResult(status: CDVCommandStatus_ERROR, messageAs: "URL inválida"), callbackId: command.callbackId)
            return
        }

        // 🔑 LA CLAVE: Acceder al recurso protegido
        let isSecurityScoped = url.startAccessingSecurityScopedResource()

        defer {
            if isSecurityScoped {
                url.stopAccessingSecurityScopedResource()
            }
        }

        do {
            let tempDir = FileManager.default.temporaryDirectory
            let destinationURL = tempDir.appendingPathComponent(url.lastPathComponent)

            // Si ya existe uno igual, lo borramos
            if FileManager.default.fileExists(atPath: destinationURL.path) {
                try FileManager.default.removeItem(at: destinationURL)
            }

            try FileManager.default.copyItem(at: url, to: destinationURL)

            self.commandDelegate!.send(CDVPluginResult(status: CDVCommandStatus_OK, messageAs: destinationURL.absoluteString), callbackId: command.callbackId)
        } catch {
            self.commandDelegate!.send(CDVPluginResult(status: CDVCommandStatus_ERROR, messageAs: error.localizedDescription), callbackId: command.callbackId)
        }
    }
}