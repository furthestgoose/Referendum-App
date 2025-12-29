using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

#pragma warning disable CA1814 // Prefer jagged arrays over multidimensional

namespace Web_Mobile_CW2_Backend.Migrations
{
    /// <inheritdoc />
    public partial class SeedSccCodes : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.InsertData(
                table: "SCCCodes",
                columns: new[] { "Scc", "Used" },
                values: new object[,]
                {
                    { "0IXYCAH8UW", false },
                    { "12EOU5RGVX", false },
                    { "1AZN0FXJVM", false },
                    { "46HJV9KH1F", false },
                    { "4XRDN9O4AW", false },
                    { "921664ML8D", false },
                    { "9IJKHGHJK4", false },
                    { "A546AKU16A", false },
                    { "GKJ3K1YBGE", false },
                    { "IGBQET8OOY", false },
                    { "IKKSZYJTSH", false },
                    { "JOV50TOSYR", false },
                    { "N5J53QK9FO", false },
                    { "R2ZHBUYO2V", false },
                    { "S6K3AV3IVR", false },
                    { "SDUBJ5IOYB", false },
                    { "V0GB2G690L", false },
                    { "YFUVLYBQZR", false },
                    { "Z9HOC1LF4X", false },
                    { "ZDN06T01V9", false }
                });
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DeleteData(
                table: "SCCCodes",
                keyColumn: "Scc",
                keyValue: "0IXYCAH8UW");

            migrationBuilder.DeleteData(
                table: "SCCCodes",
                keyColumn: "Scc",
                keyValue: "12EOU5RGVX");

            migrationBuilder.DeleteData(
                table: "SCCCodes",
                keyColumn: "Scc",
                keyValue: "1AZN0FXJVM");

            migrationBuilder.DeleteData(
                table: "SCCCodes",
                keyColumn: "Scc",
                keyValue: "46HJV9KH1F");

            migrationBuilder.DeleteData(
                table: "SCCCodes",
                keyColumn: "Scc",
                keyValue: "4XRDN9O4AW");

            migrationBuilder.DeleteData(
                table: "SCCCodes",
                keyColumn: "Scc",
                keyValue: "921664ML8D");

            migrationBuilder.DeleteData(
                table: "SCCCodes",
                keyColumn: "Scc",
                keyValue: "9IJKHGHJK4");

            migrationBuilder.DeleteData(
                table: "SCCCodes",
                keyColumn: "Scc",
                keyValue: "A546AKU16A");

            migrationBuilder.DeleteData(
                table: "SCCCodes",
                keyColumn: "Scc",
                keyValue: "GKJ3K1YBGE");

            migrationBuilder.DeleteData(
                table: "SCCCodes",
                keyColumn: "Scc",
                keyValue: "IGBQET8OOY");

            migrationBuilder.DeleteData(
                table: "SCCCodes",
                keyColumn: "Scc",
                keyValue: "IKKSZYJTSH");

            migrationBuilder.DeleteData(
                table: "SCCCodes",
                keyColumn: "Scc",
                keyValue: "JOV50TOSYR");

            migrationBuilder.DeleteData(
                table: "SCCCodes",
                keyColumn: "Scc",
                keyValue: "N5J53QK9FO");

            migrationBuilder.DeleteData(
                table: "SCCCodes",
                keyColumn: "Scc",
                keyValue: "R2ZHBUYO2V");

            migrationBuilder.DeleteData(
                table: "SCCCodes",
                keyColumn: "Scc",
                keyValue: "S6K3AV3IVR");

            migrationBuilder.DeleteData(
                table: "SCCCodes",
                keyColumn: "Scc",
                keyValue: "SDUBJ5IOYB");

            migrationBuilder.DeleteData(
                table: "SCCCodes",
                keyColumn: "Scc",
                keyValue: "V0GB2G690L");

            migrationBuilder.DeleteData(
                table: "SCCCodes",
                keyColumn: "Scc",
                keyValue: "YFUVLYBQZR");

            migrationBuilder.DeleteData(
                table: "SCCCodes",
                keyColumn: "Scc",
                keyValue: "Z9HOC1LF4X");

            migrationBuilder.DeleteData(
                table: "SCCCodes",
                keyColumn: "Scc",
                keyValue: "ZDN06T01V9");
        }
    }
}
