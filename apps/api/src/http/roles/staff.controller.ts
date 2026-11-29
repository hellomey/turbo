import { Body, Controller, Get, HttpCode, Inject, Post, Req } from "@nestjs/common";
import { GrantStaffRoleBody, RevokeStaffRoleBody } from "@heymey/contracts";
import type { RolesApi } from "@heymey/domain/modules/roles";
import { DomainError } from "@heymey/domain/shared";
import { actorOf, type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { ROLES_API } from "../../platform/tokens.js";

/**
 * Admin Desk staff management (BOLT-0123). Thin: Desk session, rate limits and Idempotency-Key come from the contract
 * entry; the ADMIN check is here; grants and revokes are audited in the roles module.
 */
@Controller()
export class StaffController {
  constructor(@Inject(ROLES_API) private readonly roles: RolesApi) {}

  private admin(req: HmRequest) {
    const auth = requireAuth(req);
    if (!auth.roles.includes("ADMIN")) throw new DomainError("FORBIDDEN");
    return auth;
  }

  @Get("v1/desk/admin/staff")
  async list(@Req() req: HmRequest) {
    this.admin(req);
    const members = await this.roles.listStaff();
    return {
      members: members.map((m) => ({ ...m, roles: m.roles.map((r) => ({ role: r.role, grantedAt: r.grantedAt.toISOString() })) })),
    };
  }

  @Post("v1/desk/admin/staff/grant")
  @HttpCode(200)
  async grant(@Req() req: HmRequest, @Body() body: unknown) {
    this.admin(req);
    const { email, role } = parse(GrantStaffRoleBody, body);
    return { changed: await this.roles.grantByEmail(actorOf(req), email, role) };
  }

  @Post("v1/desk/admin/staff/revoke")
  @HttpCode(200)
  async revoke(@Req() req: HmRequest, @Body() body: unknown) {
    this.admin(req);
    const { userId, role } = parse(RevokeStaffRoleBody, body);
    return { changed: await this.roles.revoke(actorOf(req), userId, role) };
  }
}
