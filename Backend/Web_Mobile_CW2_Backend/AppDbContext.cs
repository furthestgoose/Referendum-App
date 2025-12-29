using Microsoft.EntityFrameworkCore;
using Web_Mobile_CW2_Backend.Models;

namespace Web_Mobile_CW2_Backend;

/// <summary>
/// Entity Framework Core database context.
/// Represents the application's database session and provides
/// access to all entity tables via DbSet properties.
/// </summary>
public class AppDbContext : DbContext
{
    /// <summary>
    /// Constructor used by dependency injection.
    /// The DbContextOptions are configured in Program.cs
    /// (e.g. database provider, connection string).
    /// </summary>
    public AppDbContext(DbContextOptions<AppDbContext> options)
        : base(options)
    {
    }

    /// <summary>
    /// Stores referendum records.
    /// Each referendum represents a voting event.
    /// </summary>
    public DbSet<Referendum> Referendums { get; set; }

    /// <summary>
    /// Stores the available options for each referendum.
    /// Linked to a Referendum via a foreign key.
    /// </summary>
    public DbSet<ReferendumOption> ReferendumOptions { get; set; }

    /// <summary>
    /// Stores Shangri-La Citizen Codes
    /// used to validate or authorise voter actions.
    /// </summary>
    public DbSet<SCCCode> SCCCodes { get; set; }

    /// <summary>
    /// Stores registered voters.
    /// Represents users eligible to participate in referendums.
    /// </summary>
    public DbSet<Voter> Voters { get; set; }

    /// <summary>
    /// Stores voter activity history.
    /// Used to track voting actions and prevent duplicate votes.
    /// </summary>
    public DbSet<VoterHistory> VoterHistories { get; set; }
}