# quancard-server — notes for coding agents

Self-hosted, zero-knowledge sync server and web vault for the QuanCard iPhone app.
Read `THREAT_MODEL.md`, `docs/protocol/` and `vectors/` before touching keys, payloads or sessions.
Track cross-repo status and open work in the private iOS task list (iOS, server, website).

## Checks

Run `pnpm check`. Keep Playwright runs serial because they share port 8788 and `test-results/`.

## UI 基准

当前基准：web v2（[UI checks](e2e/ui-acceptance.spec.ts)）

Follow iOS v3: white / pure black, hairlines, light display type, monochrome controls.
Use saturated colour only on card faces and the otter. Warm sand stays on the character, never in the interface.

## Rules that are easy to break

- Change sample IDs and tags (`示例` / `範例` / `Demo`) in `apps/web/src/demo.ts` and iOS together
  so either client can recognise and remove samples seeded by the other.
- Do not copy iOS `DemoCardFaces/` (unlicensed card photos) or issuer, network
  or wallet logos into this public repository without a trademark review.
- CSP is `style-src 'self'`: no inline `<style>`. Preact `style={{…}}` objects are fine (CSSOM).
- E2E uses synthetic credentials. For manual server development, set `QC_SECRET` locally and
  supply an HTTPS `QC_PUBLIC_ORIGIN` or, for local testing only, `QC_ALLOW_INSECURE_LOCALHOST=1`.
  Do not commit `.env`.
