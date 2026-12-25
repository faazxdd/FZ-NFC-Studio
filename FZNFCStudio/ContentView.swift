import SwiftUI

struct ContentView: View {
    @StateObject private var nfc = NFCManager()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    header
                    scanButton
                    statusCard
                    if let result = nfc.latestResult {
                        resultCard(result)
                    }
                    infoCard
                    if !nfc.history.isEmpty {
                        historySection
                    }
                }
                .padding(20)
            }
            .background(Color(red: 0.035, green: 0.045, blue: 0.065))
            .navigationBarHidden(true)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "wave.3.right")
                    .font(.system(size: 25, weight: .semibold))
                    .foregroundStyle(.mint)
                Text("FZ NFC STUDIO")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .tracking(2)
                    .foregroundStyle(.white)
                Spacer()
                Text("iOS")
                    .font(.caption.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.white.opacity(0.08), in: Capsule())
                    .foregroundStyle(.mint)
            }
            Text("NFC Tag Inspector")
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Text("Inspect supported NFC tags and access-card technologies.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.6))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 20)
    }

    private var scanButton: some View {
        Button {
            nfc.beginScan()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: nfc.isScanning ? "dot.radiowaves.left.and.right" : "wave.3.right")
                    .font(.system(size: 20, weight: .semibold))
                Text(nfc.isScanning ? "Scanning…" : "Scan NFC Tag")
                    .font(.headline)
                Spacer()
                Image(systemName: "arrow.up.right")
            }
            .foregroundStyle(Color.black)
            .padding(20)
            .background(Color.mint, in: RoundedRectangle(cornerRadius: 18))
        }
        .disabled(nfc.isScanning)
    }

    private var statusCard: some View {
        HStack(spacing: 12) {
            Circle().fill(nfc.isScanning ? .orange : .mint).frame(width: 9, height: 9)
            Text(nfc.status)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.85))
            Spacer()
        }
        .padding(16)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14))
    }

    private func resultCard(_ result: NFCScanResult) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionTitle("SCAN RESULT", icon: "checkmark.circle.fill")
            detailRow("Technology", result.technology)
            detailRow("Identifier", result.identifier)
            detailRow("NDEF", result.ndefSummary)
            Text(result.details)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.55))
                .padding(.top, 4)
        }
        .padding(18)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 18))
    }

    private var infoCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("SUPPORTED TECHNOLOGIES", icon: "info.circle")
            Text("ISO 14443 / MIFARE · ISO 15693 · FeliCa · NDEF, subject to iPhone and tag support.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.72))
            Text("125 kHz proximity cards are not NFC and cannot be read by the iPhone NFC reader.")
                .font(.caption)
                .foregroundStyle(.orange.opacity(0.9))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 18))
    }

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("RECENT SCANS", icon: "clock")
            ForEach(nfc.history) { item in
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.technology).font(.subheadline.bold()).foregroundStyle(.white)
                    Text(item.identifier).font(.caption.monospaced()).foregroundStyle(.white.opacity(0.55))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(14)
                .background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    private func sectionTitle(_ title: String, icon: String) -> some View {
        Label(title, systemImage: icon)
            .font(.caption.bold())
            .tracking(1)
            .foregroundStyle(.mint)
    }

    private func detailRow(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title.uppercased())
                .font(.caption2.bold())
                .tracking(1)
                .foregroundStyle(.white.opacity(0.45))
            Text(value)
                .font(.subheadline)
                .foregroundStyle(.white)
                .textSelection(.enabled)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
