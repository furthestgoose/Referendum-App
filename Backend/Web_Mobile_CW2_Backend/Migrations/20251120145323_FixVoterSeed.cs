using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Web_Mobile_CW2_Backend.Migrations
{
    /// <inheritdoc />
    public partial class FixVoterSeed : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.UpdateData(
                table: "Voters",
                keyColumn: "VoterEmail",
                keyValue: "ee@referendum.gov.sr",
                column: "PasswordHash",
                value: "$2a$11$fe5SLLcGJaiebPkmQwbuwepiP.6iHC7FGjPOXb1fmdRXvdu0c0hAC");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.UpdateData(
                table: "Voters",
                keyColumn: "VoterEmail",
                keyValue: "ee@referendum.gov.sr",
                column: "PasswordHash",
                value: "$2a$11$5J.aNrlgF9Bj.By8fEa8IuZKI00epLDKfM6SfD4UMZjMpkLS.uhGW");
        }
    }
}
