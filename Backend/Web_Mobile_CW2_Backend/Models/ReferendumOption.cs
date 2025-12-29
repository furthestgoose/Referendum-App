using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Web_Mobile_CW2_Backend.Models;

public class ReferendumOption
{
    // primary key for ReferendumOption entity
    [Key]
    [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
    public int OptId { get; set; }
    // Text for the option
    [Required]
    public string OptionText { get; set; } = string.Empty;
    // Foreign Key referencing parent referendum
    public int? ReferendumId { get; set; }

    [ForeignKey(nameof(ReferendumId))]
    public virtual Referendum? Referendum { get; set; }
    // Collection of voter histories associated with this option
    public virtual ICollection<VoterHistory> VoterHistory { get; set; } = new List<VoterHistory>();

    // Cached vote count for this option
    [NotMapped]
    public int VoteCount => VoterHistory?.Count ?? 0;
    // Parameterless constructor required by EF Core.
    public ReferendumOption() { }
    // Constructor to create a ReferendumOption with specified values.
    public ReferendumOption(int optId, string optionText, Referendum? referendum = null)
    {
        OptId = optId;
        OptionText = optionText;
        Referendum = referendum;
    }
}