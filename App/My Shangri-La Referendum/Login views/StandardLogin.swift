import SwiftUI
import SwiftData
import CryptoKit

struct StandardLogin: View {
    // Callback to notify parent when login succeeds
    var onLoginSuccess: (Bool) -> Void
    // MARK: - Form State
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var rememberMe: Bool = true
    
    @State private var isProcessing: Bool = false // Shows a spinner when login is in progress
    @State private var errorMessage: String? // Error message from server or validation
    
    @FocusState private var focusedField: Field? // Track focused text field
    enum Field { case email, password }
    
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    // MARK: - Body
    
    var body: some View {
        if isPad {
            iPadLayout
        } else {
            iPhoneLayout
        }
    }
    
    // MARK: - iPad Layout
    // Large screen layout with two panels: info + login card
    private var iPadLayout: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [Color.accentColor.opacity(0.1), Color.accentColor.opacity(0.05)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            HStack(spacing: 60) {
                // Left side - Welcome content
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Welcome Back")
                            .font(.system(size: 48, weight: .bold))
                        
                        Text("My Shangri-La Referendum")
                            .font(.title2)
                            .foregroundColor(.secondary)
                    }
                    
                    VStack(alignment: .leading, spacing: 16) {
                        FeatureRow(icon: "checkmark.shield.fill", text: "Secure Authentication")
                        FeatureRow(icon: "lock.fill", text: "Encrypted Data")
                        FeatureRow(icon: "person.badge.shield.checkmark.fill", text: "Verified Identity")
                    }
                    .padding(.top, 32)
                }
                .frame(maxWidth: 400)
                .padding(.leading, 60)
                
                // Right side - Login card
                VStack(spacing: 24) {
                    Text("Sign In")
                        .font(.title).bold()
                    
                    Text("Sign in with your registered email and password")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                    
                    VStack(spacing: 20) {
                        // Email Field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Email")
                                .font(.headline)
                            
                            TextField("you@example.com", text: $email)
                                .keyboardType(.emailAddress)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .textFieldStyle(.roundedBorder)
                                .focused($focusedField, equals: .email)
                                .submitLabel(.next)
                                .onSubmit { focusedField = .password }
                        }
                        
                        // Password Field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Password")
                                .font(.headline)
                            
                            SecureField("Your password", text: $password)
                                .textFieldStyle(.roundedBorder)
                                .focused($focusedField, equals: .password)
                                .submitLabel(.go)
                                .onSubmit { attemptLogin() }
                        }
                        
                        // Remember Me Toggle
                        Toggle(isOn: $rememberMe) {
                            Text("Remember me")
                                .font(.subheadline)
                        }
                        
                        // Error Message
                        if let errorMessage, !errorMessage.isEmpty {
                            HStack(spacing: 8) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundColor(.red)
                                Text(errorMessage)
                                    .foregroundColor(.red)
                                    .font(.caption)
                            }
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(8)
                        }
                        
                        // Sign In Button
                        Button(action: attemptLogin) {
                            HStack {
                                if isProcessing { ProgressView().tint(.white) }
                                Text(isProcessing ? "Signing In..." : "Sign In")
                                    .font(.headline)
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(isFormValid ? Color.accentColor : Color.gray)
                            .cornerRadius(10)
                        }
                        .disabled(!isFormValid || isProcessing)
                    }
                }
                .frame(width: 420)
                .padding(40)
                .background(Color(uiColor: .systemBackground))
                .cornerRadius(20)
                .shadow(color: Color.black.opacity(0.1), radius: 20, x: 0, y: 10)
                .padding(.trailing, 60)
            }
        }
    }
    
    // MARK: - iPhone Layout
    // Scrollable single-column layout for smaller screens
    private var iPhoneLayout: some View {
        ScrollView {
            VStack(spacing: 20) {
                
                // Header
                Text("Welcome Back")
                    .font(.largeTitle).bold()
                    .padding(.top, 24)
                
                Text("Sign in with your registered email and password")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                
                // Email Field
                VStack(alignment: .leading, spacing: 8) {
                    Text("Email")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    TextField("you@example.com", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .textFieldStyle(.roundedBorder)
                        .padding(.horizontal)
                        .focused($focusedField, equals: .email)
                        .submitLabel(.next)
                        .onSubmit { focusedField = .password }
                }
                
                
                // Password Field
                VStack(alignment: .leading, spacing: 8) {
                    Text("Password")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    SecureField("Your password", text: $password)
                        .textFieldStyle(.roundedBorder)
                        .padding(.horizontal)
                        .focused($focusedField, equals: .password)
                        .submitLabel(.go)
                        .onSubmit { attemptLogin() }
                }
                
                
                // Remember Me Toggle
                Toggle(isOn: $rememberMe) {
                    Text("Remember me")
                        .font(.subheadline)
                }
                .padding(.horizontal)
                
                
                // Error Message
                if let errorMessage, !errorMessage.isEmpty {
                    HStack(spacing: 8) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.red)
                        Text(errorMessage)
                            .foregroundColor(.red)
                            .font(.caption)
                    }
                    .padding()
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(8)
                    .padding(.horizontal)
                }
                
                
                // Sign In Button
                Button(action: attemptLogin) {
                    HStack {
                        if isProcessing { ProgressView().tint(.white) }
                        Text(isProcessing ? "Signing In..." : "Sign In")
                            .font(.headline)
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(isFormValid ? Color.accentColor : Color.gray)
                    .cornerRadius(10)
                }
                .padding(.horizontal)
                .disabled(!isFormValid || isProcessing)
                
                Spacer(minLength: 20)
            }
            .padding(.vertical)
        }
    }
    // MARK: - Helpers
    private var isPad: Bool {
        horizontalSizeClass == .regular
    }
    
    private var isFormValid: Bool {
        !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !password.isEmpty
    }
    
    // Trigger login attempt
    private func attemptLogin() {
        errorMessage = nil
        guard isFormValid else { return }
        
        loginVoter(email: email, password: password)
    }
    // MARK: - Networking
    // Performs login request to backend
    private func loginVoter(email: String, password: String) {
        
        guard let url = URL(string: "http://localhost:8083/Voter/login") else {
            errorMessage = "Invalid server URL"
            return
        }
        
        let payload: [String: String] = [
            "voterEmail": email,
            "password": password
        ]
        
        guard let jsonData = try? JSONSerialization.data(withJSONObject: payload) else {
            errorMessage = "Failed to encode login data"
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = jsonData
        
        isProcessing = true
        errorMessage = nil
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                self.isProcessing = false
            }
            
            if let error = error {
                DispatchQueue.main.async {
                    self.errorMessage = "Network error: \(error.localizedDescription)"
                }
                return
            }
            
            guard let data = data, let httpResponse = response as? HTTPURLResponse else {
                DispatchQueue.main.async {
                    self.errorMessage = "Invalid server response"
                }
                return
            }
            // MARK: - Handle server response
            
            DispatchQueue.main.async {
                switch httpResponse.statusCode {
                case 200:
                    do {
                        let loginResponse = try JSONDecoder().decode(LoginResponse.self, from: data)
                        
                        // Save token and login info securely
                        TokenManager.shared.saveLogin(
                            email: loginResponse.voterEmail,
                            token: loginResponse.token,
                            rememberMe: self.rememberMe
                        )
                        
                        // Check if admin
                        let isAdmin = loginResponse.voterEmail.lowercased() == "ec@referendum.gov.sr"
                        
                        
                        // Notify parent view / AuthController
                        self.onLoginSuccess(isAdmin)
                        
                        
                    } catch {
                        self.errorMessage = "Failed to parse server response: \(error.localizedDescription)"
                    }
                case 400:
                    if let msg = try? JSONDecoder().decode([String: String].self, from: data),
                       let message = msg["message"] {
                        self.errorMessage = message
                    } else {

                        self.errorMessage = "Invalid login credentials"
                    }
                default:
                    self.errorMessage = "Unexpected error: \(httpResponse.statusCode)"
                }
            }

        }.resume()
    }
    
    // MARK: - Response model
    struct LoginResponse: Codable {
        let voterEmail: String
        let fullname: String?
        let dob: String?
        let ssc: String
        let token: String
    }
}
