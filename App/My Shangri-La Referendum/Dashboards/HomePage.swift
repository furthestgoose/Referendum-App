import SwiftUI
import Charts

struct HomePage: View {
    //MARK: - State
    // Logged-in voter details
    @State private var currentUser: VoterResponse?
    // List of referendums
    @State private var referendums: [ReferendumDTO] = []
    
    // UI state flags
    @State private var isLoading = true
    @State private var errorMessage: String?
    
    // Selected referendum for voting sheet
    @State private var selectedReferendum: ReferendumDTO?
    // Selected referendum for analytics sheet
    @State private var analyticsReferendum: ReferendumDTO?
    // Cached total voters (used for analytics)
    @State private var totalVoters: Int = 0
    // Global authentication controller
    @EnvironmentObject private var auth: AuthController
    
    // Callback to force navigation back to login
    let onRequireLogin: () -> Void
    
    var body: some View {
        TabView {
            NavigationStack {
                if isLoading {
                    // Loading indicator while fetching user data
                    VStack {
                        ProgressView()
                        Text("Loading...")
                            .foregroundColor(.secondary)
                            .padding(.top, 8)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let user = currentUser {
                    // Main logged-in user
                    ScrollView {
                        VStack(spacing: 24) {
                            // Welcome header
                            VStack(spacing: 8) {
                                Text("Welcome to")
                                    .font(.title3)
                                    .foregroundColor(.secondary)
                                
                                Text("My Shangri-La Referendum")
                                    .font(.system(size: 28, weight: .bold))
                                    .foregroundColor(.primary)
                                    .multilineTextAlignment(.center)
                                
                                Text("Hello, \(user.fullname ?? "N/A")!")
                                    .font(.headline)
                                    .foregroundColor(.green)
                                    .padding(.top, 8)
                            }
                            .padding(.top, 40)
                            
                            // User Info Card
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Your Account")
                                    .font(.headline)
                                
                                InfoRow(label: "Email", value: user.voterEmail)
                                InfoRow(label: "Full Name", value: user.fullname ?? "N/A")
                                InfoRow(label: "Date of Birth", value: user.dob ?? "N/A")
                                InfoRow(label: "Citizen Code", value: user.ssc)
                            }
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                            .padding(.horizontal, 24)
                            
                            // Active Referendums Section
                            VStack(spacing: 16) {
                                HStack {
                                    Text("Active Referendums")
                                        .font(.title2)
                                        .fontWeight(.bold)
                                    Spacer()
                                    // Manual refresh button
                                    Button(action: fetchReferendums) {
                                        Image(systemName: "arrow.clockwise")
                                    }
                                }
                                .padding(.horizontal, 24)
                                // Empty state
                                if referendums.isEmpty {
                                    Text("No active referendums at this time")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                        .padding()
                                        .frame(maxWidth: .infinity)
                                        .background(Color(.systemGray6))
                                        .cornerRadius(12)
                                        .padding(.horizontal, 24)
                                } else {
                                    // List of referendum cards
                                    ForEach(referendums) { referendum in
                                        ReferendumCard(
                                            referendum: referendum,
                                            onVote: {
                                                selectedReferendum = referendum
                                            }
                                        )
                                        .padding(.horizontal, 24)
                                    }
                                }
                            }
                            
                            Spacer()
                        }
                    }
                    .navigationBarTitleDisplayMode(.inline)
                    // Placing logput button the the toolbar
                    .toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button(action: auth.logout) {
                                Label("Logout", systemImage: "rectangle.portrait.and.arrow.right")
                            }
                        }
                    }
                    // Voting modal
                    .sheet(item: $selectedReferendum) { referendum in
                        VotingView(
                            referendum: referendum,
                            onVoteSuccess: {
                                selectedReferendum = nil
                                fetchReferendums()
                            }
                        )
                    }
                } else if let errorMessage {
                    // Error display
                    VStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.red)
                            .font(.largeTitle)
                        Text(errorMessage)
                            .foregroundColor(.red)
                            .padding()
                        Button("Retry") {
                            fetchCurrentUser()
                        }
                        .padding()
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .tabItem {
                Label("Home", systemImage: "house")
            }
            //MARK: - Analytics tab
            
            NavigationStack {
                ScrollView {
                    VStack(spacing: 24) {
                        Text("Analytics")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .padding(.top, 24)
                        
                        if referendums.isEmpty {
                            // Show message if no referendums are created
                            Text("No referendums available.")
                                .foregroundColor(.secondary)
                                .padding()
                        } else {
                            // Referendum analytics selector
                            ForEach(referendums) { referendum in
                                VStack(alignment: .leading, spacing: 8) {
                                    Text(referendum.title)
                                        .font(.headline)
                                    Text(referendum.description)
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                        .lineLimit(3)
                                    
                                    Button {
                                        analyticsReferendum = referendum
                                    } label: {
                                        Label("View Analytics", systemImage: "chart.bar.doc.horizontal")
                                            .frame(maxWidth: .infinity)
                                            .padding()
                                            .background(Color.blue)
                                            .foregroundColor(.white)
                                            .cornerRadius(8)
                                    }
                                }
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(12)
                                .padding(.horizontal, 24)
                            }
                        }
                        
                        Spacer()
                    }
                }
                .sheet(item: $analyticsReferendum) { ref in
                    ReferendumAnalyticsView(referendum: ref)
                }
            }
            .tabItem {
                Label("My Analytics", systemImage: "chart.bar.doc.horizontal")
            }
        }
        .onAppear {
            fetchCurrentUser()
            fetchReferendums()
        }
    }
    // Fetches the currently authenticated voter using JWT
    private func fetchCurrentUser() {
        guard let email = TokenManager.shared.getStoredEmail(),
              let token = TokenManager.shared.getStoredToken(),
              let url = URL(string: "http://localhost:8083/Voter/\(email)") else {
            onRequireLogin()
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        // Authenticated GET request
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        isLoading = true
        errorMessage = nil
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                isLoading = false
                
                if let error = error {
                    errorMessage = "Network error: \(error.localizedDescription)"
                    return
                }
                
                guard let data = data, let httpResponse = response as? HTTPURLResponse else {
                    errorMessage = "No response from server."
                    return
                }
                
                switch httpResponse.statusCode {
                case 200: // Successful GET request
                    do {
                        let decoder = JSONDecoder()
                        let voter = try decoder.decode(VoterResponse.self, from: data)
                        currentUser = voter
                    } catch {
                        errorMessage = "Failed to parse voter info: \(error.localizedDescription)"
                    }
                case 401: // JWT failed
                    errorMessage = "Unauthorized. Please log in again."
                    onRequireLogin()
                default: // Other errors
                    errorMessage = "Failed to fetch account info. Status: \(httpResponse.statusCode)"
                }
            }
        }.resume()
    }
    // Retrieves all active referendums
    private func fetchReferendums() {
        guard let url = URL(string: "http://localhost:8083/Referendum"),
              let token = TokenManager.shared.getStoredToken() else { return }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                guard let data = data,
                      let httpResponse = response as? HTTPURLResponse,
                      httpResponse.statusCode == 200 else {
                    print("Failed to fetch referendums")
                    return
                }

                do {
                    let decoder = JSONDecoder()
                    referendums = try decoder.decode([ReferendumDTO].self, from: data)
                    // After fetching referendums, also fetch total voters count
                    fetchTotalVoters()
                } catch {
                    print("Failed to decode referendums: \(error)")
                }
            }
        }.resume()
    }
    // Fetches total registered voters (analytics use)
    private func fetchTotalVoters() {
        guard let url = URL(string: "http://localhost:8083/Voter/count"),
              let token = TokenManager.shared.getStoredToken() else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                guard let data = data,
                      let httpResponse = response as? HTTPURLResponse,
                      httpResponse.statusCode == 200 else {
                    print("Failed to fetch total voters count")
                    return
                }
                
                do {
                    if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let count = json["count"] as? Int {
                        totalVoters = count
                    }
                } catch {
                    print("Failed to parse total voters count: \(error)")
                }
            }
        }.resume()
    }
    
    private func logout() {
        // Clear TokenManager (handles both Keychain and UserDefaults)
        TokenManager.shared.clearLogin()
        
        // Delegate login navigation to parent
        onRequireLogin()
    }
}

// MARK: - Referendum Card
struct ReferendumCard: View {
    let referendum: ReferendumDTO
    let onVote: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(referendum.title)
                    .font(.headline)
                
                Spacer()
                
                // Show status badge: green "Open" if status == "open", red "Closed" if "closed"
                if referendum.status == "closed" {
                    Text("Closed")
                        .font(.caption)
                        .foregroundColor(.white)
                        .padding(6)
                        .background(Color.red)
                        .cornerRadius(8)
                } else if referendum.status == "open" {
                    Text("Open")
                        .font(.caption)
                        .foregroundColor(.white)
                        .padding(6)
                        .background(Color.green)
                        .cornerRadius(8)
                }
                
                if referendum.hasVoted ?? false {
                    Label("Voted", systemImage: "checkmark.circle.fill")
                        .foregroundColor(.green)
                        .font(.caption)
                }
            }
            
            Text(referendum.description)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(2)
            
            Divider()
            
            Text("Options:")
                .font(.caption)
                .foregroundColor(.secondary)
            
            ForEach(referendum.options) { option in
                HStack {
                    Text("• \(option.optionText)")
                        .font(.subheadline)
                    Spacer()
                    if referendum.hasVoted ?? false {
                        Text("\(option.voteCount) votes")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            // Show 'Cast Your Vote' button ONLY if referendum is open AND user has NOT voted;
            // If referendum is closed, show 'Closed' text in place of button.
            if referendum.status == "open" && !(referendum.hasVoted ?? false) {
                Button(action: onVote) {
                    Text("Cast Your Vote")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                }
                .padding(.top, 8)
            } else if referendum.status == "closed" {
                Text("Closed")
                    .font(.headline)
                    .foregroundColor(.red)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Voting View
struct VotingView: View {
    @Environment(\.dismiss) var dismiss
    let referendum: ReferendumDTO
    let onVoteSuccess: () -> Void
    
    @State private var selectedOptionId: Int?
    @State private var isSubmitting = false
    @State private var errorMessage: String?
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                // Referendum Info
                VStack(alignment: .leading, spacing: 8) {
                    Text(referendum.title)
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text(referendum.description)
                        .font(.body)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                
                Divider()
                
                // Options
                VStack(spacing: 12) {
                    Text("Select your choice:")
                        .font(.headline)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    ForEach(referendum.options) { option in
                        Button(action: {
                            selectedOptionId = option.optId
                        }) {
                            HStack {
                                Image(systemName: selectedOptionId == option.optId ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(selectedOptionId == option.optId ? .blue : .gray)
                                
                                Text(option.optionText)
                                    .foregroundColor(.primary)
                                
                                Spacer()
                            }
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(selectedOptionId == option.optId ? Color.blue : Color.gray.opacity(0.3), lineWidth: 2)
                            )
                        }
                    }
                }
                .padding()
                
                if let errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .font(.caption)
                }
                
                Spacer()
                
                // Submit Button
                Button(action: submitVote) {
                    if isSubmitting {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Text("Submit Vote")
                            .fontWeight(.semibold)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(selectedOptionId == nil ? Color.gray : Color.blue)
                .foregroundColor(.white)
                .cornerRadius(10)
                .disabled(selectedOptionId == nil || isSubmitting)
                .padding()
            }
            .navigationTitle("Cast Your Vote")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .disabled(isSubmitting)
                }
            }
        }
    }
    // submits the selected vote option
    private func submitVote() {
        guard let optId = selectedOptionId,
              let url = URL(string: "http://localhost:8083/Referendum/\(referendum.referendumId)/vote"),
              let token = TokenManager.shared.getStoredToken() else {
            return
        }
        
        isSubmitting = true
        errorMessage = nil
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let payload = ["optId": optId]
        request.httpBody = try? JSONEncoder().encode(payload)
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                isSubmitting = false
                
                if let error = error {
                    errorMessage = "Network error: \(error.localizedDescription)"
                    return
                }
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    errorMessage = "Invalid response"
                    return
                }
                
                if httpResponse.statusCode == 200 {
                    onVoteSuccess()
                } else if let data = data,
                          let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                          let message = json["message"] as? String {
                    errorMessage = message
                } else {
                    errorMessage = "Failed to submit vote. Status: \(httpResponse.statusCode)"
                }
            }
        }.resume()
    }
}

// MARK: - Models
struct VoterResponse: Codable {
    let voterEmail: String
    let fullname: String?
    let dob: String?
    let ssc: String
}

struct InfoRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
        }
    }
}
// MARK: - ReferendumAnalyticsView
// Displays referendum vote results using a bar chart
struct ReferendumAnalyticsView: View {
    let referendum: ReferendumDTO
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Vote Results")
                        .font(.title)
                        .bold()
                        .padding(.horizontal)
                    // bar chart for voting options
                    Chart {
                        ForEach(referendum.options) { option in
                            BarMark(
                                x: .value("Votes", option.voteCount),
                                y: .value("Option", option.optionText)
                            )
                            .foregroundStyle(Color.blue.gradient)
                            .annotation(position: .overlay, alignment: .trailing) {
                                Text("\(option.voteCount)")
                                    .foregroundColor(.white)
                                    .font(.caption)
                                    .bold()
                                    .padding(.horizontal, 4)
                                    .background(Color.black.opacity(0.5))
                                    .cornerRadius(4)
                            }
                        }
                    }
                    .chartXAxis {
                        AxisMarks(position: .bottom)
                    }
                    .chartYAxis {
                        AxisMarks(position: .leading)
                    }
                    .frame(height: CGFloat(referendum.options.count * 40 + 50))
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .navigationTitle("Vote Results")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

