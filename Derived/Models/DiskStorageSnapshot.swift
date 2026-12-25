import Foundation

nonisolated struct DiskStorageSnapshot: Equatable, Sendable {
    let totalBytes: Int64
    let availableBytes: Int64

    var usedBytes: Int64 {
        max(0, totalBytes - availableBytes)
    }

    var usedFraction: Double {
        guard totalBytes > 0 else { return 0 }
        return min(1, max(0, Double(usedBytes) / Double(totalBytes)))
    }
}

extension DiskStorageSnapshot {
    func afterRemoving(_ verifiedBytes: Int64) -> Self {
        let reclaimed = min(usedBytes, max(0, verifiedBytes))
        return Self(totalBytes: totalBytes, availableBytes: availableBytes + reclaimed)
    }
}
