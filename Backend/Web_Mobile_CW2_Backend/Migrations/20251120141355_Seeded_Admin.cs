using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Web_Mobile_CW2_Backend.Migrations
{
    /// <inheritdoc />
    public partial class Seeded_Admin : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.InsertData(
                table: "Voters",
                columns: new[] { "VoterEmail", "Dob", "Fullname", "PasswordHash", "Ssc" },
                values: new object[] { "ee@referendum.gov.sr", null, "Admin Account", "$2a$11$5J.aNrlgF9Bj.By8fEa8IuZKI00epLDKfM6SfD4UMZjMpkLS.uhGW", "1AAA0BBBBB" });
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DeleteData(
                table: "Voters",
                keyColumn: "VoterEmail",
                keyValue: "ee@referendum.gov.sr");
        }
    }
}
