using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Web_Mobile_CW2_Backend.DTOs;
using Web_Mobile_CW2_Backend.Models;

namespace Web_Mobile_CW2_Backend.Controllers
{
    [ApiController]
    [Route("[controller]")]
    [Authorize]
    public class ReferendumController : ControllerBase
    {
        private readonly AppDbContext _dbContext;

        /// <summary>
        /// Constructor to inject the database context.
        /// </summary>
        public ReferendumController(AppDbContext dbContext)
        {
            _dbContext = dbContext;
        }

        // ===============================
        // MSLR 2.1: Get referendums by status
        // GET /mslr/referendums?status=open
        // ===============================
        [HttpGet("/mslr/referendums")]
        public async Task<ActionResult> GetReferendumsByStatus([FromQuery] string status)
        {
            // Validate status query parameter
            if (string.IsNullOrEmpty(status) || (status != "open" && status != "closed"))
                return BadRequest(new { message = "Invalid status. Use 'open' or 'closed'" });

            // Get referendums filtered by status including their options
            var referendums = await _dbContext.Referendums
                .Include(r => r.Options)
                .Where(r => r.Status == status)
                .ToListAsync();

            // Calculate vote counts for each option
            var referendumIds = referendums.Select(r => r.ReferendumId).ToList();
            var voteCounts = await _dbContext.VoterHistories
                .Where(vh => referendumIds.Contains(vh.ReferendumId.Value))
                .GroupBy(vh => vh.VotedOptionId)
                .Select(g => new { OptId = g.Key, Count = g.Count() })
                .ToListAsync();

            // Build response object
            var result = new
            {
                Referendums = referendums.Select(r => new
                {
                    referendum_id = r.ReferendumId.ToString(),
                    status = r.Status,
                    referendum_title = r.Title,
                    referendum_desc = r.Description,
                    referendum_options = new
                    {
                        options = r.Options.Select(o => new Dictionary<string, string>
                        {
                            { o.OptId.ToString(), o.OptionText },
                            { "votes", (voteCounts.FirstOrDefault(vc => vc.OptId == o.OptId)?.Count ?? 0).ToString() }
                        }).ToList()
                    }
                }).ToList()
            };

            return Ok(result);
        }

        // ===============================
        // MSLR 2.2: Get referendum by ID
        // GET /mslr/referendum/{id}
        // ===============================
        [HttpGet("/mslr/referendum/{id}")]
        public async Task<ActionResult> GetReferendumById(int id)
        {
            // Get referendum including options
            var referendum = await _dbContext.Referendums
                .Include(r => r.Options)
                .FirstOrDefaultAsync(r => r.ReferendumId == id);

            if (referendum == null)
                return NotFound(new { message = "Referendum not found" });

            // Calculate vote counts for each option
            var voteCounts = await _dbContext.VoterHistories
                .Where(vh => vh.ReferendumId == id)
                .GroupBy(vh => vh.VotedOptionId)
                .Select(g => new { OptId = g.Key, Count = g.Count() })
                .ToListAsync();

            // Build response object
            var result = new
            {
                referendum_id = referendum.ReferendumId.ToString(),
                status = referendum.Status,
                referendum_title = referendum.Title,
                referendum_desc = referendum.Description,
                referendum_options = new
                {
                    options = referendum.Options.Select(o => new Dictionary<string, string>
                    {
                        { o.OptId.ToString(), o.OptionText },
                        { "votes", (voteCounts.FirstOrDefault(vc => vc.OptId == o.OptId)?.Count ?? 0).ToString() }
                    }).ToList()
                }
            };

            return Ok(result);
        }

        // ===============================
        // Original endpoints for backward compatibility
        // ===============================

        /// <summary>
        /// Get all referendums including options and vote counts.
        /// Also tracks if the current user has voted.
        /// </summary>
        [HttpGet]
        public async Task<ActionResult<IEnumerable<ReferendumDto>>> GetAll()
        {
            var userEmail = User.FindFirst(ClaimTypes.Email)?.Value;

            // Get all referendums with their options
            var referendums = await _dbContext.Referendums
                .Include(r => r.Options)
                .ToListAsync();

            var referendumIds = referendums.Select(r => r.ReferendumId).ToList();

            // Calculate total votes per option
            var voteCounts = await _dbContext.VoterHistories
                .Where(vh => referendumIds.Contains(vh.ReferendumId.Value))
                .GroupBy(vh => vh.VotedOptionId)
                .Select(g => new { OptId = g.Key, Count = g.Count() })
                .ToListAsync();

            // Identify referendums the current user has voted in
            var userVotes = userEmail != null
                ? await _dbContext.VoterHistories
                    .Where(vh => vh.VoterEmail == userEmail && vh.ReferendumId != null)
                    .Select(vh => vh.ReferendumId.Value)
                    .ToListAsync()
                : new List<int>();

            // Build the response DTO
            var result = referendums.Select(r => new ReferendumDto
            {
                ReferendumId = r.ReferendumId,
                Title = r.Title,
                Description = r.Description,
                Status = r.Status,
                HasVoted = userVotes.Contains(r.ReferendumId),
                Options = r.Options.Select(o => new ReferendumOptionDto
                {
                    OptId = o.OptId,
                    OptionText = o.OptionText,
                    VoteCount = voteCounts.FirstOrDefault(vc => vc.OptId == o.OptId)?.Count ?? 0
                }).ToList()
            });

            return Ok(result);
        }

        // ===============================
        // POST: Create a new referendum
        // Requires Admin role
        // ===============================
        [Authorize(Roles = "Admin")]
        [HttpPost]
        public async Task<ActionResult> Create(CreateReferendumDto dto)
        {
            try
            {
                var referendum = new Referendum
                {
                    Title = dto.Title,
                    Description = dto.Description,
                    Status = "closed"
                };

                // Add options
                foreach (var optionText in dto.Options)
                {
                    referendum.Options.Add(new ReferendumOption
                    {
                        OptionText = optionText,
                        Referendum = referendum
                    });
                }

                _dbContext.Referendums.Add(referendum);
                await _dbContext.SaveChangesAsync();

                // Build result DTO
                var result = new ReferendumDto
                {
                    ReferendumId = referendum.ReferendumId,
                    Title = referendum.Title,
                    Description = referendum.Description,
                    Status = referendum.Status,
                    Options = referendum.Options.Select(o => new ReferendumOptionDto
                    {
                        OptId = o.OptId,
                        OptionText = o.OptionText,
                        VoteCount = 0
                    }).ToList()
                };

                return CreatedAtAction(nameof(GetAll), new { id = referendum.ReferendumId }, result);
            }
            catch (DbUpdateException ex)
            {
                return StatusCode(500, new { 
                    message = "Database error",
                    error = ex.InnerException?.Message ?? ex.Message 
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { 
                    message = "Server error",
                    error = ex.Message,
                    stackTrace = ex.StackTrace
                });
            }
        }

        // ===============================
        // PUT: Edit a referendum
        // Requires Admin role
        // ===============================
        [Authorize(Roles = "Admin")]
        [HttpPut("{id}")]
        public async Task<ActionResult> Edit(int id, EditReferendumDto dto)
        {
            try
            {
                var referendum = await _dbContext.Referendums
                    .Include(r => r.Options)
                    .FirstOrDefaultAsync(r => r.ReferendumId == id);

                if (referendum == null)
                    return NotFound(new { message = "Referendum not found" });

                referendum.Title = dto.Title;
                referendum.Description = dto.Description;

                // Replace options
                referendum.Options.Clear();
                foreach (var optText in dto.Options)
                {
                    referendum.Options.Add(new ReferendumOption
                    {
                        OptionText = optText,
                        Referendum = referendum
                    });
                }

                await _dbContext.SaveChangesAsync();
                return NoContent();
            }
            catch (DbUpdateException ex)
            {
                return StatusCode(500, new { 
                    message = "Database error",
                    error = ex.InnerException?.Message ?? ex.Message 
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { 
                    message = "Server error",
                    error = ex.Message,
                    stackTrace = ex.StackTrace
                });
            }
        }

        // ===============================
        // PATCH: Change referendum status (open/closed)
        // Requires Admin role
        // ===============================
        [Authorize(Roles = "Admin")]
        [HttpPatch("{id}/status")]
        public async Task<ActionResult> SetStatus(int id, [FromBody] SetStatusDto dto)
        {
            var referendum = await _dbContext.Referendums
                .FirstOrDefaultAsync(r => r.ReferendumId == id);

            if (referendum == null)
                return NotFound(new { message = "Referendum not found" });

            if (dto.Status != "open" && dto.Status != "closed")
                return BadRequest(new { message = "Invalid status value" });

            // Update status and track opening time
            if (dto.Status == "open" && referendum.Status != "open")
                referendum.OpenedAt = DateTime.UtcNow;

            referendum.Status = dto.Status;
            await _dbContext.SaveChangesAsync();
            return NoContent();
        }

        // ===============================
        // POST: Vote in a referendum
        // ===============================
        [HttpPost("{referendumId}/vote")]
        public async Task<ActionResult> Vote(int referendumId, [FromBody] VoteDto dto)
        {
            try
            {
                var voterEmail = User.FindFirst(ClaimTypes.Email)?.Value;
                if (string.IsNullOrEmpty(voterEmail))
                    return Unauthorized(new { message = "Invalid token" });

                var voter = await _dbContext.Voters
                    .FirstOrDefaultAsync(v => v.VoterEmail == voterEmail);

                if (voter == null)
                    return NotFound(new { message = "Voter not found" });

                var referendum = await _dbContext.Referendums
                    .Include(r => r.Options)
                    .FirstOrDefaultAsync(r => r.ReferendumId == referendumId);

                if (referendum == null)
                    return NotFound(new { message = "Referendum not found" });

                if (referendum.Status != "open")
                    return BadRequest(new { message = "This referendum is not open for voting" });

                var option = referendum.Options.FirstOrDefault(o => o.OptId == dto.OptId);
                if (option == null)
                    return NotFound(new { message = "Option not found" });

                // Check if voter already voted
                var hasVoted = await _dbContext.VoterHistories
                    .AnyAsync(vh => vh.VoterEmail == voterEmail && vh.ReferendumId == referendumId);

                if (hasVoted)
                    return BadRequest(new { message = "You have already voted in this referendum" });

                // Record vote
                var voterHistory = new VoterHistory
                {
                    VoterEmail = voterEmail,
                    ReferendumId = referendumId,
                    VotedOptionId = dto.OptId
                };

                _dbContext.VoterHistories.Add(voterHistory);
                await _dbContext.SaveChangesAsync();

                // Close referendum if 50% of voters have voted
                var totalVoters = await _dbContext.Voters.CountAsync();
                var votesCast = await _dbContext.VoterHistories
                    .Where(vh => vh.ReferendumId == referendumId)
                    .CountAsync();

                if (votesCast >= totalVoters * 0.5)
                {
                    referendum.Status = "closed";
                    await _dbContext.SaveChangesAsync();
                }

                return Ok(new { message = "Vote recorded successfully" });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { 
                    message = "Error recording vote",
                    error = ex.Message 
                });
            }
        }

        // ===============================
        // GET: Get all open referendums
        // ===============================
        [HttpGet("open")]
        public async Task<ActionResult<IEnumerable<ReferendumDto>>> GetOpenReferendums()
        {
            var voterEmail = User.FindFirst(ClaimTypes.Email)?.Value;

            // Get open referendums including options
            var referendums = await _dbContext.Referendums
                .Include(r => r.Options)
                .Where(r => r.Status == "open")
                .ToListAsync();

            var referendumIds = referendums.Select(r => r.ReferendumId).ToList();

            // Calculate votes per option
            var voteCounts = await _dbContext.VoterHistories
                .Where(vh => referendumIds.Contains(vh.ReferendumId.Value))
                .GroupBy(vh => vh.VotedOptionId)
                .Select(g => new { OptId = g.Key, Count = g.Count() })
                .ToListAsync();

            // Build DTO with vote counts and whether current user has voted
            var result = referendums.Select(r => new ReferendumDto
            {
                ReferendumId = r.ReferendumId,
                Title = r.Title,
                Description = r.Description,
                Status = r.Status,
                HasVoted = !string.IsNullOrEmpty(voterEmail) &&
                           _dbContext.VoterHistories.Any(vh => vh.VoterEmail == voterEmail && vh.ReferendumId == r.ReferendumId),
                Options = r.Options.Select(o => new ReferendumOptionDto
                {
                    OptId = o.OptId,
                    OptionText = o.OptionText,
                    VoteCount = voteCounts.FirstOrDefault(vc => vc.OptId == o.OptId)?.Count ?? 0
                }).ToList()
            });

            return Ok(result);
        }
    }
}
