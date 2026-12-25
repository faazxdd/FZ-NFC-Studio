import Foundation

struct NFCScanResult: Identifiable {
    let id = UUID()
    let scannedAt = Date()
    let technology: String
    let identifier: String
    let details: String
    let ndefSummary: String
}
