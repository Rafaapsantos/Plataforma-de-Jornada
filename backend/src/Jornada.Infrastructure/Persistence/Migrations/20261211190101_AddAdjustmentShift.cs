using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Jornada.Infrastructure.Persistence.Migrations
{
    /// <inheritdoc />
    public partial class AddAdjustmentShift : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<Guid>(
                name: "ShiftId",
                table: "AdjustmentRequests",
                type: "uuid",
                nullable: false,
                defaultValue: new Guid("00000000-0000-0000-0000-000000000000"));

            migrationBuilder.CreateIndex(
                name: "IX_AdjustmentRequests_ShiftId",
                table: "AdjustmentRequests",
                column: "ShiftId");

            migrationBuilder.AddForeignKey(
                name: "FK_AdjustmentRequests_Shifts_ShiftId",
                table: "AdjustmentRequests",
                column: "ShiftId",
                principalTable: "Shifts",
                principalColumn: "Id",
                onDelete: ReferentialAction.Restrict);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_AdjustmentRequests_Shifts_ShiftId",
                table: "AdjustmentRequests");

            migrationBuilder.DropIndex(
                name: "IX_AdjustmentRequests_ShiftId",
                table: "AdjustmentRequests");

            migrationBuilder.DropColumn(
                name: "ShiftId",
                table: "AdjustmentRequests");
        }
    }
}
