using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace HelpingHands.Api.Migrations
{
    /// <inheritdoc />
    public partial class ThirdPartyIntake : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.Sql("""
                INSERT INTO "Role" ("Id", "Name", "NormalizedName", "ConcurrencyStamp")
                VALUES ('9996c252-9642-4cd9-8a39-5604e1710f07', 'ThirdPartyRequester', 'THIRDPARTYREQUESTER', '9996c252-9642-4cd9-8a39-5604e1710f07')
                ON CONFLICT ("NormalizedName") DO NOTHING;
                """);
            migrationBuilder.CreateTable(
                name: "ThirdPartyIntake",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    RequestId = table.Column<Guid>(type: "uuid", nullable: false),
                    SubmitterId = table.Column<Guid>(type: "uuid", nullable: false),
                    IdempotencyKey = table.Column<string>(type: "character varying(128)", maxLength: 128, nullable: false),
                    PayloadHash = table.Column<string>(type: "character varying(64)", maxLength: 64, nullable: false),
                    PriorHelpDescription = table.Column<string>(type: "character varying(4000)", maxLength: 4000, nullable: true),
                    PriorHelpQuantity = table.Column<decimal>(type: "numeric(18,3)", precision: 18, scale: 3, nullable: true),
                    PriorHelpDate = table.Column<DateOnly>(type: "date", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_ThirdPartyIntake", x => x.Id);
                    table.CheckConstraint("CK_ThirdPartyIntake_PriorQuantity", "\"PriorHelpQuantity\" IS NULL OR \"PriorHelpQuantity\" > 0");
                    table.ForeignKey(
                        name: "FK_ThirdPartyIntake_AssistanceRequest_RequestId",
                        column: x => x.RequestId,
                        principalTable: "AssistanceRequest",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_ThirdPartyIntake_UserAccount_SubmitterId",
                        column: x => x.SubmitterId,
                        principalTable: "UserAccount",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateIndex(
                name: "IX_ThirdPartyIntake_RequestId",
                table: "ThirdPartyIntake",
                column: "RequestId",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_ThirdPartyIntake_SubmitterId_IdempotencyKey",
                table: "ThirdPartyIntake",
                columns: new[] { "SubmitterId", "IdempotencyKey" },
                unique: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "ThirdPartyIntake");
        }
    }
}
