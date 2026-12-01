import type { Role } from "@heymey/contracts";
import type { Actor } from "../../../shared/ports.js";
import type { AuditApi } from "../../audit/index.js";
import { DESK_ROLES, ROLES } from "@heymey/contracts";
import { DomainError } from "../../../shared/index.js";
import { canUseDesk, sortRoles } from "../domain/roles.js";

/** Port: active role assignments. */
export interface RoleRepository {
  /** Active (not revoked) roles of a user, any order. */
  activeRoles(userId: string): Promise<Role[]>;
  /** Creates an active assignment unless one exists. Returns true if a row was created. */
  grantIfAbsent(input: { userId: string; role: Role; grantedBy: string; scopeId?: string | null }): Promise<boolean>;
  /** Everyone with at least one active Desk role, with when each role was given. */
  listStaff(deskRoles: readonly Role[]): Promise<{ userId: string; email: string | null; roles: { role: Role; grantedAt: Date }[] }[]>;
  /** The user with this (normalised) email, created if they have never signed in. Null if deleted. */
  userIdForEmail(email: string): Promise<string | null>;
  /** Marks the active assignment revoked. Returns true if one was revoked. */
  revoke(userId: string, role: Role, at: Date): Promise<boolean>;
  /** How many users hold an active ADMIN role. */
  countActive(role: Role): Promise<number>;
}

export interface GrantRoleInput {
  userId: string;
  role: Role;
  /** Who grants. `actor.userId` null = the system (e.g. sign-up); then the user id is recorded as grantor. */
  actor: Actor;
  scopeId?: string | null;
}

export async function rolesOf(repo: RoleRepository, userId: string): Promise<Role[]> {
  return sortRoles(await repo.activeRoles(userId));
}

export async function grantRole(repo: RoleRepository, audit: AuditApi, input: GrantRoleInput): Promise<boolean> {
  const created = await repo.grantIfAbsent({
    userId: input.userId,
    role: input.role,
    grantedBy: input.actor.userId ?? input.userId,
    scopeId: input.scopeId ?? null,
  });
  if (created) {
    await audit.record({ actor: input.actor, action: "role.grant", target: `user:${input.userId}`, after: { role: input.role } });
  }
  return created;
}

/** Admin Desk: everyone with a Desk role (BOLT-0123). The caller checks the ADMIN role. */
export async function listStaff(repo: RoleRepository) {
  const rows = await repo.listStaff(DESK_ROLES);
  return rows
    .map((r) => ({ ...r, roles: [...r.roles].sort((a, b) => ROLES.indexOf(a.role) - ROLES.indexOf(b.role)) }))
    .sort((a, b) => (a.email ?? "").localeCompare(b.email ?? ""));
}

/** Admin Desk: give a Desk role by email. Creates the account if needed; audited. */
export async function grantStaffRole(repo: RoleRepository, audit: AuditApi, actor: Actor, email: string, role: Role): Promise<boolean> {
  if (!DESK_ROLES.includes(role)) throw new DomainError("ROLE_NOT_ALLOWED");
  const userId = await repo.userIdForEmail(email.trim().toLowerCase());
  if (!userId) throw new DomainError("USER_NOT_FOUND");
  return grantRole(repo, audit, { userId, role, actor });
}

/** Admin Desk: take a role away. The last Admin cannot be removed, so Desk can never lock itself out. */
export async function revokeStaffRole(repo: RoleRepository, audit: AuditApi, actor: Actor, userId: string, role: Role, at: Date): Promise<boolean> {
  if (role === "ADMIN") {
    const held = await repo.activeRoles(userId);
    if (held.includes("ADMIN")) {
      if (actor.userId !== null && actor.userId === userId) throw new DomainError("SELF_LOCKOUT");
      if ((await repo.countActive("ADMIN")) <= 1) throw new DomainError("LAST_ADMIN");
    }
  }
  const revoked = await repo.revoke(userId, role, at);
  if (revoked) await audit.record({ actor, action: "role.revoke", target: `user:${userId}`, before: { role } });
  return revoked;
}

export async function userCanUseDesk(repo: RoleRepository, userId: string): Promise<boolean> {
  return canUseDesk(await repo.activeRoles(userId));
}
