using System.ComponentModel.DataAnnotations;

namespace Web_Mobile_CW2_Backend.Models;

 public class Voter
    {
        // primary key for voter entity, must be a valid email
        [Key]
        [Required]
        [EmailAddress]
        [StringLength(255)]
        public string VoterEmail { get; set; } = string.Empty;

        // full name of voter, max 200 characters
        [StringLength(200)]
        public string? Fullname { get; set; }
        // date of birth of voter, max 50 characters
        [StringLength(50)]
        public string? Dob { get; set; }

        // hashed password for authentication, max 500 characters
        [Required]
        [StringLength(500)]
        public string PasswordHash { get; set; } = string.Empty;

        // Shangri-La citizen code belonging to voter, max 10 characters
        [Required]
        [StringLength(10)]
        public string Ssc { get; set; } = string.Empty;

        // List containing voter history
        public virtual ICollection<VoterHistory> VotingHistory { get; set; } = new List<VoterHistory>();
        // role of user within system, default to "voter"
        public string Role { get; set; } = "Voter";
        // parameterless constructor required by EF core
        public Voter()
        {
        }

        // Constructor for creating a voter with required and optional details.
        public Voter(string voterEmail, string? fullname = null, string? dob = null, string passwordHash = "", string ssc = "")
        {
            VoterEmail = voterEmail;
            Fullname = fullname;
            Dob = dob;
            PasswordHash = passwordHash;
            Ssc = ssc;
        }
    }