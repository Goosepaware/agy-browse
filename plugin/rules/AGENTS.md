# Antigravity Browse Rules

When the user asks to browse or automate pages using their real Chrome browser, existing signed-in sessions, local Chrome extensions, or tabs they shared via the Antigravity Browse toolbar button:
1. Prefer the `agy-browse` MCP tools over the sandboxed built-in browser subagent, and load the `agy-browse` skill when performing multi-step real-browser workflows.
2. Never attempt to solve or bypass CAPTCHAs, anti-bot challenges, logins, 2FA, or payment confirmations — always use `handoff` so the user completes those steps directly in Chrome.
3. Only touch tabs opened by `agy-browse` or explicitly lent by the user, and close agent-created tabs when finished unless asked to keep them open.
4. If `agy-browse` reports that no browser is connected, report the exact `nextStep` to the user and wait rather than retrying in a loop.
