using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Web_Mobile_CW2_Backend.Migrations
{
    /// <inheritdoc />
    public partial class TypoSeed : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DeleteData(
                table: "Voters",
                keyColumn: "VoterEmail",
                keyValue: "ee@referendum.gov.sr");

            migrationBuilder.InsertData(
                table: "Voters",
                columns: new[] { "VoterEmail", "Dob", "Fullname", "PasswordHash", "Ssc" },
                values: new object[] { "ec@referendum.gov.sr", null, "Admin Account", "$2a$11$fe5SLLcGJaiebPkmQwbuwepiP.6iHC7FGjPOXb1fmdRXvdu0c0hAC", "1AAA0BBBBB" });
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DeleteData(
                table: "Voters",
                keyColumn: "VoterEmail",
                keyValue: "ec@referendum.gov.sr");

            migrationBuilder.InsertData(
                table: "Voters",
                columns: new[] { "VoterEmail", "Dob", "Fullname", "PasswordHash", "Ssc" },
                values: new object[] { "ee@referendum.gov.sr", null, "Admin Account", "$2a$11$fe5SLLcGJaiebPkmQwbuwepiP.6iHC7FGjPOXb1fmdRXvdu0c0hAC", "1AAA0BBBBB" });
        }
    }
}
