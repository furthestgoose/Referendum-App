import SwiftUI
import Combine
import SwiftData
import Charts
import UniformTypeIdentifiers

// MARK: - CSV Export Extensions

/// Extension to ReferendumDTO adding CSV export functionality
extension ReferendumDTO {
    /// Generates a basic CSV export of referendum results
    /// - Returns: CSV string with vote counts and percentages
    func toCSV() -> String {
        var csv = "Referendum Title,\(title)\n"
        csv += "Description,\(description)\n"
        csv += "Status,\(status)\n"
        csv += "\n"
        csv += "Option,Vote Count,Percentage\n"
        
        let totalVotes = options.reduce(0) { $0 + $1.voteCount }
        
        // Add each option with its vote count and percentage
        for option in options {
            let percentage = totalVotes > 0 ? Double(option.voteCount) / Double(totalVotes) * 100 : 0
            csv += "\"\(option.optionText)\",\(option.voteCount),\(String(format: "%.2f", percentage))%\n"
        }
        
        csv += "\nTotal Votes,\(totalVotes)\n"
        
        return csv
    }
    
    /// Generates a detailed CSV export including turnout statistics
    /// - Parameter totalVoters: Total number of registered voters for turnout calculation
    /// - Returns: Comprehensive CSV string with all referendum data
    func toDetailedCSV(totalVoters: Int) -> String {
        var csv = "Field,Value\n"
        csv += "Referendum ID,\(referendumId)\n"
        csv += "Title,\"\(title)\"\n"
        csv += "Description,\"\(description)\"\n"
        csv += "Status,\(status)\n"
        
        // Calculate vote statistics
        let totalVotes = options.reduce(0) { $0 + $1.voteCount }
        csv += "Total Votes Cast,\(totalVotes)\n"
        csv += "Total Registered Voters,\(totalVoters)\n"
        
        // Calculate and add turnout percentage
        let turnout = totalVoters > 0 ? Double(totalVotes) / Double(totalVoters) * 100 : 0
        csv += "Voter Turnout,\(String(format: "%.2f", turnout))%\n"
        csv += "\n"
        
        // Add detailed vote breakdown
        csv += "Vote Results\n"
        csv += "Option ID,Option Text,Vote Count,Percentage of Total Votes\n"
        
        for option in options {
            let percentage = totalVotes > 0 ? Double(option.voteCount) / Double(totalVotes) * 100 : 0
            csv += "\(option.optId),\"\(option.optionText)\",\(option.voteCount),\(String(format: "%.2f", percentage))%\n"
        }
        
        return csv
    }
}

// MARK: - Share Sheet

/// UIKit wrapper for presenting iOS share sheet
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - Referendum View Model

/// View model managing referendum data and API interactions for EC Dashboard
@MainActor
class ReferendumViewModel: ObservableObject {
    // MARK: Published Properties
    
    /// List of all referendums fetched from the backend
    @Published var referendums: [ReferendumDTO] = []
    
    /// Loading state indicator for API calls
    @Published var isLoading = false
    
    /// Error message to display to the user
    @Published var errorMessage: String?
    
    /// Total count of registered voters in the system
    @Published var totalVoters: Int = 0
    
    /// Base URL for referendum API endpoints
    let baseUrl = "http://localhost:8083/Referendum"
    
    /// Fetches all referendums from the backend API
    /// Also loads total voter count for turnout calculations
    func loadReferendums() async {
        isLoading = true
        errorMessage = nil
        
        // Validate URL and authentication
        guard let url = URL(string: baseUrl),
              let token = TokenManager.shared.getStoredToken() else {
            errorMessage = "Missing authentication"
            isLoading = false
            return
        }
        
        // Configure GET request with authorization
        var req = URLRequest(url: url)
        req.httpMethod = "GET"
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        do {
            // Execute request and validate response
            let (data, response) = try await URLSession.shared.data(for: req)
            guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
                errorMessage = "Server returned \((response as? HTTPURLResponse)?.statusCode ?? 0)"
                isLoading = false
                return
            }
            
            // Decode referendum data
            let decoded = try JSONDecoder().decode([ReferendumDTO].self, from: data)
            self.referendums = decoded
            
            // Load voter count for turnout calculations
            await loadTotalVoters()
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    /// Fetches the total count of registered voters from the backend
    /// Used for calculating voter turnout percentages
    func loadTotalVoters() async {
        guard let url = URL(string: "http://localhost:8083/Voter/count"),
              let token = TokenManager.shared.getStoredToken() else {
            return
        }
        
        var req = URLRequest(url: url)
        req.httpMethod = "GET"
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        do {
            let (data, _) = try await URLSession.shared.data(for: req)
            if let json = try? JSONDecoder().decode([String: Int].self, from: data),
               let count = json["count"] {
                self.totalVoters = count
            }
        } catch {
            print("Failed to load voter count: \(error)")
        }
    }
}

// MARK: - EC Dashboard Main View

/// Main dashboard view for Electoral Commission members
/// Displays all referendums with management capabilities
struct ECDashboard: View {
    // MARK: Properties
    
    /// Authentication controller for logout functionality
    @EnvironmentObject private var auth: AuthController
    
    /// View model managing referendum data
    @StateObject private var vm = ReferendumViewModel()
    
    /// Controls display of new referendum creation sheet
    @State private var showingNewReferendum = false
    
    /// Holds referendum currently being edited
    @State private var editingReferendum: ReferendumDTO?
    
    /// Holds referendum for which charts are being displayed
    @State private var selectedReferendum: ReferendumDTO?

    var body: some View {
        NavigationStack {
            VStack {
                // Loading indicator
                if vm.isLoading {
                    ProgressView("Loading...")
                }
                
                // Error message display
                if let error = vm.errorMessage {
                    Text(error).foregroundColor(.red)
                }
                
                // List of all referendums
                List {
                    ForEach(vm.referendums) { ref in
                        ReferendumRow(
                            referendum: ref,
                            totalVoters: vm.totalVoters,
                            reloadAction: { Task { await vm.loadReferendums() } },
                            editAction: { editingReferendum = ref },
                            showChartsAction: { selectedReferendum = ref }
                        )
                    }
                }
            }
            .navigationTitle("EC Dashboard")
            .toolbar {
                // New referendum button
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        showingNewReferendum = true
                    } label: {
                        Image(systemName: "plus")
                        Text("New")
                    }
                }
                
                // Logout button
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Logout") {
                        auth.logout()
                    }
                }
            }
            // Load referendums when view appears
            .task {
                await vm.loadReferendums()
            }
            // Sheet presentations for various actions
            .sheet(isPresented: $showingNewReferendum) {
                NewReferendumView(reloadAction: { await vm.loadReferendums() })
            }
            .sheet(item: $editingReferendum) { ref in
                EditReferendumView(referendum: ref, reloadAction: { Task { await vm.loadReferendums() } })
            }
            .sheet(item: $selectedReferendum) { ref in
                ReferendumChartsView(referendum: ref, totalVoters: vm.totalVoters)
            }
        }
    }
}

// MARK: - Referendum Row

/// Individual row view for displaying a referendum in the list
/// Shows title, description, vote counts, and management buttons
struct ReferendumRow: View {
    // MARK: Properties
    
    let referendum: ReferendumDTO
    let totalVoters: Int
    let reloadAction: () -> Void
    let editAction: () -> Void
    let showChartsAction: () -> Void
    
    /// Controls display of share sheet for CSV export
    @State private var showingShareSheet = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // MARK: Header - Title and Status
            HStack {
                Text(referendum.title)
                    .font(.headline)
                Spacer()
                // Color-coded status indicator
                Text(referendum.status)
                    .foregroundColor(referendum.status == "open" ? .green : .gray)
            }
            
            // Description
            Text(referendum.description)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .padding(.bottom, 4)
            
            // MARK: Vote Summary with Turnout
            let totalVotes = referendum.options.reduce(0) { $0 + $1.voteCount }
            if totalVoters > 0 {
                HStack {
                    Image(systemName: "chart.bar.fill")
                        .foregroundColor(.blue)
                    Text("\(totalVotes) / \(totalVoters) voters")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("(\(Int(Double(totalVotes) / Double(totalVoters) * 100))%)")
                        .font(.caption)
                        .foregroundColor(.blue)
                }
            }
            
            // MARK: Individual Option Vote Counts
            ForEach(referendum.options) { option in
                HStack {
                    Text(option.optionText)
                    Spacer()
                    Text("\(option.voteCount) votes")
                }
            }
            
            // MARK: Action Buttons
            VStack(spacing: 8) {
                // Charts and Export buttons
                HStack(spacing: 12) {
                    Spacer()

                    // View detailed charts
                    Button {
                        showChartsAction()
                    } label: {
                        Label("Charts", systemImage: "chart.pie.fill")
                    }
                    .buttonStyle(.bordered)

                    // Export to CSV
                    Button {
                        showingShareSheet = true
                    } label: {
                        Label("Export", systemImage: "square.and.arrow.up")
                    }
                    .buttonStyle(.bordered)
                }

                // Status toggle and Edit buttons
                HStack(spacing: 12) {
                    Spacer()

                    // Close referendum button (if currently open)
                    if referendum.status == "open" {
                        Button("Close") {
                            Task { await setStatus("closed") }
                        }
                        .buttonStyle(.borderedProminent)
                    }

                    // Open referendum button (if currently closed)
                    if referendum.status == "closed" {
                        Button("Open") {
                            Task { await setStatus("open") }
                        }
                        .buttonStyle(.borderedProminent)
                    }

                    // Edit referendum details
                    Button("Edit") {
                        editAction()
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
        .padding(.vertical, 8)
        // Share sheet for CSV export
        .sheet(isPresented: $showingShareSheet) {
            let csvContent = referendum.toDetailedCSV(totalVoters: totalVoters)
            let fileName = "\(referendum.title.replacingOccurrences(of: " ", with: "_"))_results.csv"
            
            if let tempURL = saveToTempFile(content: csvContent, fileName: fileName) {
                ShareSheet(items: [tempURL])
            }
        }
    }
    
    /// Updates the referendum status (open/closed) via API
    /// - Parameter status: The new status ("open" or "closed")
    func setStatus(_ status: String) async {
        guard let url = URL(string: "http://localhost:8083/Referendum/\(referendum.referendumId)/status"),
              let token = TokenManager.shared.getStoredToken() else { return }
        
        // Configure PATCH request
        var request = URLRequest(url: url)
        request.httpMethod = "PATCH"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONEncoder().encode(["status": status])
        
        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            // Reload data on successful update (204 No Content)
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 204 {
               reloadAction()
            }
        } catch {
            print("Failed to update status: \(error)")
        }
    }
    
    /// Saves CSV content to a temporary file for sharing
    /// - Parameters:
    ///   - content: The CSV content string
    ///   - fileName: Desired filename for the export
    /// - Returns: URL to the temporary file, or nil if save failed
    func saveToTempFile(content: String, fileName: String) -> URL? {
        let tempDir = FileManager.default.temporaryDirectory
        let fileURL = tempDir.appendingPathComponent(fileName)
        
        do {
            try content.write(to: fileURL, atomically: true, encoding: .utf8)
            return fileURL
        } catch {
            print("Failed to save CSV: \(error)")
            return nil
        }
    }
}

// MARK: - Charts View

/// Detailed analytics view showing referendum voting statistics with charts
/// Includes voter turnout and vote distribution visualizations
struct ReferendumChartsView: View {
    @Environment(\.dismiss) var dismiss
    let referendum: ReferendumDTO
    let totalVoters: Int
    
    /// Controls display of CSV export share sheet
    @State private var showingShareSheet = false
    
    /// Total votes cast across all options
    var totalVotes: Int {
        referendum.options.reduce(0) { $0 + $1.voteCount }
    }
    
    /// Voter turnout percentage
    var turnoutPercentage: Double {
        guard totalVoters > 0 else { return 0 }
        return Double(totalVotes) / Double(totalVoters) * 100
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 30) {
                    // MARK: Header Information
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
                    
                    // MARK: Voter Turnout Chart
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Voter Turnout")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        if totalVoters > 0 {
                            // Donut chart showing voted vs not voted
                            Chart {
                                // Voted segment (blue)
                                SectorMark(
                                    angle: .value("Voted", totalVotes),
                                    innerRadius: .ratio(0.6),
                                    angularInset: 1.5
                                )
                                .foregroundStyle(.blue)
                                .annotation(position: .overlay) {
                                    Text("\(totalVotes)")
                                        .font(.title2.bold())
                                        .foregroundColor(.white)
                                }
                                
                                // Not voted segment (gray)
                                SectorMark(
                                    angle: .value("Not Voted", totalVoters - totalVotes),
                                    innerRadius: .ratio(0.6),
                                    angularInset: 1.5
                                )
                                .foregroundStyle(.gray.opacity(0.3))
                            }
                            .frame(height: 250)
                            .padding(.horizontal)
                            
                            // Legend with vote counts and percentages
                            VStack(spacing: 8) {
                                HStack {
                                    Circle()
                                        .fill(.blue)
                                        .frame(width: 12, height: 12)
                                    Text("Voted: \(totalVotes) (\(String(format: "%.1f", turnoutPercentage))%)")
                                }
                                
                                HStack {
                                    Circle()
                                        .fill(.gray.opacity(0.3))
                                        .frame(width: 12, height: 12)
                                    Text("Not Voted: \(totalVoters - totalVotes) (\(String(format: "%.1f", 100 - turnoutPercentage))%)")
                                }
                            }
                            .font(.subheadline)
                            .padding(.horizontal)
                        } else {
                            Text("No voter data available")
                                .foregroundColor(.secondary)
                                .padding()
                        }
                    }
                    
                    Divider()
                    
                    // MARK: Vote Distribution Charts
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Vote Distribution")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        if totalVotes > 0 {
                            // Pie Chart showing vote distribution
                            Chart(referendum.options) { option in
                                SectorMark(
                                    angle: .value("Votes", option.voteCount),
                                    innerRadius: .ratio(0.6),
                                    angularInset: 1.5
                                )
                                .foregroundStyle(by: .value("Option", option.optionText))
                            }
                            .frame(height: 250)
                            .padding(.horizontal)
                            
                            // Bar Chart showing vote counts
                            Chart(referendum.options) { option in
                                BarMark(
                                    x: .value("Votes", option.voteCount),
                                    y: .value("Option", option.optionText)
                                )
                                .foregroundStyle(by: .value("Option", option.optionText))
                                .annotation(position: .trailing) {
                                    Text("\(option.voteCount)")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                            .frame(height: CGFloat(referendum.options.count * 60))
                            .padding(.horizontal)
                            
                            // Detailed legend with vote counts and percentages
                            VStack(alignment: .leading, spacing: 8) {
                                ForEach(referendum.options) { option in
                                    HStack {
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(Color.accentColor)
                                            .frame(width: 12, height: 12)
                                        
                                        Text(option.optionText)
                                            .lineLimit(1)
                                        
                                        Spacer()
                                        
                                        Text("\(option.voteCount) votes")
                                        
                                        Text("(\(String(format: "%.1f", Double(option.voteCount) / Double(totalVotes) * 100))%)")
                                            .foregroundColor(.secondary)
                                    }
                                }
                            }
                            .font(.subheadline)
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                            .padding(.horizontal)
                        } else {
                            Text("No votes cast yet")
                                .foregroundColor(.secondary)
                                .padding()
                        }
                    }
                    
                    Spacer()
                }
                .padding(.vertical)
            }
            .navigationTitle("Vote Analytics")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // Export button
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        showingShareSheet = true
                    } label: {
                        Label("Export", systemImage: "square.and.arrow.up")
                    }
                }
                
                // Done button to dismiss
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingShareSheet) {
                let csvContent = referendum.toDetailedCSV(totalVoters: totalVoters)
                let fileName = "\(referendum.title.replacingOccurrences(of: " ", with: "_"))_results.csv"
                
                if let tempURL = saveToTempFile(content: csvContent, fileName: fileName) {
                    ShareSheet(items: [tempURL])
                }
            }
        }
    }
    
    /// Saves CSV content to a temporary file for sharing
    func saveToTempFile(content: String, fileName: String) -> URL? {
        let tempDir = FileManager.default.temporaryDirectory
        let fileURL = tempDir.appendingPathComponent(fileName)
        
        do {
            try content.write(to: fileURL, atomically: true, encoding: .utf8)
            return fileURL
        } catch {
            print("Failed to save CSV: \(error)")
            return nil
        }
    }
}

// MARK: - New Referendum

/// Form view for creating a new referendum
/// Allows EC members to set title, description, and voting options
struct NewReferendumView: View {
    @Environment(\.dismiss) var dismiss
    
    // MARK: Form State
    @State private var title: String = ""
    @State private var description: String = ""
    @State private var options: [String] = ["", ""]  // Start with 2 empty options
    @State private var errorMessage: String?
    @State private var isCreating: Bool = false
    
    /// Callback to reload referendums after creation
    let reloadAction: () async -> Void
    
    var body: some View {
        NavigationStack {
            Form {
                // MARK: Basic Information Section
                Section("Title") {
                    TextField("Referendum Title", text: $title)
                    TextField("Description", text: $description)
                }
                
                // MARK: Options Section
                Section("Options") {
                    ForEach($options.indices, id: \.self) { i in
                        TextField("Option \(i+1)", text: $options[i])
                    }
                    Button("Add Option") { options.append("") }
                }
                
                // MARK: Error Display
                if let errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("New Referendum")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Create") {
                        Task { await createReferendum() }
                    }
                    // Disable if any field is empty or currently creating
                    .disabled(title.isEmpty || description.isEmpty || options.contains(where: { $0.isEmpty }) || isCreating)
                }
            }
            // Loading overlay during creation
            .overlay {
                if isCreating {
                    ProgressView("Creating...")
                        .padding()
                        .background(Color(UIColor.systemBackground))
                        .cornerRadius(10)
                        .shadow(radius: 10)
                }
            }
        }
    }
    
    /// Creates a new referendum via API POST request
    func createReferendum() async {
        isCreating = true
        errorMessage = nil
        
        guard let url = URL(string: "http://localhost:8083/Referendum"),
              let token = TokenManager.shared.getStoredToken() else {
            errorMessage = "Missing authentication"
            isCreating = false
            return
        }
        
        // Configure POST request
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Build request payload
        let payload: [String: Any] = [
            "title": title,
            "description": description,
            "options": options
        ]
        
        request.httpBody = try? JSONSerialization.data(withJSONObject: payload)
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse else {
                errorMessage = "Invalid response"
                isCreating = false
                return
            }
            
            // Handle successful creation (201 Created)
            if httpResponse.statusCode == 201 {
                await reloadAction()
                await MainActor.run {
                    dismiss()
                }
            } else {
                // Handle error response
                let responseText = String(data: data, encoding: .utf8) ?? "<empty response>"
                errorMessage = "Failed: \(httpResponse.statusCode)"
                print("Failed to create referendum, status code: \(httpResponse.statusCode), response: \(responseText)")
            }
        } catch {
            errorMessage = "Network error: \(error.localizedDescription)"
            print("Network error: \(error)")
        }
        
        isCreating = false
    }
}

// MARK: - Edit Referendum with Vote and Status Validation

/// Form view for editing existing referendums
/// Only allows editing of closed referendums with no votes
struct EditReferendumView: View {
    @Environment(\.dismiss) var dismiss
    
    // MARK: Form State
    @State private var title: String
    @State private var description: String
    @State private var options: [String]
    @State private var errorMessage: String?
    @State private var isSaving: Bool = false
    
    let referendum: ReferendumDTO
    let reloadAction: () -> Void
    
    /// Determines if referendum can be edited
    /// Only closed referendums with zero votes can be edited
    var canEdit: Bool {
        let totalVotes = referendum.options.reduce(0) { $0 + $1.voteCount }
        return referendum.status == "closed" && totalVotes == 0
    }
    
    /// Provides user-friendly explanation for why editing is disabled
    var readOnlyReason: String {
        let totalVotes = referendum.options.reduce(0) { $0 + $1.voteCount }
        
        if referendum.status == "open" {
            return "Cannot edit open referendums"
        } else if totalVotes > 0 {
            return "Cannot edit referendums with votes (\(totalVotes) votes cast)"
        } else {
            return ""
        }
    }
    
    init(referendum: ReferendumDTO, reloadAction: @escaping () -> Void) {
        self.referendum = referendum
        self.reloadAction = reloadAction
        // Initialize form fields with existing data
        _title = State(initialValue: referendum.title)
        _description = State(initialValue: referendum.description)
        _options = State(initialValue: referendum.options.map { $0.optionText })
    }
    
    var body: some View {
        NavigationStack {
            Form {
                // MARK: Read-Only Warning
                if !canEdit {
                    Section {
                        HStack {
                            Spacer()
                            VStack(spacing: 12) {
                                Image(systemName: "lock.fill")
                                    .font(.largeTitle)
                                    .foregroundColor(.red)
                                
                                Text("Read-Only")
                                    .font(.headline)
                                
                                Text(readOnlyReason)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                                
                                Text("This referendum cannot be edited")
                                    .font(.caption)
                                    .foregroundColor(.red)
                                    .padding(.top, 4)
                            }
                            .padding(.vertical, 20)
                            Spacer()
                        }
                    }
                }
                
                // MARK: Title and Description
                Section("Title") {
                    TextField("Referendum Title", text: $title)
                        .disabled(!canEdit)
                    TextField("Description", text: $description)
                        .disabled(!canEdit)
                }
                
                // MARK: Options
                Section("Options") {
                    ForEach($options.indices, id: \.self) { i in
                        TextField("Option \(i+1)", text: $options[i])
                            .disabled(!canEdit)
                    }
                    if canEdit {
                        Button("Add Option") {
                            options.append("")
                        }
                    }
                }
                
                // MARK: Error Display
                if let errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle(canEdit ? "Edit Referendum" : "View Referendum")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(canEdit ? "Cancel" : "Close") { dismiss() }
                        .disabled(isSaving)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    if canEdit {
                        Button("Save") {
                            Task { await saveEdits() }
                        }
                        .disabled(title.isEmpty || description.isEmpty || options.contains(where: { $0.isEmpty }) || isSaving)
                    }
                }
            }
            // Loading overlay during save
            .overlay {
                if isSaving {
                    ProgressView("Saving...")
                        .padding()
                        .background(Color(UIColor.systemBackground))
                        .cornerRadius(10)
                        .shadow(radius: 10)
                }
            }
        }
    }
    
    // Saves edited referendum details to the backend.
    // Sends an authenticated PUT request to update the referendum.
    func saveEdits() async {
        // Show loading state and clear previous errors
        isSaving = true
        errorMessage = nil
        
        // Ensure we have a valid API endpoint and JWT token
        guard let url = URL(string: "http://localhost:8083/Referendum/\(referendum.referendumId)"),
              let token = TokenManager.shared.getStoredToken() else {
            errorMessage = "Missing authentication"
            isSaving = false
            return
        }
        
        // Configure HTTP PUT request
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Prepare request payload with updated referendum data
        let payload: [String: Any] = [
            "title": title,
            "description": description,
            "options": options
        ]
        
        // Encode payload as JSON
        request.httpBody = try? JSONSerialization.data(withJSONObject: payload)
        
        do {
            // Execute request asynchronously
            let (data, response) = try await URLSession.shared.data(for: request)
            
            // Check for successful update (200 OK or 204 No Content)
            if let httpResponse = response as? HTTPURLResponse,
               (httpResponse.statusCode == 200 || httpResponse.statusCode == 204) {
                
                // Refresh data and close edit view
                reloadAction()
                dismiss()
                
            } else {
                // Handle unsuccessful response
                let responseText = String(data: data, encoding: .utf8) ?? "<empty>"
                errorMessage = "Failed to save: Status \((response as? HTTPURLResponse)?.statusCode ?? 0)"
                
                // Log details for debugging
                print("Failed to save edits, status code: \((response as? HTTPURLResponse)?.statusCode ?? 0)")
                print("Response body: \(responseText)")
            }
        } catch {
            // Handle network or request errors
            errorMessage = "Network error: \(error.localizedDescription)"
            print("Network error while saving edits: \(error)")
        }
        
        // Reset saving state
        isSaving = false
    }

}
