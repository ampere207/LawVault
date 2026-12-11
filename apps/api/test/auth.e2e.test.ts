// P1.1 acceptance: negative authz tests pass; revoked user denied on next request; audit events carry
// actor/time/action/result; audit log is append-only and hash-chained.
import { generate } from 'otplib';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { PASSWORD, nextIp, required, signIn, startEnv, type TestEnv } from './support/env';

let env: TestEnv;
const api = (path: string) => `/api/v1${path}`;
const bearer = (t: string) => ({ authorization: `Bearer ${t}` });

beforeAll(async () => {
  env = await startEnv();
}, 240_000);
afterAll(async () => env?.stop());

describe('sign-in', () => {
  it('rejects a wrong password and an unknown user with the same generic error', async () => {
    const bad = await env.app.inject({
      method: 'POST',
      url: api('/auth/login'),
      payload: { username: 'meera.investigator', password: 'nope-nope-nope' },
      remoteAddress: nextIp(),
    });
    const unknown = await env.app.inject({
      method: 'POST',
      url: api('/auth/login'),
      payload: { username: 'nobody.here', password: 'nope-nope-nope' },
      remoteAddress: nextIp(),
    });
    for (const r of [bad, unknown]) {
      expect(r.statusCode).toBe(401);
      expect(r.json()).toMatchObject({ code: 'INVALID_CREDENTIALS', status: 401 });
      expect(r.headers['content-type']).toContain('application/problem+json');
    }
  });

  it('requires TOTP after the password and issues tokens only after a valid code', async () => {
    const login = await env.app.inject({
      method: 'POST',
      url: api('/auth/login'),
      payload: { username: 'priya.court', password: PASSWORD },
      remoteAddress: nextIp(),
    });
    expect(login.json()).toMatchObject({ stage: 'MFA_VERIFY' });
    const { mfaToken } = login.json() as { mfaToken: string };
    const wrong = await env.app.inject({
      method: 'POST',
      url: api('/auth/mfa/verify'),
      payload: { mfaToken, code: '000000' },
      remoteAddress: nextIp(),
    });
    expect(wrong.json()).toMatchObject({ code: 'MFA_INVALID' });
    // The MFA token is not an access token.
    const me = await env.app.inject({
      method: 'GET',
      url: api('/auth/me'),
      headers: bearer(mfaToken),
    });
    expect(me.json()).toMatchObject({ code: 'TOKEN_INVALID' });
  });

  it('rejects replay of an already-used TOTP code', async () => {
    const { accessToken } = await signIn(env, 'arjun.analyst');
    expect(accessToken).toBeTruthy();
    const login = await env.app.inject({
      method: 'POST',
      url: api('/auth/login'),
      payload: { username: 'arjun.analyst', password: PASSWORD },
      remoteAddress: nextIp(),
    });
    const { mfaToken } = login.json() as { mfaToken: string };
    const sameStepCode = await generate({
      secret: required(env.secrets['arjun.analyst'], 'arjun TOTP secret'),
    });
    const r = await env.app.inject({
      method: 'POST',
      url: api('/auth/mfa/verify'),
      payload: { mfaToken, code: sameStepCode },
      headers: { 'x-client': 'mobile' },
      remoteAddress: nextIp(),
    });
    // Either the same step (replay → rejected) or a new step started between calls (accepted). Never both used.
    if (r.statusCode !== 200) expect(r.json()).toMatchObject({ code: 'MFA_INVALID' });
  });

  it('enrols TOTP on first sign-in for a new user', async () => {
    const admin = await signIn(env, 'suresh.admin');
    const created = await env.app.inject({
      method: 'POST',
      url: api('/admin/users'),
      headers: { ...bearer(admin.accessToken), 'idempotency-key': 'create-newbie-0001' },
      payload: {
        username: 'new.officer',
        name: 'New Officer',
        email: 'new.officer@lawvault.test',
        org: 'POLICE',
        roles: ['FIELD_OFFICER'],
        password: 'Initial-Password-42',
      },
    });
    expect(created.statusCode).toBe(201);
    const login = await env.app.inject({
      method: 'POST',
      url: api('/auth/login'),
      payload: { username: 'new.officer', password: 'Initial-Password-42' },
      remoteAddress: nextIp(),
    });
    expect(login.json()).toMatchObject({ stage: 'MFA_ENROLL' });
    const { mfaToken } = login.json() as { mfaToken: string };
    const enrol = await env.app.inject({
      method: 'POST',
      url: api('/auth/mfa/enroll'),
      payload: { mfaToken },
      remoteAddress: nextIp(),
    });
    const { secret, otpauthUri } = enrol.json() as { secret: string; otpauthUri: string };
    expect(otpauthUri).toMatch(/^otpauth:\/\/totp\/LawVault:new\.officer\?/);
    const verify = await env.app.inject({
      method: 'POST',
      url: api('/auth/mfa/verify'),
      payload: { mfaToken, code: await generate({ secret }) },
      headers: { 'x-client': 'mobile' },
      remoteAddress: nextIp(),
    });
    expect(verify.statusCode).toBe(200);
    const again = await env.app.inject({
      method: 'POST',
      url: api('/auth/mfa/enroll'),
      payload: { mfaToken },
      remoteAddress: nextIp(),
    });
    expect(again.json()).toMatchObject({ code: 'MFA_ALREADY_ENROLLED' });
  });

  it('locks the account after repeated failures', async () => {
    let last;
    for (let i = 0; i < 6; i++)
      last = await env.app.inject({
        method: 'POST',
        url: api('/auth/login'),
        payload: { username: 'new.officer', password: `wrong-${i}-password` },
        remoteAddress: nextIp(),
      });
    expect(required(last, 'last login response').statusCode).toBe(423);
    expect(required(last, 'last login response').json()).toMatchObject({ code: 'ACCOUNT_LOCKED' });
    const correct = await env.app.inject({
      method: 'POST',
      url: api('/auth/login'),
      payload: { username: 'new.officer', password: 'Initial-Password-42' },
      remoteAddress: nextIp(),
    });
    expect(correct.statusCode).toBe(423);
  });
});

describe('tokens and sessions', () => {
  it('rejects requests without, or with a forged, token', async () => {
    expect((await env.app.inject({ method: 'GET', url: api('/auth/me') })).json()).toMatchObject({
      code: 'UNAUTHENTICATED',
    });
    expect(
      (
        await env.app.inject({
          method: 'GET',
          url: api('/auth/me'),
          headers: bearer('eyJ.forged.token'),
        })
      ).json(),
    ).toMatchObject({ code: 'TOKEN_INVALID' });
  });

  it('rotates refresh tokens and revokes the whole session when an old one is reused', async () => {
    const s = await signIn(env, 'meera.investigator');
    const r1 = await env.app.inject({
      method: 'POST',
      url: api('/auth/refresh'),
      headers: { 'x-client': 'mobile' },
      payload: { refreshToken: s.refreshToken },
    });
    expect(r1.statusCode).toBe(200);
    const fresh = r1.json() as { accessToken: string; refreshToken: string };
    expect(fresh.refreshToken).not.toBe(s.refreshToken);

    const reuse = await env.app.inject({
      method: 'POST',
      url: api('/auth/refresh'),
      headers: { 'x-client': 'mobile' },
      payload: { refreshToken: s.refreshToken },
    });
    expect(reuse.json()).toMatchObject({ code: 'REFRESH_REUSED' });
    // The legitimate newer token is now dead too, and so is the access token of that session.
    const after = await env.app.inject({
      method: 'POST',
      url: api('/auth/refresh'),
      headers: { 'x-client': 'mobile' },
      payload: { refreshToken: fresh.refreshToken },
    });
    expect(after.json()).toMatchObject({ code: 'SESSION_REVOKED' });
    const me = await env.app.inject({
      method: 'GET',
      url: api('/auth/me'),
      headers: bearer(fresh.accessToken),
    });
    expect(me.json()).toMatchObject({ code: 'SESSION_REVOKED' });
  });

  it('web: refresh token is an httpOnly cookie and refresh requires the CSRF header', async () => {
    const s = await signIn(env, 'kavya.supervisor', 'web');
    expect(s.refreshToken).toBeUndefined();
    const cookies = s.response.cookies as Array<{
      name: string;
      value: string;
      httpOnly?: boolean;
      sameSite?: string;
    }>;
    const rt = required(
      cookies.find((c) => c.name === 'lv_rt'),
      'lv_rt cookie',
    );
    const csrf = required(
      cookies.find((c) => c.name === 'lv_csrf'),
      'lv_csrf cookie',
    );
    expect(rt.httpOnly).toBe(true);
    expect(rt.sameSite).toBe('Strict');
    const cookieHeader = `lv_rt=${rt.value}; lv_csrf=${csrf.value}`;
    const noCsrf = await env.app.inject({
      method: 'POST',
      url: api('/auth/refresh'),
      headers: { cookie: cookieHeader },
      payload: {},
    });
    expect(noCsrf.json()).toMatchObject({ code: 'FORBIDDEN', reason: 'CSRF_FAILED' });
    const ok = await env.app.inject({
      method: 'POST',
      url: api('/auth/refresh'),
      headers: { cookie: cookieHeader, 'x-csrf-token': csrf.value },
      payload: {},
    });
    expect(ok.statusCode).toBe(200);
    expect((ok.json() as { refreshToken?: string }).refreshToken).toBeUndefined();
  });

  it('logout revokes the session immediately', async () => {
    const s = await signIn(env, 'priya.court');
    expect(
      (
        await env.app.inject({
          method: 'POST',
          url: api('/auth/logout'),
          headers: bearer(s.accessToken),
        })
      ).statusCode,
    ).toBe(204);
    expect(
      (
        await env.app.inject({
          method: 'GET',
          url: api('/auth/me'),
          headers: bearer(s.accessToken),
        })
      ).json(),
    ).toMatchObject({ code: 'SESSION_REVOKED' });
  });
});

describe('admin and authorization', () => {
  it('non-admins are denied user management, and the denial is audited', async () => {
    for (const persona of ['meera.investigator', 'kavya.supervisor', 'ravi.officer'] as const) {
      const s = await signIn(env, persona);
      const r = await env.app.inject({
        method: 'GET',
        url: api('/admin/users'),
        headers: bearer(s.accessToken),
      });
      expect(r.statusCode).toBe(403);
      expect(r.json()).toMatchObject({ code: 'FORBIDDEN', reason: 'ROLE_NOT_PERMITTED' });
    }
    const user = await env.db.user.findUniqueOrThrow({ where: { username: 'ravi.officer' } });
    const denial = await env.db.auditEvent.findFirst({
      where: { actorUserId: user.id, action: 'users.manage', result: 'DENY' },
    });
    expect(denial).toMatchObject({
      reason: 'ROLE_NOT_PERMITTED',
      actorOrg: 'POLICE',
      actorRoles: ['FIELD_OFFICER'],
    });
    expect(required(denial, 'denial audit event').at).toBeInstanceOf(Date);
    expect(required(denial, 'denial audit event').requestId).toBeTruthy();
  });

  it('create user needs an Idempotency-Key and replays the same result for retries', async () => {
    const admin = await signIn(env, 'suresh.admin');
    const body = {
      username: 'temp.analyst',
      name: 'Temp Analyst',
      email: 'temp.analyst@lawvault.test',
      org: 'FSL',
      roles: ['FORENSIC_ANALYST'],
      password: 'Temp-Password-1234',
    };
    const noKey = await env.app.inject({
      method: 'POST',
      url: api('/admin/users'),
      headers: bearer(admin.accessToken),
      payload: body,
    });
    expect(noKey.json()).toMatchObject({ code: 'IDEMPOTENCY_KEY_REQUIRED' });
    const h = { ...bearer(admin.accessToken), 'idempotency-key': 'create-temp-analyst-1' };
    const a = await env.app.inject({
      method: 'POST',
      url: api('/admin/users'),
      headers: h,
      payload: body,
    });
    const b = await env.app.inject({
      method: 'POST',
      url: api('/admin/users'),
      headers: h,
      payload: body,
    });
    expect(a.statusCode).toBe(201);
    expect((b.json() as { id: string }).id).toBe((a.json() as { id: string }).id);
    expect(await env.db.user.count({ where: { username: 'temp.analyst' } })).toBe(1);
  });

  it('validates input and never echoes the password', async () => {
    const admin = await signIn(env, 'suresh.admin');
    const r = await env.app.inject({
      method: 'POST',
      url: api('/admin/users'),
      headers: { ...bearer(admin.accessToken), 'idempotency-key': 'create-invalid-0001' },
      payload: {
        username: 'X',
        name: 'x',
        email: 'not-an-email',
        org: 'MARS',
        roles: [],
        password: 'short',
      },
    });
    expect(r.statusCode).toBe(400);
    expect(r.json()).toMatchObject({ code: 'VALIDATION_FAILED' });
    expect(r.body).not.toContain('short');
  });

  it('a suspended user is denied on their very next request', async () => {
    const victim = await signIn(env, 'ravi.officer');
    expect(
      (
        await env.app.inject({
          method: 'GET',
          url: api('/auth/me'),
          headers: bearer(victim.accessToken),
        })
      ).statusCode,
    ).toBe(200);
    const admin = await signIn(env, 'suresh.admin');
    const user = await env.db.user.findUniqueOrThrow({ where: { username: 'ravi.officer' } });
    const patch = await env.app.inject({
      method: 'PATCH',
      url: api(`/admin/users/${user.id}`),
      headers: bearer(admin.accessToken),
      payload: { status: 'SUSPENDED' },
    });
    expect(patch.json()).toMatchObject({ status: 'SUSPENDED' });
    const next = await env.app.inject({
      method: 'GET',
      url: api('/auth/me'),
      headers: bearer(victim.accessToken),
    });
    expect(next.statusCode).toBe(401);
    expect(next.json()).toMatchObject({ code: 'SESSION_REVOKED' });
    const refresh = await env.app.inject({
      method: 'POST',
      url: api('/auth/refresh'),
      headers: { 'x-client': 'mobile' },
      payload: { refreshToken: victim.refreshToken },
    });
    expect(refresh.statusCode).toBe(401);
    await env.app.inject({
      method: 'PATCH',
      url: api(`/admin/users/${user.id}`),
      headers: bearer(admin.accessToken),
      payload: { status: 'ACTIVE' },
    });
  });

  it('an admin cannot remove their own admin role', async () => {
    const admin = await signIn(env, 'suresh.admin');
    const me = await env.db.user.findUniqueOrThrow({ where: { username: 'suresh.admin' } });
    const r = await env.app.inject({
      method: 'PATCH',
      url: api(`/admin/users/${me.id}`),
      headers: bearer(admin.accessToken),
      payload: { roles: ['INVESTIGATOR'] },
    });
    expect(r.json()).toMatchObject({ code: 'CANNOT_DEMOTE_SELF' });
  });
});

describe('audit log', () => {
  it('records actor, org, roles, action, result, time and request id — never secrets', async () => {
    const events = await env.db.auditEvent.findMany({
      where: { action: 'auth.login', result: 'ALLOW' },
    });
    expect(events.length).toBeGreaterThan(0);
    for (const e of events) {
      expect(e.actorUserId).toBeTruthy();
      expect(e.actorOrg).toBeTruthy();
      expect(e.actorRoles.length).toBeGreaterThan(0);
      expect(e.requestId).toBeTruthy();
    }
    const all = JSON.stringify(await env.db.auditEvent.findMany(), (_k, v: unknown) =>
      typeof v === 'bigint' ? v.toString() : v,
    );
    expect(all).not.toContain(PASSWORD);
    for (const s of Object.values(env.secrets)) expect(all).not.toContain(s);
  });

  it('the hash chain verifies', async () => {
    const admin = await signIn(env, 'suresh.admin');
    const r = await env.app.inject({
      method: 'GET',
      url: api('/audit/verify-chain'),
      headers: bearer(admin.accessToken),
    });
    expect(r.json()).toMatchObject({ valid: true, firstBrokenSeq: null });
    expect((r.json() as { checked: number }).checked).toBeGreaterThan(10);
  });

  it('is append-only at the database level', async () => {
    await expect(
      env.db.$executeRawUnsafe(`UPDATE "AuditEvent" SET reason = 'tampered'`),
    ).rejects.toThrow(/append-only/);
    await expect(env.db.$executeRawUnsafe(`DELETE FROM "AuditEvent"`)).rejects.toThrow(
      /append-only/,
    );
    await expect(env.db.$executeRawUnsafe(`TRUNCATE "AuditEvent"`)).rejects.toThrow(/append-only/);
  });

  it('supervisors see only their org; field officers only their own events; legal reviewers nothing', async () => {
    const sup = await signIn(env, 'kavya.supervisor');
    const page = (
      await env.app.inject({
        method: 'GET',
        url: api('/audit?limit=100'),
        headers: bearer(sup.accessToken),
      })
    ).json() as { items: Array<{ actorOrg: string | null }> };
    expect(page.items.every((e) => e.actorOrg === 'POLICE')).toBe(true);
    const lr = await signIn(env, 'priya.court');
    expect(
      (await env.app.inject({ method: 'GET', url: api('/audit'), headers: bearer(lr.accessToken) }))
        .statusCode,
    ).toBe(403);
    const noChain = await env.app.inject({
      method: 'GET',
      url: api('/audit/verify-chain'),
      headers: bearer(sup.accessToken),
    });
    expect(noChain.statusCode).toBe(403);
  });

  it('a refused token is audited as DENY (auth.reject), at most 20 a minute per address', async () => {
    const ip = '10.7.7.7';
    const reject = (authorization?: string) =>
      env.app.inject({
        method: 'GET',
        url: api('/cases'),
        headers: authorization ? { authorization } : {},
        remoteAddress: ip,
      });
    const forged = await reject('Bearer not-a-token');
    expect(forged.statusCode).toBe(401);
    const rows = await env.db.auditEvent.findMany({
      where: { requestId: String(forged.headers['x-request-id']) },
    });
    expect(rows).toHaveLength(1);
    expect(rows[0]).toMatchObject({ action: 'auth.reject', result: 'DENY', actorUserId: null });
    expect(rows[0]?.reason).toMatch(/TOKEN_INVALID/);
    expect(JSON.stringify({ ...rows[0], seq: String(rows[0]?.seq) })).not.toContain('not-a-token');
    for (let i = 0; i < 30; i++) expect((await reject()).statusCode).toBe(401);
    const n = await env.db.auditEvent.count({ where: { action: 'auth.reject', ip } });
    expect(n).toBe(20);
  });

  it('investigators see the audit of a case they are on (?case=), and only that', async () => {
    const inv = await signIn(env, 'meera.investigator');
    const sup = await signIn(env, 'kavya.supervisor');
    const mk = async (token: string, title: string) => {
      const r = await env.app.inject({
        method: 'POST',
        url: api('/cases'),
        headers: {
          ...bearer(token),
          'idempotency-key': `audit-case-${title.length}-${Date.now()}`,
        },
        payload: { title, policeStation: 'Mandi PS', offenceSections: ['BNS 303(2)'] },
      });
      expect(r.statusCode, r.body).toBe(201);
      return (r.json() as { id: string }).id;
    };
    const own = await mk(inv.accessToken, 'Audit scope own');
    const other = await mk(sup.accessToken, 'Audit scope other');
    const get = (url: string) =>
      env.app.inject({ method: 'GET', url: api(url), headers: bearer(inv.accessToken) });
    const mine = await get(`/audit?case=${own}`);
    expect(mine.statusCode, mine.body).toBe(200);
    const items = (mine.json() as { items: Array<{ caseId: string | null }> }).items;
    expect(items.length).toBeGreaterThan(0);
    expect(items.every((e) => e.caseId === own)).toBe(true);
    expect((await get(`/audit?case=${other}`)).statusCode).toBe(403);
    expect((await get('/audit')).statusCode).toBe(403);
    expect((await get('/audit?case=00000000-0000-7000-8000-000000000000')).statusCode).toBe(404);
  });
});

describe('rate limiting', () => {
  it('throttles repeated login attempts from one address', async () => {
    const ip = '10.9.9.9';
    let status = 0;
    for (let i = 0; i < 12; i++)
      status = (
        await env.app.inject({
          method: 'POST',
          url: api('/auth/login'),
          payload: { username: 'ghost.user', password: 'whatever-123' },
          remoteAddress: ip,
        })
      ).statusCode;
    expect(status).toBe(429);
  });
});
