using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Jornada.Infrastructure.Persistence.Migrations
{
    /// <inheritdoc />
    public partial class ReviewFixes : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "RevokedTokens",
                columns: table => new
                {
                    Id = table.Column<string>(type: "character varying(64)", maxLength: 64, nullable: false),
                    ExpiresAtUtc = table.Column<DateTime>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_RevokedTokens", x => x.Id);
                });

            migrationBuilder.CreateIndex(
                name: "IX_Adjustments_OnePendingPerEntry",
                table: "AdjustmentRequests",
                columns: new[] { "ShiftId", "TimeEntryId" },
                unique: true,
                filter: "\"Status\" = 'Pending' AND \"TimeEntryId\" IS NOT NULL");

            migrationBuilder.CreateIndex(
                name: "IX_Adjustments_OnePendingPerMissingEntry",
                table: "AdjustmentRequests",
                columns: new[] { "ShiftId", "Type" },
                unique: true,
                filter: "\"Status\" = 'Pending' AND \"TimeEntryId\" IS NULL");

            migrationBuilder.CreateIndex(
                name: "IX_RevokedTokens_ExpiresAtUtc",
                table: "RevokedTokens",
                column: "ExpiresAtUtc");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "RevokedTokens");

            migrationBuilder.DropIndex(
                name: "IX_Adjustments_OnePendingPerEntry",
                table: "AdjustmentRequests");

            migrationBuilder.DropIndex(
                name: "IX_Adjustments_OnePendingPerMissingEntry",
                table: "AdjustmentRequests");
        }
    }
}
