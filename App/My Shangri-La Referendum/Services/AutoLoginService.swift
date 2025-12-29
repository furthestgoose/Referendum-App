//
//  AutoLoginService.swift
//  My Shangri-La Referendum
//
//  Created by Adam Byford on 15/12/2025.
//

import Foundation

// Singleton service to handle automatic login, token validation, and refresh.
class AutoLoginService {
    
    // Shared singleton instance
    static let shared = AutoLoginService()
    
    // Private initializer to enforce singleton
    private init() {}
    
    // Represents the possible login states
    enum LoginState {
        case notLoggedIn                       // User is not logged in
        case validToken(email: String, token: String, isAdmin: Bool)  // Valid JWT token exists
        case needsRefresh(email: String)       // Token missing or expired, needs refresh
    }
    
    // MARK: - Check Login State
    // Checks if the user is logged in and whether the stored token is valid
    func checkLoginState() async -> LoginState {
        // Ensure user is marked as logged in and we have an email
        guard TokenManager.shared.isLoggedIn(),
              let email = TokenManager.shared.getStoredEmail() else {
            return .notLoggedIn
        }
        
        // Check if a token exists
        guard let token = TokenManager.shared.getStoredToken() else {
            return .needsRefresh(email: email)
        }
        
        // Validate the token
        if TokenManager.shared.isTokenValid(token) {
            // Determine if user is an admin based on email
            let isAdmin = email.lowercased() == "ec@referendum.gov.sr"
            return .validToken(email: email, token: token, isAdmin: isAdmin)
        } else {
            return .needsRefresh(email: email)
        }
    }
    
    // MARK: - Refresh Token
    // Calls backend API to refresh an expired token
    func refreshToken(email: String, oldToken: String) async -> Result<String, Error> {
        // Construct the URL
        guard let url = URL(string: "http://localhost:8083/Voter/refresh-token") else {
            return .failure(NSError(domain: "", code: -1,
                                    userInfo: [NSLocalizedDescriptionKey: "Invalid URL"]))
        }
        
        // Prepare the JSON payload
        let payload: [String: String] = [
            "email": email,
            "token": oldToken
        ]
        
        guard let jsonData = try? JSONSerialization.data(withJSONObject: payload) else {
            return .failure(NSError(domain: "", code: -1,
                                    userInfo: [NSLocalizedDescriptionKey: "Failed to encode payload"]))
        }
        
        // Build the HTTP POST request
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = jsonData
        
        do {
            // Send request asynchronously
            let (data, response) = try await URLSession.shared.data(for: request)
            
            // Ensure we got an HTTP response
            guard let httpResponse = response as? HTTPURLResponse else {
                return .failure(NSError(domain: "", code: -1,
                                        userInfo: [NSLocalizedDescriptionKey: "Invalid response"]))
            }
            
            if httpResponse.statusCode == 200 {
                // Decode the JSON response to get the new token
                let refreshResponse = try JSONDecoder().decode(RefreshTokenResponse.self, from: data)
                return .success(refreshResponse.token)
            } else {
                return .failure(NSError(domain: "", code: httpResponse.statusCode,
                                        userInfo: [NSLocalizedDescriptionKey: "Failed to refresh token"]))
            }
        } catch {
            return .failure(error)
        }
    }
    
    // MARK: - Response Struct
    // Represents the JSON response from the refresh-token API
    struct RefreshTokenResponse: Codable {
        let token: String
    }
}

