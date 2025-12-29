import SwiftUI

struct ContentView: View {
    // Access the shared authentication controller from the environment
    @EnvironmentObject private var auth: AuthController
    
    var body: some View {
        // Use a TabView to switch between Sign Up and Login screens
        TabView {
            
            // MARK: - Sign Up Tab
            SignUp()
                .tabItem {
                    Label("Sign Up", systemImage: "person.badge.plus")
                }
            
            // MARK: - Login Tab
            StandardLogin(
                onLoginSuccess: { isAdmin in
                    // Callback when login succeeds
                    // Pass the result to the auth controller to update auth state
                    auth.handleLoginSuccess(isAdmin: isAdmin)
                }
            )
            .tabItem {
                Label("Login", systemImage: "arrow.right.to.line.circle")
            }
        }
    }
}

