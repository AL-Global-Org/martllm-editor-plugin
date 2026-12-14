# Changelog

## 1.0.2 - 2026-12-14

- The repository moved to https://github.com/AL-Global-Org/martllm-editor-plugin (old links redirect). Install lines
  and links point there.

## 1.0.1 - 2026-12-13

- The skills' plugin note: use `make_speech` for voice-overs and `upload_link` for a picture on disk; never
  redo a paid job without asking; ask for the original's shape when editing a picture.
- README: voice-overs need no key.

## 1.0.0 - 2026-12-13

First release, one package for Cursor, VS Code with GitHub Copilot, GitHub Copilot CLI and the
Grok Build terminal.

- MCP server `martllm` (`https://api.martllm.com/mcp/connect`): sign in to MartLLM in the browser,
  then make and edit pictures, start videos and music, wait for jobs, see the library, brand kits and
  balance, and make ads with Ads Studio.
- MCP server `martllm-prices` (`https://api.martllm.com/mcp/public`): model prices and request quotes
  with no account.
- Skills: `martllm` (the guide at https://martllm.com/SKILL.md) and ten task skills from
  https://martllm.com/.well-known/agent-skills/index.json, each with a note to use the signed-in tools.
- Listings: Agent Plugins 1.0 manifest (`plugin.json`, `mcp.json`), Cursor manifest
  (`.cursor-plugin/plugin.json`), plugin marketplace for VS Code and Copilot CLI
  (`.github/plugin/marketplace.json`).
- One-click install: Add to Cursor (tools) and Install in VS Code (whole plugin) links, one line for
  Copilot CLI and Grok Build.
- The skills' plugin note, from end-to-end runs in the Grok Build terminal and Copilot CLI: use a MartLLM
  key already on the computer (`MARTLLM_API_KEY` or `~/.uberllm/key`) with no sign-in; with none, open the
  approve page in the browser by itself and save the key for every tool; save files from the answer's
  link; never make a picture twice to get a link; add up every paid call; upload a picture from disk
  before editing it; never switch to another model and spend without asking.
- README: three-line start, a key instead of signing in (Cursor, Grok Build, Copilot CLI), running the
  agent itself on a MartLLM model, and fixes for common problems.
