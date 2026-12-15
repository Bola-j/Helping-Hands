using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace HelpingHands.Api.Migrations
{
    /// <inheritdoc />
    public partial class ThirdPartyDuplicateReview : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<Guid>(
                name: "OriginalBeneficiaryId",
                table: "ThirdPartyIntake",
                type: "uuid",
                nullable: true);

            migrationBuilder.Sql("""
                UPDATE "ThirdPartyIntake" AS intake
                SET "OriginalBeneficiaryId" = request."BeneficiaryId"
                FROM "AssistanceRequest" AS request
                WHERE request."Id" = intake."RequestId";
                """);
            migrationBuilder.AlterColumn<Guid>(name: "OriginalBeneficiaryId", table: "ThirdPartyIntake",
                type: "uuid", nullable: false, oldClrType: typeof(Guid), oldType: "uuid", oldNullable: true);

            migrationBuilder.CreateIndex(
                name: "IX_ThirdPartyIntake_OriginalBeneficiaryId",
                table: "ThirdPartyIntake",
                column: "OriginalBeneficiaryId");

            migrationBuilder.AddForeignKey(
                name: "FK_ThirdPartyIntake_Beneficiary_OriginalBeneficiaryId",
                table: "ThirdPartyIntake",
                column: "OriginalBeneficiaryId",
                principalTable: "Beneficiary",
                principalColumn: "Id",
                onDelete: ReferentialAction.Restrict);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_ThirdPartyIntake_Beneficiary_OriginalBeneficiaryId",
                table: "ThirdPartyIntake");

            migrationBuilder.DropIndex(
                name: "IX_ThirdPartyIntake_OriginalBeneficiaryId",
                table: "ThirdPartyIntake");

            migrationBuilder.DropColumn(
                name: "OriginalBeneficiaryId",
                table: "ThirdPartyIntake");
        }
    }
}
