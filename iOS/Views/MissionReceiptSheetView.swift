import SwiftUI
import UniformTypeIdentifiers
#if os(iOS)
import UIKit
#endif

private struct BarTabPNGExport: Transferable, Sendable {
    let data: Data

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .png) { item in
            item.data
        }
    }
}

/// Thermal-paper pixel "Bar Tab" receipt card rendered live in the sheet AND off-screen via `ImageRenderer`
/// for crisp PNG export to iMessage / AirDrop.
@MainActor
public struct BarTabReceiptCardView: View {
    public let receipt: MissionReceipt

    public init(receipt: MissionReceipt) {
        self.receipt = receipt
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 11) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("PEW PEW SPACE SHOOT SHOOT")
                        .font(.system(.caption, design: .monospaced).weight(.black))
                        .foregroundStyle(.black)
                    Text("\(receipt.trophySystem == .elements ? "OFFICIAL LAB TAB" : "OFFICIAL BAR TAB") · \(receipt.dateLabel)")
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .foregroundStyle(.black.opacity(0.6))
                }
                Spacer()
                Circle()
                    .fill(LEDChannel.red.color)
                    .frame(width: 10, height: 10)
            }

            dashedRule

            receiptRow("MODE", receipt.mode.label)
            receiptRow("DIFFICULTY", receipt.difficulty.displayName)
            receiptRow("DARE SEED", receipt.dareCode)
            receiptRow("SHIP CHASSIS", receipt.shipSkin.name)
            receiptRow(
                receipt.fusionName != nil ? "FUSION MIX" : receipt.trophySystem.preFlightLabel,
                receipt.fusionName
                    ?? receipt.equippedCocktail?.displayShortName(for: receipt.trophySystem)
                    ?? (receipt.trophySystem == .elements ? "RAW HULL" : "SOBER FLIGHT")
            )

            dashedRule

            receiptRow("WAVE REACHED", "LV \(String(format: "%02d", receipt.wave))")
            receiptRow("FINAL SCORE", "\(receipt.score)")
            receiptRow("BEST RECORD", "\(receipt.bestScore)")
            receiptRow("OVERDRIVES", "\(receipt.bestOverdriveCount)")
            receiptRow("GRAZES", "\(receipt.grazes)")
            receiptRow("STAR DUST", "+\(receipt.starDustEarned) ★")
            receiptRow("EARTH APPROVAL", "\(receipt.earthApproval)%")
            receiptRow(
                "ACTIVE MODS",
                receipt.mods.isEmpty
                    ? "NONE"
                    : receipt.mods.map { $0.shortTag }.joined(separator: " · ")
            )
            receiptRow(
                receipt.trophySystem == .elements ? "TOP UNIT" : "TOP DRINK",
                highestTrophyLabel
            )

            dashedRule

            VStack(alignment: .center, spacing: 5) {
                Text("EARTH NEWS")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundStyle(LEDChannel.red.color)
                Text("\"\(receipt.earthHeadline)\"")
                    .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                    .foregroundStyle(.black.opacity(0.84))
                    .multilineTextAlignment(.center)
                Text(receipt.pilotRank)
                    .font(.system(.headline, design: .monospaced).weight(.black))
                    .foregroundStyle(.black)
                    .padding(.top, 2)
                Text("||| | || ||| | ||| || | |||")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundStyle(.black.opacity(0.55))
                    .tracking(1.5)
                    .padding(.top, 2)
                Text("SEED: \(receipt.dareCode)")
                    .font(.system(size: 9, weight: .semibold, design: .monospaced))
                    .foregroundStyle(.black.opacity(0.5))
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 4)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color(red: 0.95, green: 0.95, blue: 0.93))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(Color.white.opacity(0.25), lineWidth: 1)
        )
    }

    private var highestTrophyLabel: String {
        guard let top = receipt.highestEarnedDrink else {
            return "NONE (KEEP SHOOTING)"
        }
        let name = top.displayShortName(for: receipt.trophySystem)
        return receipt.drinksEarnedThisRun.count > 1
            ? "\(name) (×\(receipt.drinksEarnedThisRun.count))"
            : name
    }

    private var dashedRule: some View {
        Rectangle()
            .fill(Color.clear)
            .frame(height: 1)
            .overlay(
                Rectangle()
                    .stroke(Color.black.opacity(0.28), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
            )
    }

    private func receiptRow(_ label: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(label)
                .font(.system(size: 11, design: .monospaced))
                .foregroundStyle(.black.opacity(0.62))
            Spacer()
            Text(value)
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundStyle(.black)
                .multilineTextAlignment(.trailing)
        }
    }
}

/// Shareable Nothing-OS dot-matrix thermal "Bar Tab" Mission Receipt presented after Game Over.
public struct MissionReceiptSheetView: View {
    public let receipt: MissionReceipt
    @Environment(\.dismiss) private var dismiss

    @State private var pngExport: BarTabPNGExport?
    @State private var pngPreviewImage: Image?
    @State private var copiedTextToast: Bool = false

    public init(receipt: MissionReceipt) {
        self.receipt = receipt
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    BarTabReceiptCardView(receipt: receipt)

                    if let export = pngExport, let preview = pngPreviewImage {
                        ShareLink(
                            item: export,
                            preview: SharePreview("Pew Pew Bar Tab · \(receipt.dareCode)", image: preview)
                        ) {
                            Label("SHARE BAR TAB PNG", systemImage: "photo.on.rectangle.angled")
                                .font(.system(.caption, design: .monospaced).weight(.black))
                                .foregroundStyle(.black)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Capsule().fill(Color.white))
                        }
                    } else {
                        ShareLink(item: receipt.formattedShareText()) {
                            Label("SHARE BAR TAB RECEIPT", systemImage: "square.and.arrow.up")
                                .font(.system(.caption, design: .monospaced).weight(.black))
                                .foregroundStyle(.black)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Capsule().fill(Color.white))
                        }
                    }

                    HStack(spacing: 10) {
                        Button {
                            #if os(iOS)
                            UIPasteboard.general.string = receipt.formattedShareText()
                            #endif
                            copiedTextToast = true
                            Task { @MainActor in
                                try? await Task.sleep(nanoseconds: 1_800_000_000)
                                copiedTextToast = false
                            }
                        } label: {
                            Label(
                                copiedTextToast ? "COPIED!" : "COPY TEXT",
                                systemImage: copiedTextToast ? "checkmark" : "doc.on.doc"
                            )
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Capsule().fill(Color.white.opacity(0.12)))
                            .overlay(Capsule().strokeBorder(Color.white.opacity(0.24), lineWidth: 1))
                        }
                        .buttonStyle(.plain)

                        ShareLink(item: receipt.formattedShareText()) {
                            Label("SHARE TEXT", systemImage: "text.quote")
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Capsule().fill(Color.white.opacity(0.12)))
                                .overlay(Capsule().strokeBorder(Color.white.opacity(0.24), lineWidth: 1))
                        }
                    }
                }
                .padding(18)
            }
            .background(Color(red: 0.04, green: 0.04, blue: 0.04).ignoresSafeArea())
            .navigationTitle("BAR TAB RECEIPT")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("DONE") { dismiss() }
                        .font(.system(.caption, design: .monospaced).weight(.bold))
                }
            }
            .onAppear {
                renderPNGIfNeeded()
            }
        }
        .preferredColorScheme(.dark)
    }

    @MainActor
    private func renderPNGIfNeeded() {
        guard pngExport == nil else { return }
        #if os(iOS)
        let card = BarTabReceiptCardView(receipt: receipt)
            .frame(width: 340)
            .padding(16)
            .background(Color(red: 0.04, green: 0.04, blue: 0.04))
        let renderer = ImageRenderer(content: card)
        renderer.scale = 3.0
        if let uiImage = renderer.uiImage, let data = uiImage.pngData() {
            pngExport = BarTabPNGExport(data: data)
            pngPreviewImage = Image(uiImage: uiImage)
        }
        #endif
    }
}
