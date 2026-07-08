import SwiftUI
import SwiftData

@main
struct MemoryCapsuleApp: App {
    @State private var navigateToCapsuleID: UUID?
    
    var body: some Scene {
        WindowGroup {
            ContentView(navigateToCapsuleID: $navigateToCapsuleID)
                .preferredColorScheme(.dark)
                .onOpenURL { url in
                    handleDeepLink(url)
                }
        }
        .modelContainer(TimeCapsule.makeSharedContainer())
    }
    
    // MARK: - Deep Link Handling
    
    private func handleDeepLink(_ url: URL) {
        guard url.scheme == "memorycapsule" else { return }
        
        switch url.host {
        case "capsule":
            if let idString = url.pathComponents.last,
               let uuid = UUID(uuidString: idString) {
                navigateToCapsuleID = uuid
            }
        case "memory":
            if let idString = url.pathComponents.last,
               let _ = UUID(uuidString: idString) {
                // Memory deep link — could expand later
            }
        default:
            break
        }
    }
}
