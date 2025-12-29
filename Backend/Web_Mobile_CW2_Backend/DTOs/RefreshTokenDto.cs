namespace Web_Mobile_CW2_Backend.DTOs;
// Data Transfer Object (DTO) for refreshing a JWT token.
public class RefreshTokenDto
{
    // The email of the voter requesting a token refresh.
    public string Email { get; set; } = string.Empty;
    // The old JWT token to be refreshed.
    public string Token { get; set; } = string.Empty;
}