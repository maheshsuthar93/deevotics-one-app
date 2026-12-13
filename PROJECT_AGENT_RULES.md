# Deevotics One Project Agent Rules

- Treat backend contracts as authoritative for permissions, company scope, request fields, and calculated values. Keep server-generated values out of create and update payloads unless the contract accepts them.
- Verify list refresh and return navigation when changing create or edit flows.
- Keep app-specific production rules, authorization, and API calls in the admin app. Keep `sheet_viewer` reusable across consumers.
- Follow the [app agent guide](apps/smartcutapp/AGENTS.md) for feature and machine-specific conventions and the [package agent guide](packages/sheet_viewer/AGENTS.md) for viewer changes.
