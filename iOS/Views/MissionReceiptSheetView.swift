import SwiftUI

/// Shareable Nothing-OS dot-matrix thermal "Mission Receipt" card presented after Game Over.
public struct MissionReceiptSheetView: View {
    public let receipt: MissionReceipt
    @Environment(\.dismiss) private var dismiss

    public init(receipt: MissionReceipt) {
        self.receipt = receipt
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    // Dot-Matrix Thermal Receipt Card
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("PEW PEW SPACE SHOOT SHOOT")
                                    .font(.system(.caption, design: .monospaced).weight(.bold))
                                    .foregroundStyle(.black)
                                Text("OFFICIAL MISSION RECEIPT · \(receipt.dateLabel)")
                                    .font(.system(size: 10, design: .monospaced))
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
                        receiptRow("DARE CODE", receipt.dareCode)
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
                        receiptRow("STAR DUST", "+\(receipt.starDustEarned) ★")
                        receiptRow("EARTH APPROVAL", "\(receipt.earthApproval)%")
                        receiptRow(
                            receipt.trophySystem == .elements ? "UNITS MINED" : "DRINKS POURED",
                            receipt.drinksEarnedThisRun.isEmpty
                                ? "0 (TRY HARDER)"
                                : receipt.drinksEarnedThisRun.map { $0.displayShortName(for: receipt.trophySystem) }.joined(separator: ", ")
                        )

                        dashedRule

                        VStack(alignment: .center, spacing: 5) {
                            Text("EARTH NEWS")
                                .font(.system(size: 9, weight: .bold, design: .monospaced))
                                .foregroundStyle(LEDChannel.red.color)
                            Text("\"\(receipt.earthHeadline)\"")
                                .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                                .foregroundStyle(.black.opacity(0.82))
                                .multilineTextAlignment(.center)
                            Text(receipt.pilotRank)
                                .font(.system(.headline, design: .monospaced).weight(.black))
                                .foregroundStyle(.black)
                                .padding(.top, 2)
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

                    ShareLink(item: receipt.formattedShareText()) {
                        Label("SHARE MISSION RECEIPT", systemImage: "square.and.arrow.up")
                            .font(.system(.caption, design: .monospaced).weight(.bold))
                            .foregroundStyle(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Capsule().fill(Color.white))
                    }
                }
                .padding(18)
            }
            .background(Color(red: 0.04, green: 0.04, blue: 0.04).ignoresSafeArea())
            .navigationTitle("MISSION RECEIPT")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("DONE") { dismiss() }
                        .font(.system(.caption, design: .monospaced).weight(.bold))
                }
            }
        }
        .preferredColorScheme(.dark)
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
