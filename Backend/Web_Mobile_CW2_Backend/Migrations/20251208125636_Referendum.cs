using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Web_Mobile_CW2_Backend.Migrations
{
    /// <inheritdoc />
    public partial class Referendum : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.RenameColumn(
                name: "Text",
                table: "Referendums",
                newName: "Title");

            migrationBuilder.AddColumn<string>(
                name: "Description",
                table: "Referendums",
                type: "text",
                nullable: false,
                defaultValue: "");

            migrationBuilder.AddColumn<DateTime>(
                name: "OpenedAt",
                table: "Referendums",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "Status",
                table: "Referendums",
                type: "text",
                nullable: false,
                defaultValue: "");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "Description",
                table: "Referendums");

            migrationBuilder.DropColumn(
                name: "OpenedAt",
                table: "Referendums");

            migrationBuilder.DropColumn(
                name: "Status",
                table: "Referendums");

            migrationBuilder.RenameColumn(
                name: "Title",
                table: "Referendums",
                newName: "Text");
        }
    }
}
