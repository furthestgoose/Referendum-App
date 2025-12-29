import SwiftUI

// MARK: - App Entry Point
@main
struct MyApp: App {
    // Instantiate a shared AuthController as a state object
    // This makes it observable across all views
    @StateObject private var authController = AuthController()
    
    var body: some Scene {
        // The main window scene of the app
        WindowGroup {
            // Root view of the app
            RootView()
            // Pass the authController into the environment so any child view can access it
                .environmentObject(authController)
        }
    }
}

