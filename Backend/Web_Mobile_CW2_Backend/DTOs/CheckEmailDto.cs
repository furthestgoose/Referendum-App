namespace Web_Mobile_CW2_Backend.DTOs;
// Data Transfer Object (DTO) used to check the availability of a voter email.
public class CheckEmailDto
{
    // The email address to check for availability.
    public string Email { get; set; } = string.Empty;
}