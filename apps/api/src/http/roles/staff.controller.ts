import { Body, Controller, Get, HttpCode, Inject, Post, Req } from "@nestjs/common";
import { GrantStaffRoleBody, ResetStaffTotpBody, RevokeStaffRoleBody, SetRolePermissionsBody, SetStaffEnabledBody } from "@heymey/contracts";
import type { AuthApi } from "@heymey/domain/modules/auth";
import type { RolesApi } from "@heymey/domain/modules/roles";
import { DomainError } from "@heymey/domain/shared";
import { actorOf, type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { AUTH_API, ROLES_API } from "../../platform/tokens.js";

/**
 * Admin Desk staff management (BOLT-0123, r22). Thin: Desk session, rate limits and Idempotency-Key come from the contract
 * entry; the ADMIN check is here; grants, revokes, role definitions and switching staff off are audited with before and
 * after in the roles module. Nobody can switch off or remove themselves, or the last Admin.
 */
@Controller()
export class StaffController {
  constructor(
    @Inject(ROLES_API) private readonly roles: RolesApi,
    @Inject(AUTH_API) private readonly auth: AuthApi,
  ) {}

  private admin(req: HmRequest) {
    const auth = requireAuth(req);
    if (!auth.roles.includes("ADMIN")) throw new DomainError("FORBIDDEN");
    return auth;
  }

  @Get("v1/desk/admin/staff")
  async list(@Req() req: HmRequest) {
    this.admin(req);
    const members = await this.roles.listStaff();
    const off = await this.roles.disabledAmong(members.map((m) => m.userId));
    return {
      members: members.map((m) => ({
        ...m,
        roles: m.roles.map((r) => ({ role: r.role, grantedAt: r.grantedAt.toISOString() })),
        disabled: off.has(m.userId),
        disabledAt: off.get(m.userId)?.at.toISOString() ?? null,
        disabledReason: off.get(m.userId)?.reason ?? null,
      })),
    };
  }

  @Post("v1/desk/admin/staff/grant")
  @HttpCode(200)
  async grant(@Req() req: HmRequest, @Body() body: unknown) {
    this.admin(req);
    const { email, role } = parse(GrantStaffRoleBody, body);
    return { changed: await this.roles.grantByEmail(actorOf(req), email, role) };
  }

  @Post("v1/desk/admin/staff/reset-authenticator")
  @HttpCode(200)
  async resetAuthenticator(@Req() req: HmRequest, @Body() body: unknown) {
    this.admin(req);
    const { userId } = parse(ResetStaffTotpBody, body);
    return this.auth.resetDeskTotp(userId, actorOf(req));
  }

  @Post("v1/desk/admin/staff/revoke")
  @HttpCode(200)
  async revoke(@Req() req: HmRequest, @Body() body: unknown) {
    this.admin(req);
    const { userId, role } = parse(RevokeStaffRoleBody, body);
    return { changed: await this.roles.revoke(actorOf(req), userId, role) };
  }

  /** Switch a staff member off or on. Switching off also ends their sessions, so it takes effect at once. */
  @Post("v1/desk/admin/staff/status")
  @HttpCode(200)
  async setEnabled(@Req() req: HmRequest, @Body() body: unknown) {
    this.admin(req);
    const b = parse(SetStaffEnabledBody, body);
    const actor = actorOf(req);
    const r = await this.roles.setStaffEnabled(actor, b.userId, b.enabled, b.reason ?? null);
    if (r.changed && !b.enabled) await this.auth.revokeAllForUser(b.userId, "logout_all", actor);
    return r;
  }

  @Get("v1/desk/admin/role-permissions")
  async matrix(@Req() req: HmRequest) {
    this.admin(req);
    return this.roles.matrix();
  }

  @Post("v1/desk/admin/role-permissions")
  @HttpCode(200)
  async setPermissions(@Req() req: HmRequest, @Body() body: unknown) {
    this.admin(req);
    const b = parse(SetRolePermissionsBody, body);
    return this.roles.setPermissions(actorOf(req), b.role, b.permissions);
  }
}
