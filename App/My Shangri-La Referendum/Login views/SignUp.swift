import SwiftUI
import SwiftData
import CryptoKit

// First stage of the voter registration flow
// Collects basic user information: email, name, date of birth, and password
struct SignUp: View {
    // MARK: - Environment Properties
    
    // SwiftData context for potential data persistence
    @Environment(\.modelContext) private var modelContext
    
    // Detects if device is iPad or iPhone based on horizontal size class
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    
    // MARK: - Form Input State
    
    // User's email address
    @State private var email: String = ""
    
    // User's full name (first and last required)
    @State private var fullName: String = ""
    
    // User's date of birth, defaults to 18 years ago
    @State public var dateOfBirth: Date = {
        let calendar = Calendar.current
        return calendar.date(byAdding: .year, value: -18, to: Date()) ?? Date()
    }()
    
    // Acceptable date range for date of birth (1900 to today)
    private let dateRange: ClosedRange<Date> = {
        let calendar = Calendar.current
        let start = calendar.date(from: DateComponents(year: 1900, month: 1, day: 1)) ?? Date()
        let end = Date()
        return start...end
    }()
    
    // User's chosen password
    @State private var password: String = ""
    
    // MARK: - UI State Management
    
    // Controls navigation to the second registration stage
    @State private var showingStage2 = false
    
    // Stores validated data to pass to stage 2
    @State private var registrationData: RegistrationData?
    
    // Loading state during email validation API call
    @State private var isValidatingEmail = false
    
    // Error message if email validation fails
    @State private var emailValidationError: String?
    
    // Controls visibility of password requirement checklist
    @State private var showPasswordRequirements = false
    
    // Controls visibility of name validation messages
    @State private var showNameRequirements = false
    
    // Current date reference
    private var now = Date()
    
    // MARK: - Validation Computed Properties
    
    // Basic email format validation (contains @ and .)
    private var isEmailValid: Bool {
        email.contains("@") && email.contains(".")
    }
    
    // Calculates the user's age from their date of birth
    private var userAge: Int {
        let calendar = Calendar.current
        let ageComponents = calendar.dateComponents([.year], from: dateOfBirth, to: Date())
        return ageComponents.year ?? 0
    }
    
    // Validates full name format
    // - Must be at least 2 characters
    // - Must contain a space (first and last name)
    // - Must contain at least 2 letters
    private var isNameValid: Bool {
        let trimmed = fullName.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.count >= 2 &&
               trimmed.contains(" ") &&
               trimmed.filter({ $0.isLetter }).count >= 2
    }
    
    // Returns a list of name validation issues for user feedback
    private var nameValidationIssues: [String] {
        var issues: [String] = []
        let trimmed = fullName.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmed.count < 2 {
            issues.append("Name must be at least 2 characters")
        }
        if !trimmed.contains(" ") {
            issues.append("Please enter your full name (first and last)")
        }
        if trimmed.filter({ $0.isLetter }).count < 2 {
            issues.append("Name must contain at least 2 letters")
        }
        
        return issues
    }
    
    // MARK: Password Validation Rules
    
    // Password must be at least 8 characters
    private var hasMinLength: Bool { password.count >= 8 }
    
    // Password must contain at least one uppercase letter
    private var hasUppercase: Bool { password.contains(where: { $0.isUppercase }) }
    
    // Password must contain at least one lowercase letter
    private var hasLowercase: Bool { password.contains(where: { $0.isLowercase }) }
    
    // Password must contain at least one number
    private var hasNumber: Bool { password.contains(where: { $0.isNumber }) }
    
    // Password must contain at least one special character
    private var hasSpecialChar: Bool { 
        password.contains(where: { "!@#$%^&*()_+-=[]{}|;:,.<>?".contains($0) }) 
    }
    
    // Overall password validation - all requirements must be met
    private var isPasswordValid: Bool {
        hasMinLength && hasUppercase && hasLowercase && hasNumber && hasSpecialChar
    }
    
    // User must be at least 18 years old to register
    private var isOldEnough: Bool {
        userAge >= 18
    }
    
    // Overall form validation - all fields must be valid
    private var isFormValid: Bool {
        isEmailValid && isNameValid && isPasswordValid && isOldEnough
    }
    
    // Determines if device is iPad based on size class
    private var isPad: Bool {
        horizontalSizeClass == .regular
    }
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            Group {
                // Use different layouts based on device type
                if isPad {
                    iPadLayout
                    StepIndicator(totalSteps: 2, currentStep: 1)
                        .padding(.bottom, 12)
                } else {
                    iPhoneLayout
                }
            }
            // Navigate to stage 2 when registrationData is set
            .navigationDestination(item: $registrationData) { data in
                SignUpStage2(registrationData: data)
            }
        }
    }
    
    // MARK: - iPad Layout
    
    // Two-column layout optimized for iPad with welcome panel and form
    private var iPadLayout: some View {
        ZStack {
            // Subtle green gradient background
            LinearGradient(
                gradient: Gradient(colors: [Color.green.opacity(0.1), Color.green.opacity(0.05)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            HStack(spacing: 60) {
                // MARK: Left Panel - Welcome Content
                VStack(alignment: .leading, spacing: 24) {
                    // Header section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Create Account")
                            .font(.system(size: 48, weight: .bold))
                        
                        Text("Join My Shangri-La Referendum")
                            .font(.title2)
                            .foregroundColor(.secondary)
                    }
                    
                    // Feature highlights
                    VStack(alignment: .leading, spacing: 16) {
                        SignUp_InfoRow(icon: "person.badge.plus.fill", text: "Quick Registration")
                        SignUp_InfoRow(icon: "checkmark.seal.fill", text: "Verified Voting Rights")
                        SignUp_InfoRow(icon: "hand.raised.fill", text: "Make Your Voice Heard")
                    }
                    .padding(.top, 32)
                }
                .frame(maxWidth: 400)
                .padding(.leading, 60)
                
                // MARK: Right Panel - Registration Form
                ScrollView {
                    VStack(spacing: 24) {
                        // Form header
                        Text("Register to Vote")
                            .font(.title).bold()
                        
                        Text("Complete the form to create your account")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                        
                        VStack(spacing: 16) {
                            // MARK: Email Field
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Email Address")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                    .foregroundColor(.secondary)
                                
                                TextField("your.email@example.com", text: $email)
                                    .textFieldStyle(CustomTextFieldStyle())
                                    .keyboardType(.emailAddress)
                                    .textInputAutocapitalization(.never)
                                    .autocorrectionDisabled(true)
                                    .onChange(of: email) { _ in
                                        // Clear error when user types
                                        emailValidationError = nil
                                    }
                                
                                // Display email validation error if present
                                if let error = emailValidationError {
                                    Text(error)
                                        .font(.caption)
                                        .foregroundColor(.red)
                                }
                            }
                            
                            // MARK: Full Name Field
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Full Name")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                    .foregroundColor(.secondary)
                                
                                TextField("John Doe", text: $fullName)
                                    .textFieldStyle(CustomTextFieldStyle())
                                    .textInputAutocapitalization(.words)
                                    .autocorrectionDisabled(true)
                                    .onChange(of: fullName) { _ in
                                        // Show requirements when user starts typing
                                        showNameRequirements = !fullName.isEmpty
                                    }
                                
                                // Display name validation issues
                                if showNameRequirements && !nameValidationIssues.isEmpty {
                                    VStack(alignment: .leading, spacing: 4) {
                                        ForEach(nameValidationIssues, id: \.self) { issue in
                                            HStack(spacing: 6) {
                                                Image(systemName: "exclamationmark.circle.fill")
                                                    .font(.caption)
                                                    .foregroundColor(.orange)
                                                Text(issue)
                                                    .font(.caption)
                                                    .foregroundColor(.orange)
                                            }
                                        }
                                    }
                                    .padding(.top, 4)
                                }
                            }
                            
                            // MARK: Date of Birth Field
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Date of Birth")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                    .foregroundColor(.secondary)
                                
                                DatePicker("", selection: $dateOfBirth, in: dateRange, displayedComponents: .date)
                                    .datePickerStyle(.compact)
                                    .labelsHidden()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding()
                                    .background(Color(.systemGray6))
                                    .cornerRadius(12)
                                
                                // Show age requirement error if under 18
                                if !isOldEnough {
                                    Text("You must be at least 18 years old to register (Current age: \(userAge))")
                                        .font(.caption)
                                        .foregroundColor(.red)
                                }
                            }
                            
                            // MARK: Password Field
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Password")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                    .foregroundColor(.secondary)
                                
                                SecureField("Create a strong password", text: $password)
                                    .textFieldStyle(CustomTextFieldStyle())
                                    .onChange(of: password) { _ in
                                        // Show requirements when user starts typing
                                        showPasswordRequirements = !password.isEmpty
                                    }
                                
                                // Display password requirements checklist
                                if showPasswordRequirements {
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text("Password Requirements:")
                                            .font(.caption)
                                            .fontWeight(.semibold)
                                            .foregroundColor(.secondary)
                                            .padding(.top, 4)
                                        
                                        PasswordRequirement(met: hasMinLength, text: "At least 8 characters")
                                        PasswordRequirement(met: hasUppercase, text: "One uppercase letter (A-Z)")
                                        PasswordRequirement(met: hasLowercase, text: "One lowercase letter (a-z)")
                                        PasswordRequirement(met: hasNumber, text: "One number (0-9)")
                                        PasswordRequirement(met: hasSpecialChar, text: "One special character (!@#$%^&*)")
                                    }
                                    .padding(.top, 4)
                                }
                            }
                            
                            // MARK: Continue Button
                            Button(action: {
                                validateAndProceed()
                            }) {
                                HStack {
                                    // Show loading spinner during email validation
                                    if isValidatingEmail {
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                            .scaleEffect(0.8)
                                        Text("Validating...")
                                    } else {
                                        Text("Continue")
                                            .fontWeight(.semibold)
                                        Image(systemName: "arrow.right")
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(isFormValid && !isValidatingEmail ? Color.green : Color.gray)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                            }
                            .disabled(!isFormValid || isValidatingEmail)
                            .padding(.top, 8)
                            
                            // Step indicator showing progress
                            StepIndicator(totalSteps: 2, currentStep: 1)
                                .padding(.bottom, 12)
                        }
                    }
                    .padding(40)
                }
                .frame(width: 480)
                .background(Color(uiColor: .systemBackground))
                .cornerRadius(20)
                .shadow(color: Color.black.opacity(0.1), radius: 20, x: 0, y: 10)
                .padding(.trailing, 60)
                .padding(.vertical, 40)
            }
        }
    }
    
    // MARK: - iPhone Layout
    
    // Single-column vertical layout optimized for iPhone
    private var iPhoneLayout: some View {
        ScrollView {
            VStack(spacing: 24) {
                // MARK: Header
                VStack(spacing: 8) {
                    Text("Create Account")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.primary)
                    
                    Text("Join My Shangri-La Referendum")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 40)
                .padding(.bottom, 20)
                
                // MARK: Form Fields
                VStack(spacing: 16) {
                    // MARK: Email Field
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Email Address")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.secondary)
                        
                        TextField("your.email@example.com", text: $email)
                            .textFieldStyle(CustomTextFieldStyle())
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled(true)
                            .onChange(of: email) { _ in
                                emailValidationError = nil
                            }
                        
                        if let error = emailValidationError {
                            Text(error)
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                    }
                    
                    // MARK: Full Name Field
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Full Name")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.secondary)
                        
                        TextField("John Doe", text: $fullName)
                            .textFieldStyle(CustomTextFieldStyle())
                            .textInputAutocapitalization(.words)
                            .autocorrectionDisabled(true)
                            .onChange(of: fullName) { _ in
                                showNameRequirements = !fullName.isEmpty
                            }
                        
                        if showNameRequirements && !nameValidationIssues.isEmpty {
                            VStack(alignment: .leading, spacing: 4) {
                                ForEach(nameValidationIssues, id: \.self) { issue in
                                    HStack(spacing: 6) {
                                        Image(systemName: "exclamationmark.circle.fill")
                                            .font(.caption)
                                            .foregroundColor(.orange)
                                        Text(issue)
                                            .font(.caption)
                                            .foregroundColor(.orange)
                                    }
                                }
                            }
                            .padding(.top, 4)
                        }
                    }
                    
                    // MARK: Date of Birth Field
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Date of Birth")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.secondary)
                        
                        DatePicker("", selection: $dateOfBirth, in: dateRange, displayedComponents: .date)
                            .datePickerStyle(.compact)
                            .labelsHidden()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                        
                        if !isOldEnough {
                            Text("You must be at least 18 years old to register (Current age: \(userAge))")
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                    }
                    
                    // MARK: Password Field
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Password")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.secondary)
                        
                        SecureField("Create a strong password", text: $password)
                            .textFieldStyle(CustomTextFieldStyle())
                            .onChange(of: password) { _ in
                                showPasswordRequirements = !password.isEmpty
                            }
                        
                        if showPasswordRequirements {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Password Requirements:")
                                    .font(.caption)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.secondary)
                                    .padding(.top, 4)
                                
                                PasswordRequirement(met: hasMinLength, text: "At least 8 characters")
                                PasswordRequirement(met: hasUppercase, text: "One uppercase letter (A-Z)")
                                PasswordRequirement(met: hasLowercase, text: "One lowercase letter (a-z)")
                                PasswordRequirement(met: hasNumber, text: "One number (0-9)")
                                PasswordRequirement(met: hasSpecialChar, text: "One special character (!@#$%^&*)")
                            }
                            .padding(.top, 4)
                        }
                    }
                }
                .padding(.horizontal, 24)
                
                // MARK: Continue Button
                Button(action: {
                    validateAndProceed()
                }) {
                    HStack {
                        if isValidatingEmail {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .scaleEffect(0.8)
                            Text("Validating...")
                        } else {
                            Text("Continue")
                                .fontWeight(.semibold)
                            Image(systemName: "arrow.right")
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(isFormValid && !isValidatingEmail ? Color.green : Color.gray)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                .disabled(!isFormValid || isValidatingEmail)
                .padding(.horizontal, 24)
                .padding(.top, 8)
                
                StepIndicator(totalSteps: 2, currentStep: 1)
                    .padding(.top, 16)
                    .padding(.bottom, 12)
            }
        }
        .background(Color(.systemBackground))
    }
    
    // MARK: - Validation Functions
    
    // Initiates the validation process before proceeding to stage 2
    // First checks if the email is already registered
    private func validateAndProceed() {
        checkEmailAvailability()
    }
    
    // Checks with the backend API if the email address is already registered
    // Prevents duplicate accounts and provides immediate feedback
    private func checkEmailAvailability() {
        // Construct API endpoint
        guard let url = URL(string: "http://localhost:8083/Voter/check-email") else {
            emailValidationError = "Configuration error"
            return
        }
        
        // Normalize email (lowercase, trimmed)
        let normalizedEmail = email.lowercased().trimmingCharacters(in: .whitespaces)
        
        // Configure HTTP POST request
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Build request payload
        let payload = ["email": normalizedEmail]
        guard let jsonData = try? JSONSerialization.data(withJSONObject: payload) else {
            emailValidationError = "Invalid email format"
            return
        }
        
        request.httpBody = jsonData
        
        // Update UI state
        isValidatingEmail = true
        emailValidationError = nil
        
        // Execute API request
        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                isValidatingEmail = false
                
                // Handle network errors
                if let error = error {
                    emailValidationError = "Network error: \(error.localizedDescription)"
                    return
                }
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    emailValidationError = "Invalid response from server"
                    return
                }
                
                // Handle response codes
                switch httpResponse.statusCode {
                case 200:
                    // Email is available, proceed to stage 2
                    prepareRegistrationData()
                case 409:
                    // Email already exists
                    emailValidationError = "This email is already registered"
                case 400:
                    // Invalid email format
                    emailValidationError = "Invalid email format"
                default:
                    // Unexpected error
                    emailValidationError = "Unable to validate email. Please try again."
                }
            }
        }.resume()
    }
    
    // Prepares the registration data object and triggers navigation to stage 2
    // Formats the date of birth as YYYY-MM-DD string
    private func prepareRegistrationData() {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        
        // Create registration data object
        registrationData = RegistrationData(
            email: email.lowercased().trimmingCharacters(in: .whitespaces),
            fullName: fullName.trimmingCharacters(in: .whitespaces),
            dateOfBirth: dateFormatter.string(from: dateOfBirth),
            password: password
        )
    }
}

// MARK: - Supporting Components

// Displays a single password requirement with checkmark/circle icon
// Shows green when requirement is met, gray when not met
struct PasswordRequirement: View {
    let met: Bool
    let text: String
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: met ? "checkmark.circle.fill" : "circle")
                .font(.caption)
                .foregroundColor(met ? .green : .secondary)
            Text(text)
                .font(.caption)
                .foregroundColor(met ? .green : .secondary)
        }
    }
}

// Data structure to pass registration information between signup stages
// Contains all validated user input from stage 1
struct RegistrationData: Identifiable, Hashable {
    let id = UUID()
    let email: String
    let fullName: String
    let dateOfBirth: String  // Formatted as YYYY-MM-DD
    let password: String
}

// Helper view for displaying feature rows with icon and text
// Used in the iPad welcome panel
struct SignUp_InfoRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.green)
                .frame(width: 30)
            
            Text(text)
                .font(.body)
        }
    }
}

#Preview {
    SignUp()
}
