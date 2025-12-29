using Web_Mobile_CW2_Backend.Models;
using Microsoft.EntityFrameworkCore;
using Web_Mobile_CW2_Backend;

public static class SeedData
{
    public static async Task Initialize(AppDbContext context)
    {
        // Ensure database is created
        await context.Database.EnsureCreatedAsync();

        // Seed SCC Codes
        if (!context.SCCCodes.Any())
        {
            var sccCodes = new List<SCCCode>
            {
                new SCCCode { Scc = "1AZN0FXJVM", Used = false },
                new SCCCode { Scc = "JOV50TOSYR", Used = false },
                new SCCCode { Scc = "SDUBJ5IOYB", Used = false },
                new SCCCode { Scc = "YFUVLYBQZR", Used = false },
                new SCCCode { Scc = "IGBQET8OOY", Used = false },
                new SCCCode { Scc = "R2ZHBUYO2V", Used = false },
                new SCCCode { Scc = "Z9HOC1LF4X", Used = false },
                new SCCCode { Scc = "9IJKHGHJK4", Used = false },
                new SCCCode { Scc = "N5J53QK9FO", Used = false },
                new SCCCode { Scc = "ZDN06T01V9", Used = false },
                new SCCCode { Scc = "4XRDN9O4AW", Used = false },
                new SCCCode { Scc = "921664ML8D", Used = false },
                new SCCCode { Scc = "A546AKU16A", Used = false },
                new SCCCode { Scc = "V0GB2G690L", Used = false },
                new SCCCode { Scc = "12EOU5RGVX", Used = false },
                new SCCCode { Scc = "0IXYCAH8UW", Used = false },
                new SCCCode { Scc = "GKJ3K1YBGE", Used = false },
                new SCCCode { Scc = "46HJV9KH1F", Used = false },
                new SCCCode { Scc = "S6K3AV3IVR", Used = false },
                new SCCCode { Scc = "IKKSZYJTSH", Used = false }
            };

            context.SCCCodes.AddRange(sccCodes);
        }

        // Seed Admin Voter 
        if (!context.Voters.Any(v => v.VoterEmail == "ec@referendum.gov.sr"))
        {
            var admin = new Voter
            {
                VoterEmail = "ec@referendum.gov.sr",
                Fullname = "Admin Account",
                Ssc = "1AAA0BBBBB",
                PasswordHash = "$2a$11$fe5SLLcGJaiebPkmQwbuwepiP.6iHC7FGjPOXb1fmdRXvdu0c0hAC",
                Role = "Admin"
            };

            context.Voters.Add(admin);
        }

        await context.SaveChangesAsync();

        // Seed Referendums & Options 
        if (!context.Referendums.Any())
        {
            var ref1 = new Referendum
            {
                Title = "Should Shangri-La pursue an expansion of its administrative boundaries to incorporate adjacent counties?",
                Description = "description",
                Status = "open"
            };

            var ref2 = new Referendum
            {
                Title = "Should Shangri-La prohibit cigarette sales?",
                Description = "description",
                Status = "open"
            };

            context.Referendums.AddRange(ref1, ref2);
            await context.SaveChangesAsync(); // Save to get IDs 

            // Seed options for referendums
            var options = new List<ReferendumOption>
            {
                new ReferendumOption { OptionText = "option 1 - Expand boundaries", ReferendumId = ref1.ReferendumId },
                new ReferendumOption { OptionText = "option 2 - Remain status quo", ReferendumId = ref1.ReferendumId },
                new ReferendumOption { OptionText = "Yes", ReferendumId = ref2.ReferendumId },
                new ReferendumOption { OptionText = "No", ReferendumId = ref2.ReferendumId }
            };

            context.ReferendumOptions.AddRange(options);
        }
        // save all changes
        await context.SaveChangesAsync();
    }
}
