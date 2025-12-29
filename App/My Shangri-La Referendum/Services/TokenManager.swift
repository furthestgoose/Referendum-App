//
//  TokenManager.swift
//  My Shangri-La Referendum
//
//  Created by Adam Byford on 15/12/2025.
//

import Foundation
import Security

// Singleton class to handle JWT tokens and user login persistence
class TokenManager {
    
    // Shared singleton instance
    static let shared = TokenManager()
    
    private let userDefaults = UserDefaults.standard
    
    // Keys for storing info in UserDefaults
    private let emailKey = "currentUserEmail"
    private let tokenKey = "authToken"
    private let isLoggedInKey = "isLoggedIn"
    private let rememberMeKey = "rememberMe"
    
    // Private initializer to enforce singleton
    private init() {}
    
    // MARK: - Save Login Info
    // Stores login info, optionally in Keychain if "remember me" is enabled
    func saveLogin(email: String, token: String, rememberMe: Bool) {
        userDefaults.set(email, forKey: emailKey)
        userDefaults.set(rememberMe, forKey: rememberMeKey)
        userDefaults.set(true, forKey: isLoggedInKey)
        
        if rememberMe {
            // Securely save token in Keychain
            saveToKeychain(token: token, forEmail: email)
        } else {
            // Save token temporarily in UserDefaults
            userDefaults.set(token, forKey: tokenKey)
        }
    }
    
    // MARK: - Get Stored Credentials
    func getStoredEmail() -> String? {
        return userDefaults.string(forKey: emailKey)
    }
    
    func getStoredToken() -> String? {
        guard let email = getStoredEmail() else { return nil }
        
        if shouldRememberLogin() {
            // Load token from Keychain if rememberMe is true
            return loadFromKeychain(forEmail: email)
        } else {
            return userDefaults.string(forKey: tokenKey)
        }
    }
    
    func shouldRememberLogin() -> Bool {
        return userDefaults.bool(forKey: rememberMeKey)
    }
    
    func isLoggedIn() -> Bool {
        return userDefaults.bool(forKey: isLoggedInKey)
    }
    
    // MARK: - Token Validation
    // Checks if a JWT token is still valid by decoding and verifying the expiration
    func isTokenValid(_ token: String) -> Bool {
        guard let payload = decodeJWT(token) else { return false }
        
        if let exp = payload["exp"] as? TimeInterval {
            let expirationDate = Date(timeIntervalSince1970: exp)
            return expirationDate > Date()
        }
        
        return false
    }
    
    // MARK: - Clear Login
    // Deletes stored credentials from UserDefaults and Keychain
    func clearLogin() {
        if let email = getStoredEmail() {
            deleteFromKeychain(forEmail: email)
        }
        
        userDefaults.removeObject(forKey: emailKey)
        userDefaults.removeObject(forKey: tokenKey)
        userDefaults.removeObject(forKey: isLoggedInKey)
        userDefaults.removeObject(forKey: rememberMeKey)
    }
    
    // MARK: - JWT Decoding
    // Decodes the payload of a JWT token (without verifying signature)
    private func decodeJWT(_ token: String) -> [String: Any]? {
        let segments = token.components(separatedBy: ".")
        guard segments.count > 1 else { return nil }
        
        var base64String = segments[1]
        // Pad base64 string if needed
        let remainder = base64String.count % 4
        if remainder > 0 {
            base64String = base64String.padding(
                toLength: base64String.count + 4 - remainder,
                withPad: "=",
                startingAt: 0
            )
        }
        
        guard let data = Data(base64Encoded: base64String),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }
        
        return json
    }
    
    // MARK: - Keychain Operations
    // Saves token securely to Keychain
    private func saveToKeychain(token: String, forEmail email: String) {
        let data = Data(token.utf8)
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: email,
            kSecAttrService as String: "com.referendum.authtoken",
            kSecValueData as String: data
        ]
        
        // Delete any existing item before adding
        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }
    
    // Loads token from Keychain for a given email
    private func loadFromKeychain(forEmail email: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: email,
            kSecAttrService as String: "com.referendum.authtoken",
            kSecReturnData as String: true
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        guard status == errSecSuccess,
              let data = result as? Data,
              let token = String(data: data, encoding: .utf8) else {
            return nil
        }
        
        return token
    }
    
    // Deletes token from Keychain for a given email
    private func deleteFromKeychain(forEmail email: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: email,
            kSecAttrService as String: "com.referendum.authtoken"
        ]
        
        SecItemDelete(query as CFDictionary)
    }
}

