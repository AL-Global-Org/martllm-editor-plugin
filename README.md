# MartLLM plugin for Cursor, VS Code and GitHub Copilot

1. **Install:** [Add to Cursor](https://cursor.com/install-mcp?name=martllm&config=eyJ1cmwiOiJodHRwczovL2FwaS5tYXJ0bGxtLmNvbS9tY3AvY29ubmVjdCJ9) · [Install in VS Code](https://vscode.dev/redirect?url=vscode%3A%2F%2Fchat-plugin%2Finstall%3Fsource%3Dal-global-tech%252Fmartllm-editor-plugin%26plugin%3Dmartllm) · Copilot CLI: `copilot plugin marketplace add al-global-tech/martllm-editor-plugin && copilot plugin install martllm@martllm` · Grok Build: `grok plugin install al-global-tech/martllm-editor-plugin --trust`
2. **Then ask:** "make a 5-second video of a glass bottle on a beach and save it here"
3. **The first time,** your browser opens MartLLM: press **Allow** (or **Connect**). Already have a MartLLM key on this computer? Nothing to press.

<details>
<summary><b>More</b>: what is in it, other ways to install, keys, costs, fixes</summary>

## Other ways to install

| Where | How |
| --- | --- |
| **Cursor, with the skills** | `git clone https://github.com/al-global-tech/martllm-editor-plugin ~/.cursor/plugins/local/martllm`, then **Developer: Reload Window** (Windows: clone to `%USERPROFILE%\.cursor\plugins\local\martllm`). The **Add to Cursor** button adds the tools only. |
| **VS Code, tools only** | [Add the MartLLM server](https://vscode.dev/redirect?url=vscode%3Amcp%2Finstall%3F%257B%2522name%2522%253A%2522martllm%2522%252C%2522type%2522%253A%2522http%2522%252C%2522url%2522%253A%2522https%253A%252F%252Fapi.martllm.com%252Fmcp%252Fconnect%2522%257D) (no skills), or run **Chat: Install Plugin from Source** and paste `https://github.com/al-global-tech/martllm-editor-plugin`. |

Sign-in is MartLLM's own page (Google, or a 6-digit code sent to your email; it makes the account if you
have none). There is no key to copy. In VS Code you can also sign in from the server's **Authenticate**
action, and in the Grok Build terminal with `grok mcp login martllm`. The price catalog works without
signing in. VS Code needs agent plugins on (`chat.plugins.enabled`, on by default in current versions).

**One sign-in for every tool on this computer.** If `MARTLLM_API_KEY` is set, or `~/.uberllm/key` exists
(written by https://martllm.com/SKILL.md, `npx martllm init` or this plugin), the agent uses that key and
skips sign-in. When it has to link one, it opens the browser itself, you press **Connect**, and it saves
the key to `~/.uberllm/key` for next time.

## What you get

| Part | What it does |
| --- | --- |
| MCP server `martllm` (`https://api.martllm.com/mcp/connect`) | After sign-in: make and edit pictures, start videos and music, wait for a job, see your library, brand kits and balance, and make ads with Ads Studio. Tools that spend say so in their description and are marked as not read-only. |
| MCP server `martllm-prices` (`https://api.martllm.com/mcp/public`) | No account: list models with their prices, read one model's options, and price an image, video, music or speech request without making anything. |
| Skill `martllm` | Teaches the agent how to pick a model, price a request first, make it, wait for it and save the file in your project. The same guide as https://martllm.com/SKILL.md. |
| Skills `martllm-generate-video`, `martllm-generate-image`, `martllm-edit-image`, `martllm-generate-music`, `martllm-generate-speech`, `martllm-generate-3d`, `martllm-pick-model`, `martllm-text-tools`, `martllm-chat`, `martllm-ads-studio` | One task each. Type `/` in the chat to run one by name. |

Ask in plain words, for example:

- "What does an 8-second Veo 3.1 clip cost on MartLLM?"
- "Make 4 product photos of my bottle on a beach and save them in `assets/`."
- "Turn `hero.png` into a 5-second Seedance 2.5 video."
- "Write a 20-second jingle for my app's intro."

The agent prices a request with `quote` before it starts anything that costs money, and tells you the price.

## Costs

MartLLM is prepaid. Each request costs what its provider charged for it, and the price is shown before
anything is made; requests that fail are not billed. Adding credit by card costs 5.5% + $0.50. Requests
sent through MartLLM are served by third-party providers. Prices: https://martllm.com/pricing.

Your editor is listed on your [Connected apps](https://martllm.com/dashboard/apps) page with what it
spent. Set a monthly limit there, or disconnect it.

## Use a key instead of signing in

For scripts and headless runs, the `martllm` server also takes a MartLLM API key
([Dashboard → Keys](https://martllm.com/dashboard/keys)). Keep the key in `MARTLLM_API_KEY` and give the
server the same name, so it replaces the plugin's sign-in version:

- **Grok Build terminal**, in `~/.grok/config.toml`:

  ```toml
  [mcp_servers.martllm]
  url = "https://api.martllm.com/mcp/connect"
  headers = { "Authorization" = "Bearer ${MARTLLM_API_KEY}" }
  ```

- **Cursor**, in `~/.cursor/mcp.json` (Cursor fills in `${env:NAME}` from the environment it was started in):
  `{"mcpServers":{"martllm":{"url":"https://api.martllm.com/mcp/connect","headers":{"Authorization":"Bearer ${env:MARTLLM_API_KEY}"}}}}`.
- **GitHub Copilot CLI**: the plugin's server wins over `~/.copilot/mcp-config.json`, so pass the key
  version for the session: `copilot --additional-mcp-config @martllm-key.json`, where `martllm-key.json` is
  `{"mcpServers":{"martllm":{"type":"http","url":"https://api.martllm.com/mcp/connect","headers":{"Authorization":"Bearer ${MARTLLM_API_KEY}"},"tools":["*"]}}}`.

The key also lets the agent save speech, 3D and text-tool results and upload a picture from your disk,
which the skills do with `curl`.

## Run the agent itself on MartLLM

The Copilot CLI and the Grok Build terminal can use a MartLLM chat model as the agent, paid from the same
balance (Cursor: see [its guide](https://martllm.com/docs/cursor#cursors-chat-on-martllm-models)):

- **GitHub Copilot CLI**: `COPILOT_PROVIDER_BASE_URL=https://api.martllm.com/v1 COPILOT_PROVIDER_API_KEY=$MARTLLM_API_KEY COPILOT_MODEL=deepseek/deepseek-v4.1-flash copilot`
  (no GitHub sign-in needed for this).
- **Grok Build terminal**, in `~/.grok/config.toml`, then `grok -m martllm-flash`:

  ```toml
  [model.martllm-flash]
  model = "deepseek/deepseek-v4.1-flash"
  base_url = "https://api.martllm.com/v1"
  env_key = "MARTLLM_API_KEY"
  ```

## If something does not work

| What you see | Fix |
| --- | --- |
| Grok Build: `martllm` "needs sign-in", or "OAuth client not configured" after you disconnected it | Run `grok mcp login martllm` and press **Allow** in the browser. |
| Grok Build: an update did not arrive after `grok plugin update` for a plugin installed from a folder | `grok plugin uninstall martllm`, then install it again. |
| Copilot CLI: "MCP servers: 1 still pending (martllm)" in a `copilot -p` run | A `-p` run cannot open the browser to sign in. Use a key as above. |
| VS Code: the install link does nothing | Turn on `chat.plugins.enabled`, then open the link again. |

## Privacy, terms and support

- Privacy policy: https://martllm.com/privacy
- Terms: https://martllm.com/terms
- Support: contact@martllm.com, https://martllm.com/contact
- Guides: [Cursor](https://martllm.com/docs/cursor#the-martllm-plugin), [VS Code](https://martllm.com/docs/vscode), [MCP server](https://martllm.com/docs/mcp)

MartLLM is operated by MartLLM, Inc. This plugin is MIT licensed.

</details>

## One package, every editor

This folder is an [Agent Plugins 1.0](https://agent-plugins.org) package: `plugin.json`, `mcp.json` and
`skills/` are read by Cursor, VS Code, GitHub Copilot CLI and other clients of the standard.
`.cursor-plugin/plugin.json` carries Cursor's listing details (name, logo, category),
`.github/plugin/marketplace.json` makes this repository a plugin marketplace for VS Code and Copilot CLI,
and `.mcp.json` gives the Grok Build terminal the same two servers.
