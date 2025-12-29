using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Web_Mobile_CW2_Backend.Migrations
{
    /// <inheritdoc />
    public partial class InitialCreate : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "Referendums",
                columns: table => new
                {
                    ReferendumId = table.Column<int>(type: "integer", nullable: false),
                    Text = table.Column<string>(type: "text", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Referendums", x => x.ReferendumId);
                });

            migrationBuilder.CreateTable(
                name: "SCCCodes",
                columns: table => new
                {
                    Scc = table.Column<string>(type: "character varying(10)", maxLength: 10, nullable: false),
                    Used = table.Column<bool>(type: "boolean", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_SCCCodes", x => x.Scc);
                });

            migrationBuilder.CreateTable(
                name: "Voters",
                columns: table => new
                {
                    VoterEmail = table.Column<string>(type: "character varying(255)", maxLength: 255, nullable: false),
                    Fullname = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: true),
                    Dob = table.Column<string>(type: "character varying(50)", maxLength: 50, nullable: true),
                    PasswordHash = table.Column<string>(type: "character varying(500)", maxLength: 500, nullable: false),
                    Ssc = table.Column<string>(type: "character varying(10)", maxLength: 10, nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Voters", x => x.VoterEmail);
                });

            migrationBuilder.CreateTable(
                name: "ReferendumOptions",
                columns: table => new
                {
                    OptId = table.Column<int>(type: "integer", nullable: false),
                    OptionText = table.Column<string>(type: "text", nullable: false),
                    ReferendumId = table.Column<int>(type: "integer", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_ReferendumOptions", x => x.OptId);
                    table.ForeignKey(
                        name: "FK_ReferendumOptions_Referendums_ReferendumId",
                        column: x => x.ReferendumId,
                        principalTable: "Referendums",
                        principalColumn: "ReferendumId");
                });

            migrationBuilder.CreateTable(
                name: "VoterHistories",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    VoterEmail = table.Column<string>(type: "character varying(255)", maxLength: 255, nullable: false),
                    ReferendumId = table.Column<int>(type: "integer", nullable: true),
                    VotedOptionId = table.Column<int>(type: "integer", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_VoterHistories", x => x.Id);
                    table.ForeignKey(
                        name: "FK_VoterHistories_ReferendumOptions_VotedOptionId",
                        column: x => x.VotedOptionId,
                        principalTable: "ReferendumOptions",
                        principalColumn: "OptId");
                    table.ForeignKey(
                        name: "FK_VoterHistories_Referendums_ReferendumId",
                        column: x => x.ReferendumId,
                        principalTable: "Referendums",
                        principalColumn: "ReferendumId");
                    table.ForeignKey(
                        name: "FK_VoterHistories_Voters_VoterEmail",
                        column: x => x.VoterEmail,
                        principalTable: "Voters",
                        principalColumn: "VoterEmail",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateIndex(
                name: "IX_ReferendumOptions_ReferendumId",
                table: "ReferendumOptions",
                column: "ReferendumId");

            migrationBuilder.CreateIndex(
                name: "IX_VoterHistories_ReferendumId",
                table: "VoterHistories",
                column: "ReferendumId");

            migrationBuilder.CreateIndex(
                name: "IX_VoterHistories_VotedOptionId",
                table: "VoterHistories",
                column: "VotedOptionId");

            migrationBuilder.CreateIndex(
                name: "IX_VoterHistories_VoterEmail",
                table: "VoterHistories",
                column: "VoterEmail");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "SCCCodes");

            migrationBuilder.DropTable(
                name: "VoterHistories");

            migrationBuilder.DropTable(
                name: "ReferendumOptions");

            migrationBuilder.DropTable(
                name: "Voters");

            migrationBuilder.DropTable(
                name: "Referendums");
        }
    }
}
