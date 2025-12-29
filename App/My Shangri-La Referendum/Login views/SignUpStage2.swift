import SwiftUI
import PhotosUI
import CryptoKit

struct SignUpStage2: View {
    // MARK: - Properties
    // Registration data collected from the previous sign-up stage
    let registrationData: RegistrationData
    
    // MARK: - UI State
    // Text field input for manual SCC entry
    @State private var sccInput: String = ""
    // The image selected/picked by the user containing a QR code
    @State private var pickedImage: UIImage?
    // Error message to display when validation fails
    @State private var errorMessage: String?
    // Loading state during API calls
    @State private var isProcessing: Bool = false
    // Flag indicating successful code verification
    @State private var isValidated: Bool = false
    // Controls navigation to the home page after successful registration
    @State private var navigateToHome: Bool = false
    
    // The currently selected photo item from the photo picker
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    
    // Stores the decoded QR code value
    @State private var scannedCode: String = ""
    
    // Detects the device's horizontal size class (compact/regular)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    
    // Determines if the device is an iPad based on size class
    private var isPad: Bool {
        horizontalSizeClass == .regular
    }
    
    // MARK: - Body
    var body: some View {
        // Switch between iPad and iPhone layouts based on device type
        if isPad {
            iPadLayout
            
        } else {
            iPhoneLayout
        }
    }
    
    // MARK: - iPad Layout
    // Two-column layout optimized for iPad with info panel and verification form
    private var iPadLayout: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [Color.green.opacity(0.1), Color.green.opacity(0.05)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            HStack(spacing: 60) {
                // Left side - Info content
                VStack(alignment: .leading, spacing: 24) {
                    // Header section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Verify Your Identity")
                            .font(.system(size: 48, weight: .bold))
                        
                        Text("Final Step: Citizen Code")
                            .font(.title2)
                            .foregroundColor(.secondary)
                    }
                    // Feature list with icons
                    VStack(alignment: .leading, spacing: 16) {
                        SignUp_InfoRow(icon: "qrcode.viewfinder", text: "Scan QR Code or Enter Manually")
                        SignUp_InfoRow(icon: "doc.text.magnifyingglass", text: "Found on Council Tax Letter")
                        SignUp_InfoRow(icon: "lock.shield.fill", text: "Secure Verification Process")
                    }
                    .padding(.top, 32)
                    
                    // Help section explaining where to find the SCC
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Need Help?")
                            .font(.headline)
                            .padding(.top, 24)
                        
                        Text("Your 10-character Shangri-La Citizen Code (SCC) can be found on your most recent Council tax letter.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    
                }
                .frame(maxWidth: 400)
                .padding(.leading, 60)
                
                // Right side - Verification card
                ScrollView {
                    VStack(spacing: 24) {
                        // Form header
                        Text("Citizen Code Verification")
                            .font(.title).bold()
                        
                        Text("Enter your 10-character code or scan the QR code")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                        
                        VStack(spacing: 20) {
                            // MARK: Manual Entry Section
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Citizen Code")
                                    .font(.headline)
                                // Text field with auto-formatting
                                TextField("Enter 10-character SCC", text: $sccInput)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                                    .autocapitalization(.allCharacters)
                                    .disableAutocorrection(true)
                                    .onChange(of: sccInput) { newValue in
                                        // Filter to uppercase alphanumeric characters only
                                        let filtered = newValue.uppercased().filter { $0.isLetter || $0.isNumber }
                                        sccInput = String(filtered.prefix(10))
                                        // Clear error when user starts typing
                                        if !sccInput.isEmpty { errorMessage = nil }
                                    }
                                    .disabled(isProcessing)
                                // Character counter with color feedback
                                Text("\(sccInput.count)/10 characters")
                                    .font(.caption)
                                    .foregroundColor(sccInput.count == 10 ? .green : .secondary)
                            }
                            
                            // MARK: Verify Button
                            Button(action: { processLogin(code: sccInput) }) {
                                Label("Verify Citizen Code", systemImage: "checkmark.circle.fill")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(sccInput.count == 10 ? Color.green : Color.gray)
                                    .cornerRadius(10)
                            }
                            .disabled(sccInput.count != 10 || isProcessing)
                            
                            // MARK: Divider
                            HStack {
                                Rectangle().fill(Color.gray.opacity(0.3)).frame(height: 1)
                                Text("OR")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .padding(.horizontal, 8)
                                Rectangle().fill(Color.gray.opacity(0.3)).frame(height: 1)
                            }
                            .padding(.vertical, 8)
                            
                            // MARK: QR Code Image Picker
                            VStack(spacing: 12) {
                                Text("Pick QR Code Image")
                                    .font(.headline)
                                
                                Text("Select an image containing your QR code")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                                // Photo picker for selecting images from library
                                PhotosPicker(
                                    selection: $selectedPhotoItem,
                                    matching: .images,
                                    photoLibrary: .shared()
                                ) {
                                    Label("Select QR Code Image", systemImage: "photo")
                                        .font(.headline)
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity)
                                        .padding()
                                        .background(Color.blue)
                                        .cornerRadius(10)
                                }
                                .disabled(isProcessing)
                                .onChange(of: selectedPhotoItem) { newItem in
                                    guard let item = newItem else { return }
                                    // Load the selected image asynchronously
                                    Task {
                                        if let data = try? await item.loadTransferable(type: Data.self), let uiImage = UIImage(data: data) {
                                            pickedImage = uiImage
                                        } else {
                                            errorMessage = "Could not load selected image."
                                        }
                                    }
                                }
                            }
                            
                            // MARK: Error Display
                            if let errorMessage, !errorMessage.isEmpty {
                                HStack {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .foregroundColor(.red)
                                    Text(errorMessage)
                                        .foregroundColor(.red)
                                        .font(.subheadline)
                                }
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.red.opacity(0.1))
                                .cornerRadius(8)
                            }
                            
                            // MARK: Loading Indicator
                            if isProcessing {
                                VStack(spacing: 12) {
                                    ProgressView()
                                    Text("Verifying Citizen Code...")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                                .padding()
                            }
                            
                            // MARK: Success Message
                            if isValidated {
                                VStack(spacing: 12) {
                                    HStack {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.green)
                                            .font(.title2)
                                        Text("Code Verified")
                                            .font(.headline)
                                            .foregroundColor(.green)
                                    }
                                    .padding()
                                    .frame(maxWidth: .infinity)
                                    .background(Color.green.opacity(0.1))
                                    .cornerRadius(8)
                                    // Option to reset and try a different code
                                    Button(action: resetForm) {
                                        Text("Enter Different Code")
                                            .font(.subheadline)
                                            .foregroundColor(.blue)
                                    }
                                }
                            }
                            // Progress indicator showing step 2 of 2
                            StepIndicator(totalSteps: 2, currentStep: 2)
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
        // Navigate to home page after successful registration
        .fullScreenCover(isPresented: $navigateToHome) { HomePage(onRequireLogin: { }) }
        // Trigger QR code decoding when image is selected
        .onChange(of: pickedImage) { image in
            if let image = image { decodeQRCode(from: image) }
        }
    }
    
    // MARK: - iPhone Layout
    private var iPhoneLayout: some View {
        ScrollView {
            VStack(spacing: 20) {
                // MARK: Header
                Text("Enter Your Citizen Code")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .padding(.top, 20)
                
                Text("Enter your 10-character Shangri-La Citizen Code (SCC) from your Council tax letter")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                // MARK: Manual Entry Section
                VStack(alignment: .leading, spacing: 8) {
                    Text("Citizen Code")
                        .font(.headline)
                        .padding(.horizontal)
                    // Text field with auto-formatting
                    TextField("Enter 10-character SCC", text: $sccInput)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .autocapitalization(.allCharacters)
                        .disableAutocorrection(true)
                        .onChange(of: sccInput) { newValue in
                            // Filter and limit input
                            let filtered = newValue.uppercased().filter { $0.isLetter || $0.isNumber }
                            sccInput = String(filtered.prefix(10))
                            if !sccInput.isEmpty { errorMessage = nil }
                        }
                        .padding(.horizontal)
                        .disabled(isProcessing)
                    // Character counter
                    Text("\(sccInput.count)/10 characters")
                        .font(.caption)
                        .foregroundColor(sccInput.count == 10 ? .green : .secondary)
                        .padding(.horizontal)
                }
                
                // MARK: Verify Button
                Button(action: { processLogin(code: sccInput) }) {
                    Label("Verify Citizen Code", systemImage: "checkmark.circle.fill")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(sccInput.count == 10 ? Color.green : Color.gray)
                        .cornerRadius(10)
                }
                .padding(.horizontal)
                .disabled(sccInput.count != 10 || isProcessing)
                
                // MARK: Divider
                HStack {
                    Rectangle().fill(Color.gray.opacity(0.3)).frame(height: 1)
                    Text("OR")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 8)
                    Rectangle().fill(Color.gray.opacity(0.3)).frame(height: 1)
                }
                .padding(.horizontal)
                .padding(.vertical, 8)
                
                // MARK: QR Code Image Picker
                VStack(spacing: 12) {
                    Text("Pick QR Code Image")
                        .font(.headline)
                    
                    Text("Drag an image with your QR code into the simulator or pick from photo library")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    
                    PhotosPicker(
                        selection: $selectedPhotoItem,
                        matching: .images,
                        photoLibrary: .shared()
                    ) {
                        Label("Select QR Code Image", systemImage: "photo")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .cornerRadius(10)
                    }
                    .padding(.horizontal)
                    .disabled(isProcessing)
                    .onChange(of: selectedPhotoItem) { newItem in
                        guard let item = newItem else { return }
                        Task {
                            if let data = try? await item.loadTransferable(type: Data.self), let uiImage = UIImage(data: data) {
                                pickedImage = uiImage
                            } else {
                                errorMessage = "Could not load selected image."
                            }
                        }
                    }
                }
                
                // Progress indicator
                StepIndicator(totalSteps: 2, currentStep: 2)
                    .padding(.bottom, 12)
                
                // MARK: Error Display
                if let errorMessage, !errorMessage.isEmpty {
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.red)
                        Text(errorMessage)
                            .foregroundColor(.red)
                            .font(.subheadline)
                    }
                    .padding()
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(8)
                    .padding(.horizontal)
                }
                
                // MARK: Loading Indicator
                if isProcessing {
                    VStack(spacing: 12) {
                        ProgressView()
                        Text("Verifying Citizen Code...")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                }
                
                // MARK: Success Message
                if isValidated {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                            .font(.title2)
                        Text("Code Verified")
                            .font(.headline)
                            .foregroundColor(.green)
                    }
                    .padding()
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(8)
                    .padding(.horizontal)
                    
                    Button(action: resetForm) {
                        Text("Enter Different Code")
                            .font(.subheadline)
                            .foregroundColor(.blue)
                    }
                }
                
                Spacer()
            }
            .padding(.vertical)
        }
        .fullScreenCover(isPresented: $navigateToHome) { HomePage(onRequireLogin: { }) }
        .onChange(of: pickedImage) { image in
            if let image = image { decodeQRCode(from: image) }
        }
    }
    
    // MARK: - Helper Functions
    // Validates and processes the citizen code for login
    // - Parameter code: The SCC code to validate (from manual entry or QR scan)
    private func processLogin(code: String) {
        errorMessage = nil
        isProcessing = true
        isValidated = false
        // Normalize the code (uppercase, trimmed)
        let normalizedCode = code.uppercased().trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Validate code length
        guard normalizedCode.count == 10 else {
            errorMessage = "Invalid Citizen Code. Must be exactly 10 characters."
            isProcessing = false
            return
        }
        
        // Validate code contains only alphanumeric characters
        guard normalizedCode.allSatisfy({ $0.isLetter || $0.isNumber }) else {
            errorMessage = "Invalid Citizen Code. Must contain only letters and numbers."
            isProcessing = false
            return
        }
        
        // Proceed with registration
        registerVoter(scc: normalizedCode)
    }
    
    // Sends registration data to the backend API
    // - Parameter scc: The validated Shangri-La Citizen Code
    private func registerVoter(scc: String) {
        // Construct API endpoint
        guard let url = URL(string: "http://localhost:8083/Voter") else { return }
        
        // Build request payload with all registration data
        let payload: [String: Any] = [
            "voterEmail": registrationData.email,
            "fullname": registrationData.fullName,
            "dob": registrationData.dateOfBirth,
            "password": registrationData.password,
            "ssc": scc
        ]
        
        // Serialize to JSON
        guard let jsonData = try? JSONSerialization.data(withJSONObject: payload) else { return }
        
        // Configure HTTP request
        var request = URLRequest(url: url)
        request.setValue("Red_Panda/Tiger13", forHTTPHeaderField: "registrationKey")
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = jsonData
        
        // Update UI state
        isProcessing = true
        errorMessage = nil
        
        // Execute API request
        URLSession.shared.dataTask(with: request) { data, response, error in
            // Stop loading indicator on main thread
            DispatchQueue.main.async { isProcessing = false }
            
            // Handle network errors
            if let error = error {
                DispatchQueue.main.async { self.errorMessage = "Network error: \(error.localizedDescription)" }
                return
            }
            
            guard let data = data else { return }
            
            // Handle HTTP response codes
            if let httpResponse = response as? HTTPURLResponse {
                DispatchQueue.main.async {
                    switch httpResponse.statusCode {
                    case 201: // Success - Registration complete
                        self.isValidated = true
                        // Store user session data
                        UserDefaults.standard.set(self.registrationData.email, forKey: "currentUserEmail")
                        UserDefaults.standard.set(true, forKey: "isLoggedIn")
                        self.navigateToHome = true
                        // Store auth token if provided
                        if let json = try? JSONDecoder().decode([String: String].self, from: data),
                           let token = json["token"] {
                            UserDefaults.standard.set(token, forKey: "authToken")
                        }
                    case 400: // Bad request - Invalid data
                        if let msg = try? JSONDecoder().decode([String: String].self, from: data),
                           let message = msg["message"] {
                            self.errorMessage = message
                        } else { self.errorMessage = "Invalid registration data" }
                    case 409: // Conflict - Email already exists
                        self.errorMessage = "A voter with this email already exists"
                    default: // Other errors
                        self.errorMessage = "Unexpected error: \(httpResponse.statusCode)"
                    }
                }
            }
        }.resume()
    }
    
    // Decodes a QR code from the provided image using Core Image
    // - Parameter image: The UIImage containing a QR code
    private func decodeQRCode(from image: UIImage) {
        // Convert UIImage to CIImage for processing
        guard let ciImage = CIImage(image: image) else { return }
        
        // Create QR code detector with high accuracy
        let detector = CIDetector(
            ofType: CIDetectorTypeQRCode,
            context: nil,
            options: [CIDetectorAccuracy: CIDetectorAccuracyHigh]
        )
        
        // Detect and extract QR code data
        if let features = detector?.features(in: ciImage) as? [CIQRCodeFeature],
           let qrCode = features.first?.messageString {
            scannedCode = qrCode
            // Process the decoded code
            processLogin(code: qrCode)
        } else {
            errorMessage = "No QR code detected in image."
        }
    }
    
    // Resets all form fields and state to allow re-entry
    private func resetForm() {
        sccInput = ""
        pickedImage = nil
        scannedCode = ""
        selectedPhotoItem = nil
        errorMessage = nil
        isValidated = false
    }
}
