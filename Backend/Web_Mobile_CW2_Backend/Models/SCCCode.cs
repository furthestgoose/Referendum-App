using System.ComponentModel.DataAnnotations;

namespace Web_Mobile_CW2_Backend.Models;

public class SCCCode
{
    // Primary key for the code entity is the code itself, max length of 10 characters
    [Key]
    [Required]
    [StringLength(10)]
    public string Scc { get; set; } = string.Empty;
    // Tracks if the code has been used or not
    [Required]
    public bool Used { get; set; }

    // Parameterless constructor setting used to false
    public SCCCode()
    {
        Used = false;
    }

    // Constructor to create SCCCode entity, used defaults to false
    public SCCCode(string scc, bool used = false)
    {
        Scc = scc;
        Used = used;
    }
}