import Foundation
import Observation
import WatchConnectivity

/// Syncs Best Score, Space Cocktails, Star Dust, Equipped Pre-Flight Drink, Ship Skin,
/// Daily Best Scores, and Live Watch -> iPhone Run Handoffs via WatchConnectivity.
@MainActor
@Observable
public final class WatchSyncManager: NSObject {
    public private(set) var pendingHandoff: RunHandoffSnapshot?
    public private(set) var lastHandoffSentAt: Date?

    private weak var store: PersistenceStore?

    public init(store: PersistenceStore) {
        self.store = store
        super.init()

        if WCSession.isSupported() {
            let session = WCSession.default
            session.delegate = self
            session.activate()
        }

        store.onProgressChanged = { [weak self] in
            self?.pushStoreState()
        }
    }

    public func pushStoreState() {
        guard WCSession.isSupported(), let store else { return }
        let session = WCSession.default
        guard session.activationState == .activated else { return }
        #if os(iOS)
        guard session.isPaired, session.isWatchAppInstalled else { return }
        #endif
        try? session.updateApplicationContext(store.syncDictionary())
    }

    /// Sends an active Apple Watch Scout Run snapshot so the player can seamlessly continue on iPhone Duo.
    public func sendRunHandoff(_ snapshot: RunHandoffSnapshot) {
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        guard session.activationState == .activated else { return }
        #if os(iOS)
        guard session.isPaired, session.isWatchAppInstalled else { return }
        #endif

        var payload = store?.syncDictionary() ?? [:]
        payload["handoff"] = snapshot.dictionary
        lastHandoffSentAt = Date()

        let encodedPayload = Self.encodePayload(payload)
        if session.isReachable {
            session.sendMessage(payload, replyHandler: nil, errorHandler: { _ in
                if let fallback = Self.decodePayload(encodedPayload) {
                    try? WCSession.default.updateApplicationContext(fallback)
                }
            })
        } else {
            try? session.updateApplicationContext(payload)
        }
    }

    public func clearPendingHandoff() {
        pendingHandoff = nil
    }

    private nonisolated static func encodePayload(_ payload: [String: Any]) -> Data? {
        try? PropertyListSerialization.data(fromPropertyList: payload, format: .binary, options: 0)
    }

    private nonisolated static func decodePayload(_ data: Data?) -> [String: Any]? {
        guard let data else { return nil }
        return (try? PropertyListSerialization.propertyList(from: data, format: nil)) as? [String: Any]
    }

    private func applyPayloadData(_ data: Data?) {
        guard let payload = Self.decodePayload(data) else { return }
        applyPayload(payload)
    }

    private func applyPayload(_ payload: [String: Any]) {
        store?.mergeRemote(payload: payload)

        #if os(iOS)
        if let handoffDict = payload["handoff"] as? [String: Any],
           let snapshot = RunHandoffSnapshot.from(dictionary: handoffDict) {
            // Only surface fresh handoffs (within the last 2 hours)
            if Date().timeIntervalSince1970 - snapshot.createdAt < 7200 {
                pendingHandoff = snapshot
            }
        }
        #endif
    }
}

extension WatchSyncManager: WCSessionDelegate {
    nonisolated public func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: Error?
    ) {
        if activationState == .activated {
            let contextData = Self.encodePayload(session.receivedApplicationContext)
            Task { @MainActor [weak self] in
                if let contextData {
                    self?.applyPayloadData(contextData)
                }
                self?.pushStoreState()
            }
        }
    }

    nonisolated public func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        let payloadData = Self.encodePayload(applicationContext)
        Task { @MainActor [weak self] in
            self?.applyPayloadData(payloadData)
        }
    }

    nonisolated public func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        let payloadData = Self.encodePayload(message)
        Task { @MainActor [weak self] in
            self?.applyPayloadData(payloadData)
        }
    }

    #if os(iOS)
    nonisolated public func sessionDidBecomeInactive(_ session: WCSession) {}
    nonisolated public func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }
    #endif
}
