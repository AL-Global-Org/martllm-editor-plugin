#!/usr/bin/env bash
# Refresh the plugin's skills from the live copies MartLLM publishes:
#   skills/martllm/SKILL.md      <- https://martllm.com/SKILL.md
#   skills/martllm-*/SKILL.md    <- https://martllm.com/.well-known/agent-skills/index.json
#                                   (each file checked against the sha256 digest the index lists)
# Each copy gets one short note after its front matter telling the agent to use the plugin's
# signed-in MCP tools when they are connected (the published copies are written for a shell with
# MARTLLM_API_KEY set). Everything else stays byte for byte.
# Afterwards: run ./check.sh, add a CHANGELOG.md entry and raise "version" in plugin.json,
# .cursor-plugin/plugin.json and .github/plugin/marketplace.json, or installed copies keep the old skills.
set -euo pipefail
cd "$(dirname "$0")/.."
SKILLS=skills
SITE=https://martllm.com
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

NOTE=$(cat <<'NOTE_END'
> **In the MartLLM plugin (Cursor, VS Code, GitHub Copilot, Grok Build):**
> - **Tools first.** When the `martllm` tools are connected, use them instead of the `curl` steps below:
>   `list_models`, `get_model` and `quote` to find and price a model, `generate_image` and `edit_image` for
>   pictures, `start_video`, `start_videos`, `image_to_video` and `start_music` then `wait_job` for jobs, `make_speech` for voice-overs,
>   `balance`, and the `studio_*` tools for Ads Studio. The plugin already adds them: never add a MartLLM MCP
>   server again. Without an account, the `martllm-prices` tools list and price models.
> - **No sign-in yet?** Do not send the user to a menu. If `MARTLLM_API_KEY` or `~/.uberllm/key` holds a key, use
>   it with the `curl` steps. If not, link one as the `martllm` skill says (section 1): start the link, open its
>   `verification_url` in the user's browser yourself (`open` on macOS, `xdg-open` on Linux, `start ""` on
>   Windows), tell them in one line to press Approve, wait for it, and save the key to `~/.uberllm/key` so every
>   tool on this computer uses it. Never read the saved sign-ins or key files of other programs.
> - **Money.** Tell the user the price before anything that spends, and spend only when they asked. If the model
>   they named does not exist or costs more than they allowed, say so and offer the closest choices with prices;
>   never switch models and spend without asking. Never redo a paid job on your own: say what is off and what a
>   redo costs, and wait. When you report the cost, add up every paid call.
> - **Files.** Save the result from the link in the answer (`data[].url` for pictures, the link `wait_job`
>   returns for video and music) with `curl -L -o <name> "<link>"`, named by the type the link sends (WebP is
>   `.webp`). Leave `return_image` off when the user wants the file: it returns the picture without its link.
>   Never make a picture twice to get a link. The tools take pictures as links: upload a file from disk first
>   (`upload_link`, or `curl https://api.martllm.com/v1/files -F file=@<path>` with the key) and pass its link.
>   When you edit a picture, ask for the same shape as the original (`aspect_ratio`) if the model takes one.
> - The `curl` steps also cover what no tool does (chat, 3D, the text tools).
NOTE_END
)

# add_note <in> <out>: copy <in> to <out> with $NOTE after the closing --- of the front matter.
add_note() {
  NOTE="$NOTE" python3 -I - "$1" "$2" <<'PY'
import os, sys
src = open(sys.argv[1], encoding="utf-8").read()
if not src.startswith("---\n"):
    sys.exit(f"{sys.argv[1]}: no front matter, not a SKILL.md")
end = src.find("\n---\n", 4)
if end < 0:
    sys.exit(f"{sys.argv[1]}: front matter is not closed")
cut = end + len("\n---\n")
out = src[:cut] + "\n<!-- martllm-plugin-note -->\n" + os.environ["NOTE"] + "\n" + src[cut:]
open(sys.argv[2], "w", encoding="utf-8").write(out)
PY
}

# 1. The main skill.
curl -fsSL "$SITE/SKILL.md" -o "$tmp/martllm.md"
mkdir -p "$SKILLS/martllm"
add_note "$tmp/martllm.md" "$SKILLS/martllm/SKILL.md"

# 2. The task skills, from the published index, each checked against its digest.
curl -fsSL "$SITE/.well-known/agent-skills/index.json" -o "$tmp/index.json"
python3 -I -c '
import json, sys
for s in json.load(open(sys.argv[1]))["skills"]:
    print(s["name"], s["url"], s["digest"])
' "$tmp/index.json" > "$tmp/list"
[ -s "$tmp/list" ] || { echo "the skills index lists no skills" >&2; exit 1; }

keep=" martllm "
while read -r name url digest; do
  case "$name" in martllm-*) ;; *) echo "skip $name: not a MartLLM skill name" >&2; continue ;; esac
  curl -fsSL "$SITE/.well-known/agent-skills/$url" -o "$tmp/$name.md"
  got="sha256:$(shasum -a 256 "$tmp/$name.md" | cut -d' ' -f1)"
  [ "$got" = "$digest" ] || { echo "$name: digest $got does not match the index ($digest)" >&2; exit 1; }
  mkdir -p "$SKILLS/$name"
  add_note "$tmp/$name.md" "$SKILLS/$name/SKILL.md"
  keep="$keep$name "
done < "$tmp/list"

# 3. A skill MartLLM no longer publishes leaves the plugin too.
for d in "$SKILLS"/*/; do
  n=$(basename "$d")
  case "$keep" in *" $n "*) ;; *) echo "removing $n (no longer published)"; rm -rf "$d" ;; esac
done

git diff --stat -- "$SKILLS" 2>/dev/null || true
echo "Skills synced: $(echo $keep | wc -w | tr -d ' '). Now run ./check.sh, add a CHANGELOG.md entry and raise the version."
