using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Web_Mobile_CW2_Backend.Models;

public class Referendum
{
    // Primary key for referendum entity
    [Key]
    [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
    public int ReferendumId { get; set; }
    // Title of referendum
    [Required]
    public string Title { get; set; } = string.Empty;
    // Description of referendum
    [Required]
    public string Description { get; set; } = string.Empty;
    // Status of referendum
    [Required]
    public string Status { get; set; } = "closed"; // "open" or "closed"

    public DateTime? OpenedAt { get; set; } // tracks when the referendum was first opened
    // Collection of options for referendum
    public virtual ICollection<ReferendumOption> Options { get; set; } = new List<ReferendumOption>();
    // Collection of voters who participated in the referendum
    public virtual ICollection<VoterHistory> VoterHistory { get; set; } = new List<VoterHistory>();
    // Parameterless constructor required by EF Core.
    public Referendum() { }
    // Constructor to create a Referendum with specified values.
    public Referendum(int referendumId, string title, string description)
    {
        ReferendumId = referendumId;
        Title = title;
        Description = description;
        Status = "closed";
    }

    // Helper method to check if referendum is editable
    [NotMapped]
    public bool IsEditable => Status == "closed";
}
