//
//  finoApp.swift
//  fino
//

import SwiftUI
import SwiftData

@main
struct finoApp: App {
    @State private var dbError: Bool = false
    
    var sharedModelContainer: ModelContainer? = {
        let schema = Schema([
            Transaction.self,
            Goal.self,
        ])
        
        let url = URL.documentsDirectory.appending(path: "fino_v2.sqlite")
        let modelConfiguration = ModelConfiguration(schema: schema, url: url)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            print("Failed to start ModelContainer: \(error)")
            return nil
        }
    }()

    var body: some Scene {
        WindowGroup {
            if let container = sharedModelContainer, !dbError {
                ContentView()
                    .onAppear {
                        DataManager.seedIfNeeded(context: container.mainContext)
                    }
                    .modelContainer(container)
            } else {
                ErrorCardView(errorTarget: "Local Database") {
                    // Wipe the db URL
                    let url = URL.documentsDirectory.appending(path: "fino_v2.sqlite")
                    try? FileManager.default.removeItem(at: url)
                    
                    // Exit app forcefully to restart (as recreating container on the fly in SwiftUI can be flaky)
                    // Haptic feedback
                    HapticManager.shared.notification(type: .warning)
                    exit(0)
                }
            }
        }
    }
}
