namespace Web_Mobile_CW2_Backend.DTOs;
// Data Transfer Object (DTO) for voter login requests.
public class LoginDto
{
    // The email address of the voter attempting to log in.
    public string VoterEmail { get; set; }
    // The plain text password of the voter. Will be verified against the hashed password stored in the database.
    public string Password { get; set; }
}