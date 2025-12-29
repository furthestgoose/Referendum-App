using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Web_Mobile_CW2_Backend.Models;

public class VoterHistory
    {
        // primary key for voter history
        [Key]
        [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
        public Guid Id { get; set; }

        // email address of voter, acts as foreign key linking to voter
        [Required]
        [StringLength(255)]
        [EmailAddress]
        public string VoterEmail { get; set; } = string.Empty;
        
        [ForeignKey(nameof(VoterEmail))]
        public virtual Voter? Voter { get; set; }
        
        // identifier of the referendum the voter voted in
        public int? ReferendumId { get; set; }
        
        [ForeignKey(nameof(ReferendumId))]
        public virtual Referendum? Referendum { get; set; }

        public int? VotedOptionId { get; set; }

        // identifier of option selected by voter
        [ForeignKey(nameof(VotedOptionId))]
        public virtual ReferendumOption? VotedOption { get; set; }

        // parameterless constructor generating a new unique identifier for the record
        public VoterHistory()
        {
            Id = Guid.NewGuid();
        }
        // constructor for creating a voter history record
        public VoterHistory(Voter? voter = null, Referendum? referendum = null, ReferendumOption? votedOption = null)
        {
            Id = Guid.NewGuid();
            Voter = voter;
            Referendum = referendum;
            VotedOption = votedOption;
        }
    }