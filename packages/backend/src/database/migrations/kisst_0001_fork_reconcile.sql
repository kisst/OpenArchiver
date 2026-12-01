-- kisst fork only: never upstream. Reconciles a database that ran the abandoned
-- feat/kisst-fork-bundle image, whose migration 0035_lonely_roulette (created_at 1779705638366)
-- made drizzle skip upstream 0035_careless_the_fallen and 0036_lazy_nitro (both older).
-- Every statement is idempotent, so on any other database this is a no-op. Its journal "when"
-- sits just after the fork migration, so it runs on the forked DB but never makes drizzle skip a
-- later upstream migration. Fork columns original_date_source / date_backfilled_at are left in
-- place: upstream code ignores them and their defaults keep inserts working.

-- upstream 0035_careless_the_fallen
ALTER TABLE "journaling_sources" ADD COLUMN IF NOT EXISTS "organization_domains" jsonb DEFAULT '[]'::jsonb NOT NULL;--> statement-breakpoint
-- upstream 0036_lazy_nitro
ALTER TYPE "public"."audit_log_action" ADD VALUE IF NOT EXISTS 'TOTP_ENROLLED';--> statement-breakpoint
ALTER TYPE "public"."audit_log_action" ADD VALUE IF NOT EXISTS 'TOTP_DISABLED';--> statement-breakpoint
ALTER TYPE "public"."audit_log_action" ADD VALUE IF NOT EXISTS 'MFA_VERIFY_SUCCESS';--> statement-breakpoint
ALTER TYPE "public"."audit_log_action" ADD VALUE IF NOT EXISTS 'MFA_VERIFY_FAIL';--> statement-breakpoint
ALTER TYPE "public"."audit_log_action" ADD VALUE IF NOT EXISTS 'BACKUP_CODE_USED';--> statement-breakpoint
ALTER TYPE "public"."audit_log_action" ADD VALUE IF NOT EXISTS 'BACKUP_CODES_REGENERATED';--> statement-breakpoint
ALTER TYPE "public"."audit_log_action" ADD VALUE IF NOT EXISTS 'SECURITY_POLICY_UPDATED';--> statement-breakpoint
ALTER TYPE "public"."audit_log_target_type" ADD VALUE IF NOT EXISTS 'SecurityPolicy';--> statement-breakpoint
ALTER TABLE "users" ADD COLUMN IF NOT EXISTS "totp_secret" text;--> statement-breakpoint
ALTER TABLE "users" ADD COLUMN IF NOT EXISTS "totp_enabled" boolean DEFAULT false NOT NULL;--> statement-breakpoint
ALTER TABLE "users" ADD COLUMN IF NOT EXISTS "totp_enrolled_at" timestamp;--> statement-breakpoint
ALTER TABLE "users" ADD COLUMN IF NOT EXISTS "totp_backup_codes" jsonb;--> statement-breakpoint
-- fork 0035 made sent_at nullable; upstream expects NOT NULL again.
UPDATE "archived_emails" SET "sent_at" = "archived_at" WHERE "sent_at" IS NULL;--> statement-breakpoint
ALTER TABLE "archived_emails" ALTER COLUMN "sent_at" SET NOT NULL;
