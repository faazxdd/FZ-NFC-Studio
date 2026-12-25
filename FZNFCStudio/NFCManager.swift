import Foundation
import Combine
import CoreNFC

@MainActor
final class NFCManager: NSObject, ObservableObject {
    @Published var isScanning = false
    @Published var status = "Ready to scan"
    @Published var latestResult: NFCScanResult?
    @Published var history: [NFCScanResult] = []

    private var session: NFCTagReaderSession?

    func beginScan() {
        guard NFCTagReaderSession.readingAvailable else {
            status = "NFC scanning is not available on this device."
            return
        }
        guard !isScanning else { return }

        latestResult = nil
        status = "Hold your iPhone near the NFC card or tag."
        isScanning = true
        let newSession = NFCTagReaderSession(
            pollingOption: [.iso14443, .iso15693, .iso18092],
            delegate: self,
            queue: nil
        )
        newSession.alertMessage = "Hold your iPhone near the NFC card or tag."
        session = newSession
        newSession.begin()
    }

    private func finish(_ result: NFCScanResult) {
        latestResult = result
        history.insert(result, at: 0)
        status = "Scan complete"
        isScanning = false
        session?.alertMessage = "Tag inspection complete."
        session?.invalidate()
        session = nil
    }

    private func fail(_ message: String) {
        status = message
        isScanning = false
        session?.invalidate(errorMessage: message)
        session = nil
    }

    private func inspect(_ tag: NFCTag, in session: NFCTagReaderSession) {
        let technology: String
        let identifier: String
        let ndefTag: NFCNDEFTag?

        switch tag {
        case .miFare(let value):
            technology = "MIFARE / ISO 14443"
            identifier = value.identifier.map { String(format: "%02X", $0) }.joined(separator: " ")
            ndefTag = value
        case .iso7816(let value):
            technology = "ISO 7816"
            identifier = value.identifier.map { String(format: "%02X", $0) }.joined(separator: " ")
            ndefTag = value
        case .iso15693(let value):
            technology = "ISO 15693"
            identifier = value.identifier.map { String(format: "%02X", $0) }.joined(separator: " ")
            ndefTag = value
        case .feliCa(let value):
            technology = "FeliCa"
            identifier = value.currentIDm.map { String(format: "%02X", $0) }.joined(separator: " ")
            ndefTag = value
        @unknown default:
            fail("Unsupported NFC tag technology.")
            return
        }

        session.connect(to: tag) { [weak self] error in
            guard let self else { return }
            if let error {
                Task { @MainActor in self.fail("Connection failed: \(error.localizedDescription)") }
                return
            }
            guard let ndefTag else {
                Task { @MainActor in
                    self.finish(NFCScanResult(
                        technology: technology,
                        identifier: identifier,
                        details: "Tag detected. Detailed access credentials are not read.",
                        ndefSummary: "NDEF interface unavailable."
                    ))
                }
                return
            }
            ndefTag.queryNDEFStatus { status, capacity, error in
                let summary: String
                if let error {
                    summary = "NDEF status unavailable: \(error.localizedDescription)"
                } else {
                    switch status {
                    case .notSupported:
                        summary = "NDEF not supported"
                    case .readOnly:
                        summary = "NDEF read-only · capacity \(capacity) bytes"
                    case .readWrite:
                        summary = "NDEF read/write · capacity \(capacity) bytes"
                    case .unknown:
                        summary = "NDEF status unknown"
                    @unknown default:
                        summary = "NDEF status unavailable"
                    }
                }

                guard error == nil, status != .notSupported else {
                    Task { @MainActor in
                        self.finish(NFCScanResult(
                            technology: technology,
                            identifier: identifier,
                            details: "Tag detected. This inspector does not extract protected access credentials or keys.",
                            ndefSummary: summary
                        ))
                    }
                    return
                }

                ndefTag.readNDEF { messages, readError in
                    let recordsText: String
                    if let readError {
                        recordsText = "NDEF read failed: \(readError.localizedDescription)"
                    } else if let messages, !messages.isEmpty {
                        recordsText = messages.enumerated().map { index, message in
                            "Message \(index + 1): \(message.records.count) record(s)"
                        }.joined(separator: "\n")
                    } else {
                        recordsText = "No NDEF messages found"
                    }
                    Task { @MainActor in
                        self.finish(NFCScanResult(
                            technology: technology,
                            identifier: identifier.isEmpty ? "Not exposed by this tag" : identifier,
                            details: "Tag detected. Protected access credentials are not read, copied, or emulated.",
                            ndefSummary: summary + "\n" + recordsText
                        ))
                    }
                }
            }
        }
    }
}

extension NFCManager: NFCTagReaderSessionDelegate {
    nonisolated func tagReaderSessionDidBecomeActive(_ session: NFCTagReaderSession) {}

    nonisolated func tagReaderSession(_ session: NFCTagReaderSession, didInvalidateWithError error: Error) {
        Task { @MainActor in
            self.isScanning = false
            if let nfcError = error as? NFCReaderError,
               nfcError.code == .readerSessionInvalidationErrorUserCanceled {
                self.status = "Scan cancelled"
            } else if self.latestResult == nil {
                self.status = error.localizedDescription
            }
            self.session = nil
        }
    }

    nonisolated func tagReaderSession(_ session: NFCTagReaderSession, didDetect tags: [NFCTag]) {
        guard let tag = tags.first else { return }
        if tags.count > 1 {
            session.alertMessage = "More than one tag detected. Present only one tag."
            session.restartPolling()
            return
        }
        Task { @MainActor in
            self.inspect(tag, in: session)
        }
    }
}
