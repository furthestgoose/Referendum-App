using System.ComponentModel.DataAnnotations;

namespace Web_Mobile_CW2_Backend.DTOs;
// Data Transfer Object (DTO) for creating a new voter.
public class CreateVoterDto
{
    // The voter's email address.
    [Required]
    [EmailAddress]
    public string VoterEmail { get; set; } = string.Empty;
    // Optional full name of the voter.
    public string? Fullname { get; set; }
    // Optional date of birth of the voter.
    public string? Dob { get; set; }
    // Voters plain password, must be at least 8 characters, will be hashed before storing in the database.
    [Required]
    [MinLength(8)]
    public string Password { get; set; } = string.Empty; 
    // SCC code for voter registration
    [Required]
    public string Ssc { get; set; } = string.Empty;
}