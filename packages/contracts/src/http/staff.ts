import { z } from "../zod.js";
import { Role } from "./reference.js";

/** Roles an Admin can give from Desk (BOLT-0123). Never ASPIRANT, VISITOR or SYSTEM. Same list as DESK_ROLES. */
export const StaffRole = z
  .enum(["CREATOR", "REVIEWER", "PUBLISHER", "INSTITUTION_ADMIN", "SUPPORT_AGENT", "MODERATOR", "OPS", "ADMIN"])
  .openapi("StaffRole");

export const StaffMember = z
  .object({
    userId: z.uuid(),
    email: z.string().nullable(),
    roles: z.array(z.object({ role: Role, grantedAt: z.iso.datetime() })),
    /** Switched off in Desk: the account stays, the Desk roles stop counting. */
    disabled: z.boolean(),
    disabledAt: z.iso.datetime().nullable(),
    disabledReason: z.string().nullable(),
  })
  .openapi("StaffMember");

export const StaffList = z.object({ members: z.array(StaffMember) }).openapi("StaffList");

export const GrantStaffRoleBody = z.object({ email: z.email().max(254), role: StaffRole }).strict().openapi("GrantStaffRoleBody");

export const RevokeStaffRoleBody = z.object({ userId: z.uuid(), role: StaffRole }).strict().openapi("RevokeStaffRoleBody");

export const ResetStaffTotpBody = z.object({ userId: z.uuid() }).strict().openapi("ResetStaffTotpBody");

export const StaffTotpReset = z.object({ reset: z.boolean() }).openapi("StaffTotpReset");

export const StaffRoleChanged = z.object({ changed: z.boolean() }).openapi("StaffRoleChanged");
