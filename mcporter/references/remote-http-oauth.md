# Remote OAuth MCP server from a headless box

## When to use
A URL-based MCP server lists its tools fine but returns `authentication_required` (or an
auth-flavoured error) on privileged tools — it speaks OAuth 2.1 with dynamic client
registration. Drive it by hand when this box cannot open a browser and `mcporter auth`
hands you no authorize URL.

Probe metadata first:

```bash
curl -s https://<host>/.well-known/oauth-authorization-server   # issuer, authorize/token/register endpoints, PKCE methods
curl -s https://<host>/.well-known/oauth-protected-resource     # resource indicator tokens must be bound to
```

## Working recipe
1. **Register once, persist state once.** POST `/oauth/register` with `{client_name, redirect_uris:["http://localhost:<port>/callback"], grant_types:["authorization_code","refresh_token"], response_types:["code"], token_endpoint_auth_method:"none", scope}`. Immediately write `{reg, verifier, state}` to ONE JSON file; every later step reads that file.
2. **Build the authorize URL**: `response_type=code`, `client_id`, url-encoded `redirect_uri`, `scope`, `resource=<the MCP url>` (RFC 8707 — the protected-resource doc names it), random `state`, S256 `code_challenge` = base64url(sha256(verifier)) minus `=` padding. If the user reports the provider's own "missing or invalid parameters" page, diagnose by fetching parameter variants server-side and grepping the returned HTML for that error string — do not ask the user to report again.
3. **Arm the listener before showing the link**: bind `0.0.0.0`, not `127.0.0.1`; write `?code&state` to a file on arrival; self-shut-down after one capture plus a timer cap.
4. **Show the user the full URL**, ask them to approve, then poll the capture file. Accept only when `state` matches byte-for-byte.
5. **Exchange** at `/oauth/token`: `grant_type=authorization_code`, `code`, `redirect_uri` (identical string as authorize), `client_id`, `code_verifier`, same `resource`. Store access+refresh in scratch; note `expires_in`.
6. Call tools with the bearer header per SKILL.md's header rule.
7. **Refresh instead of re-consenting.** Access tokens expire fast (≤1h typical). When a
   privileged call flips back to `authentication_required` mid-task, run a
   `grant_type=refresh_token` POST to `/oauth/token` using the SAME persisted reg file
   (include `resource` again); a refresh response may omit the refresh token, so carry the
   old one forward when merging the stored JSON. Only fall back to a fresh authorize link if
   the refresh itself fails.

## Pitfalls that cost a whole session
- **Never re-register or re-generate the verifier between authorize and exchange.** A second registration written over the same state file silently replaces the secret bound to the code the user already approved → `invalid_grant` / "Client mismatch", forcing another click. If a debug pass already overwrote state, treat the captured code as dead.
- **Do not health-probe your own single-shot listener.** A probe request counts as the capture and shuts the server down before the real redirect arrives. Check liveness via background-process status instead.
- **Bind 0.0.0.0.** A localhost-bound listener inside WSL can fail to receive the browser redirect even when approval succeeded server-side.
- **Offer a paste-the-URL fallback.** Tell the user: if the landing page won't load, copy the whole address-bar URL and send it — you can finish the exchange from the code in it without a second click. This turns a broken redirect into a non-event.
- **`mcporter auth` prints nothing headless** — no URL, empty output, exit 0 — even with
   `--no-browser --json`, in a pty, or as a background job. Do not hunt for its URL through
   retries; drive the dance by hand with the recipe above.
- **A rejected-input or timed-out call may consume nothing.** Read the server's own counter field in the response before claiming a run/credit was spent, and re-check it after any timeout.