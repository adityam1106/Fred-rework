import SwiftData
import SwiftUI

@main
struct FredApp: App {
    @State private var appModel = FredAppModel()

    private let modelContainer: ModelContainer

    init() {
        do {
            modelContainer = try FredModelContainerFactory.makePersistentContainer()
        } catch {
            assertionFailure("Falling back to in-memory SwiftData store: \(error.localizedDescription)")
            modelContainer = FredModelContainerFactory.makeInMemoryContainer()
        }
    }

    var body: some Scene {
        WindowGroup {
            FredRootView(appModel: appModel)
                .task {
                    await appModel.load(
                        repository: SwiftDataFredRepository(modelContext: modelContainer.mainContext)
                    )
                }
        }
        .modelContainer(modelContainer)
    }
}
