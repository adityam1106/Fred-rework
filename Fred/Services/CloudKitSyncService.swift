import CloudKit
import Foundation

protocol CloudKitSyncServicing {
    func sync() async throws
}

struct CloudKitSyncService: CloudKitSyncServicing {
    private let container: CKContainer

    init(container: CKContainer = .default()) {
        self.container = container
    }

    func sync() async throws {
        _ = try await container.accountStatus()
    }
}
