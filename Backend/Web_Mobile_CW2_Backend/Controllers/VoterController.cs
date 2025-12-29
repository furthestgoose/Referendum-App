using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using Web_Mobile_CW2_Backend.DTOs;
using Web_Mobile_CW2_Backend.Models;

namespace Web_Mobile_CW2_Backend.Controllers;
[ApiController]
[Route("[controller]")]
public class VoterController : ControllerBase
{
    private readonly AppDbContext _dbContext;
    public VoterController(AppDbContext dbContext)
    {
        _dbContext = dbContext;
    }
    // Get all voters 
    [HttpGet]
    public async Task<ActionResult<IEnumerable<Voter>>> GetVoters()
    {
        var voters = await _dbContext.Voters.ToListAsync();
        return Ok(voters);
    }
    // Register a new voter with SSC code and registration key
    [HttpPost]
    public async Task<ActionResult<Voter>> PostVoter(CreateVoterDto voterDto,[FromHeader] string registrationKey)
    {
        // validate registration key
        if (registrationKey != "Red_Panda/Tiger13")
            return Unauthorized(new { message = "Invalid registration key" });
        // check for duplicate email
        if (await _dbContext.Voters.AnyAsync(v => v.VoterEmail == voterDto.VoterEmail))
        {
            return Conflict(new { message = "A voter with this email already exists" });
        }
        // Validate scc code
        var sccCode = await _dbContext.SCCCodes.FirstOrDefaultAsync(s => s.Scc == voterDto.Ssc);
        if (sccCode == null || sccCode.Used)
        {
            return BadRequest(new { message = "Invalid or already used SSC code" });
        }
        // Create new voter with hashed password
        var newVoter = new Voter
        {
            VoterEmail = voterDto.VoterEmail,
            Fullname = voterDto.Fullname,
            Dob = voterDto.Dob,
            PasswordHash = BCrypt.Net.BCrypt.HashPassword(voterDto.Password),
            Ssc = voterDto.Ssc
            
        };
        // mark SCC code as used
        sccCode.Used = true;
        
        _dbContext.Voters.Add(newVoter);
        await _dbContext.SaveChangesAsync();
        // generate jwt token
        var token = GenerateJwtToken(newVoter);
        return CreatedAtAction(nameof(GetVoter), new { email = newVoter.VoterEmail }, new
        {
            newVoter.VoterEmail,
            newVoter.Fullname,
            newVoter.Dob,
            newVoter.Ssc,
            token
        });
    }
    
    // Retrieve voter details by email
    [Authorize]
    [HttpGet("{email}")]
    public async Task<ActionResult<Voter>> GetVoter(string email)
    {
        var voter = await _dbContext.Voters
            .FirstOrDefaultAsync(v => v.VoterEmail == email);

        if (voter == null)
        {
            return NotFound(new { message = "Voter not found" });
        }

        // Do not expose password hash
        voter.PasswordHash = string.Empty;

        return voter;
    }
    
    // Authenticate voter and return JWT token
    [HttpPost("login")]
    public async Task<ActionResult> Login([FromBody] LoginDto loginDto)
    {
        var voter = await _dbContext.Voters
            .FirstOrDefaultAsync(v => v.VoterEmail == loginDto.VoterEmail);

        if (voter == null)
            return BadRequest(new { message = "No account found for this email." });

        if (!BCrypt.Net.BCrypt.Verify(loginDto.Password, voter.PasswordHash))
            return BadRequest(new { message = "Incorrect password." });

        var token = GenerateJwtToken(voter); 

        return Ok(new
        {
            voter.VoterEmail,
            voter.Fullname,
            voter.Dob,
            voter.Ssc,
            token 
        });
    }
    // Refresh JWT token if the old token is valid 
    [HttpPost("refresh-token")]
    public async Task<ActionResult> RefreshToken([FromBody] RefreshTokenDto refreshDto)
    {
        var handler = new JwtSecurityTokenHandler();
    
        try
        {
            var key = new SymmetricSecurityKey(Encoding.UTF8.GetBytes("qhpbbnyfqvuofybzulerxxsfhaizprnyjafhajkghu4uytaiuworhbfnmhcdjshbhjewtbhmsbbhfaefhnmnsdbnbsg"));
        
            var validationParameters = new TokenValidationParameters
            {
                ValidateIssuerSigningKey = true,
                IssuerSigningKey = key,
                ValidateIssuer = true,
                ValidIssuer = "MyShangriLaApp",
                ValidateAudience = true,
                ValidAudience = "MyShangriLaApp",
                ValidateLifetime = false, // Allow expired tokens for refresh
                ClockSkew = TimeSpan.Zero
            };
        
            var principal = handler.ValidateToken(refreshDto.Token, validationParameters, out var validatedToken);
            var emailClaim = principal.FindFirst(ClaimTypes.Email)?.Value;
        
            if (string.IsNullOrEmpty(emailClaim) || emailClaim != refreshDto.Email)
            {
                return BadRequest(new { message = "Invalid token or email mismatch" });
            }
        
            // Verify user still exists
            var voter = await _dbContext.Voters
                .FirstOrDefaultAsync(v => v.VoterEmail == refreshDto.Email);
            
            if (voter == null)
            {
                return BadRequest(new { message = "User not found" });
            }
        
            // Generate new token
            var newToken = GenerateJwtToken(voter);
        
            return Ok(new { token = newToken });
        }
        catch (Exception ex)
        {
            return BadRequest(new { message = "Invalid token", error = ex.Message });
        }
    }
    // Get total number of registered voters
    [HttpGet("count")]
    [Authorize]
    public async Task<ActionResult> GetVoterCount()
    {
        var count = await _dbContext.Voters.CountAsync();
        return Ok(new { count });
    }
    
    // Check if an email is available for registration
    [HttpPost("check-email")]
    [AllowAnonymous]
    public async Task<ActionResult> CheckEmailAvailability([FromBody] CheckEmailDto dto)
    {
        if (string.IsNullOrWhiteSpace(dto.Email))
            return BadRequest(new { message = "Email is required" });

        var normalizedEmail = dto.Email.Trim().ToLower();
    
        // Basic email validation
        if (!normalizedEmail.Contains("@") || !normalizedEmail.Contains("."))
            return BadRequest(new { message = "Invalid email format" });

        var emailExists = await _dbContext.Voters
            .AnyAsync(v => v.VoterEmail.ToLower() == normalizedEmail);

        if (emailExists)
            return Conflict(new { message = "Email already registered" });

        return Ok(new { message = "Email available" });
    }

    
    // Generate JWT token for a voter
    public string GenerateJwtToken(Voter voter)
    {
        var key = new SymmetricSecurityKey(
            Encoding.UTF8.GetBytes("qhpbbnyfqvuofybzulerxxsfhaizprnyjafhajkghu4uytaiuworhbfnmhcdjshbhjewtbhmsbbhfaefhnmnsdbnbsg")
        );

        var creds = new SigningCredentials(key, SecurityAlgorithms.HmacSha256);

        var claims = new[]
        {
            new Claim(ClaimTypes.Email, voter.VoterEmail),
            new Claim(ClaimTypes.Role, voter.Role)
        };

        var token = new JwtSecurityToken(
            issuer: "MyShangriLaApp",
            audience: "MyShangriLaApp",
            claims: claims,
            expires: DateTime.UtcNow.AddHours(8),
            signingCredentials: creds
        );

        return new JwtSecurityTokenHandler().WriteToken(token);
    }
}

