namespace Web_Mobile_CW2_Backend.DTOs
{
    // DTO representing a referendum for API responses.
    public class ReferendumDto
    {
        // Unique ID of the referendum.
        public int ReferendumId { get; set; }
        // Title of the referendum.
        public string Title { get; set; }
        // Description of the referendum.
        public string Description { get; set; }
        // Current status: "open" or "closed".
        public string Status { get; set; }
        // Indicates whether the current user has voted in this referendum.
        public bool HasVoted { get; set; }
        // List of referendum options with vote counts.
        public List<ReferendumOptionDto> Options { get; set; }
    }
    // DTO representing an option within a referendum.
    public class ReferendumOptionDto
    {
        // Unique ID of the option.
        public int OptId { get; set; }
        // Text description of the option.
        public string OptionText { get; set; } = string.Empty;
        // Number of votes this option has received.
        public int VoteCount { get; set; }
    }
    // DTO used to create a new referendum.
    public class CreateReferendumDto
    {
        // ID of referendum
        public int ReferendumId { get; set; }
        // Title of the referendum.
        public string Title { get; set; } = string.Empty;
        // Description of the referendum.
        public string Description { get; set; } = string.Empty;
        // List of option texts for the referendum.
        public List<string> Options { get; set; } = new();
    }
    // DTO used to edit an existing referendum.
    public class EditReferendumDto
    {
        // Updated title of the referendum.
        public string Title { get; set; } = string.Empty;
        // Updated description of the referendum.
        public string Description { get; set; } = string.Empty;
        // Updated list of options for the referendum.
        public List<string> Options { get; set; } = new();
    }
    // DTO used to update the status of a referendum.
    public class SetStatusDto
    {
        // New status of the referendum: "open" or "closed". Defaults to "closed".
        public string Status { get; set; } = "closed"; 
    }
}
