import SwiftUI
import Combine

// The main authentication controller for the app.
// Manages the authentication state, login, logout, and automatic login on app launch.
@MainActor
final class AuthController: ObservableObject {
    
    // Represents the different authentication states in the app
    enum AuthState {
        case checking          // App is checking if user is logged in (auto-login)
        case unauthenticated   // User is not logged in
        case user              // Regular user logged in
        case admin             // Admin user logged in
    }

    // Published property that views can observe to update UI based on auth state
    @Published var authState: AuthState = .checking

    // MARK: - Handle login success
    // Call this when login succeeds to update the auth state
    // - Parameter isAdmin: Boolean indicating if the logged-in user is an admin
    func handleLoginSuccess(isAdmin: Bool) {
        // Animate the transition
        withAnimation {
            self.authState = isAdmin ? .admin : .user
        }
    }

    // MARK: - Logout
    // Logs the user out by clearing saved tokens and updating state
    func logout() {
        // Clear all saved login information
        TokenManager.shared.clearLogin()
        
        withAnimation {
            self.authState = .unauthenticated
        }
    }

    // MARK: - Automatic login on app launch
    // Checks if there’s a stored token and logs the user in automatically
    func checkAutoLogin() async {
        // Only check if we’re still in the “checking” state
        guard authState == .checking else {
            return
        }

        // Use AutoLoginService to determine current login state
        let loginState = await AutoLoginService.shared.checkLoginState()

        switch loginState {
        case .notLoggedIn:
            // No login info available, user needs to log in
            withAnimation { authState = .unauthenticated }

        case .validToken(_, _, let isAdmin):
            // Token is valid, update auth state based on admin flag
            withAnimation { authState = isAdmin ? .admin : .user }

        case .needsRefresh(let email):
            // Token is missing or expired, attempt to refresh it
            if let oldToken = TokenManager.shared.getStoredToken(),
               case .success(let newToken) = await AutoLoginService.shared.refreshToken(email: email, oldToken: oldToken) {

                // Save the new token while respecting the rememberMe preference
                let rememberMe = TokenManager.shared.shouldRememberLogin()
                TokenManager.shared.saveLogin(email: email, token: newToken, rememberMe: rememberMe)

                let isAdmin = email.lowercased() == "ec@referendum.gov.sr"
                withAnimation { authState = isAdmin ? .admin : .user }

            } else {
                // Token refresh failed, force logout
                TokenManager.shared.clearLogin()
                withAnimation { authState = .unauthenticated }
            }
        }
    }
}

