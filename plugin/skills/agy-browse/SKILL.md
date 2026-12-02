---
name: agy-browse
description: Drive the user's real Chrome-family browser (with existing logins, cookies, extensions, and tabs) using the standalone Antigravity Browse MCP server and Chrome extension. Use when the user asks to operate in their real Chrome browser, reuse signed-in sessions, inspect lent tabs, capture network/console traffic, record tabs, or perform human-in-the-loop handoffs.
---

# Antigravity Browse (`agy-browse`)

`agy-browse` connects Antigravity to the user's real Chromium browser via a local Rust relay (`127.0.0.1:19888`, fallback `19890–19897`) and the unpacked **Antigravity Browse** Chrome extension (`gknoikccmidhheeehmkjcjbmeoiaaled`).

## Core Workflow: Inspect -> Act -> Verify

1. **Check status first if unsure**: Call `status` to confirm the relay and Chrome extension are connected. If not connected, relay the `nextStep` to the user (e.g., load the unpacked `dist/` folder in `chrome://extensions` and run `agy-browse pair`).
2. **Tabs are the handle**:
   - `navigate` without `tab` (or `page.goto(url)` in `execute`) opens a new background tab inside a blue **Antigravity** tab group and returns its `tab` ID.
   - Pass that `tab` ID to all subsequent calls.
   - Call `tabs` to list agent tabs and any tabs the user explicitly lent by clicking the **Antigravity Browse** toolbar button (`ON`).
   - Only operate on tabs you opened, tabs named by the user, or tabs lent by the user.
3. **Choose between plain tools and `execute`**:
   - **Plain tools** (`navigate`, `snapshot`, `click`, `fill`, `type`, `press`, `select`, `hover`, `scroll`, `wait_for`, `screenshot`, `network`, `console`, `recording`, `handoff`, `tabs`, `status`, `settings`): ideal for quick, transparent single steps.
   - **`execute`**: runs Playwright-style JavaScript inside the relay's sandboxed QuickJS engine (`page`, `context`, `snapshot()`, `ref()`, `handoff()`, `state`, `browse.<tool>()`). Ideal for multi-step flows or transient UI (dropdowns, popovers, chained clicks) in a single round trip.
4. **Always snapshot before acting**:
   - Call `snapshot` to get compact element refs like `e12`.
   - Act on refs (`click`, `fill`, `ref("e12").click()`). Fall back to accessible locators (`getByRole`, `getByLabel`), then CSS selectors.
   - Refs expire after navigation or DOM changes — re-snapshot as needed.
5. **Verify outcomes**:
   - Always verify with a fresh `snapshot`, `screenshot`, or `page.url()` / heading check. A returned click is not proof of completion.
6. **Human handoffs (`handoff`)**:
   - For logins, 2FA, passkeys, CAPTCHAs / anti-bot challenges, or payments, call `handoff` with a clear message telling the user what to complete, and wait for them to click **Continue** on the in-page card or toolbar button.
   - Never bypass or attempt to solve CAPTCHAs / bot checks automatically.
7. **Clean up**:
   - Close tabs you opened when the task is complete (`tabs` with `action: "close"` or `await page.close()`), unless the user asked to keep them open or lent them to you.

## Troubleshooting & CLI

- **CLI binary**: `bin/agy-browse.exe` (or `agy-browse` on PATH)
- **Check health**: `agy-browse status`
- **Pair a Chrome profile**: `agy-browse pair`
- **Restart relay**: `agy-browse restart`
- **Tool surface override**: Set `AGY_BROWSE_TOOLS=all|plain|execute` in `mcp_config.json` (`all` is default).
- **Isolation**: Uses port `19888` (`19890–19897`), directories `~/.{config,local/share,local/state,cache}/agy-browse`, and extension ID `gknoikccmidhheeehmkjcjbmeoiaaled`, completely isolated from OpenCode Browse.
