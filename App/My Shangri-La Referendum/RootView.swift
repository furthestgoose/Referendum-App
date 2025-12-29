import SwiftUI

struct RootView: View {
    // Access the shared authentication controller from the environment
    @EnvironmentObject private var auth: AuthController

    var body: some View {
        Group {
            // Switch on the current authentication state
            switch auth.authState {
            case .checking:
                // Show a loading indicator while checking login state
                loadingView
            case .unauthenticated:
                // Show login/signup screen for unauthenticated users
                ContentView()
                    .environmentObject(auth) // Pass auth to ContentView as well
            case .user:
                // Show the main user home page
                HomePage(onRequireLogin: { auth.logout() })
            case .admin:
                // Show admin dashboard
                ECDashboard()
            }
        }
        .task {
            // Perform an async check for automatic login when the view appears
            await auth.checkAutoLogin()
        }
        .onChange(of: auth.authState) { oldValue, newValue in
            // This is triggered whenever the authState changes
            // Currently empty, but you could add analytics, logging, or side effects here
        }
    }

    // MARK: - Loading View
    private var loadingView: some View {
        VStack(spacing: 20) {
            ProgressView()
                .scaleEffect(1.5)             // Make the spinner bigger
            Text("Loading...")
                .font(.headline)
                .foregroundColor(.secondary)  // Use subtle text color
        }
    }
}

