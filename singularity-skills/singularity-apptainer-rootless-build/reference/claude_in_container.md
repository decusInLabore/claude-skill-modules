# Claude Code and Claude Science in the r450 container

Recorded from the v4 development (branch `claude-code-integration` of
github.com/decusInLabore/singularityInstance, December 2026).

## What changed

The standalone Claude Science app (`claude-science serve`) was retired (access ends 16 Dec 2026;
8 Jan 2027 for Enterprise). Claude Science now runs inside Claude (claude.ai/science); your own
machine joins as *remote compute* via an **Add compute** command that connects out over HTTPS.
The v4 image therefore ships **Claude Code** (`claude`) instead of `claude-science`.

## Definition file pattern (rebuild-free updates)

```bash
# %post: bake a fallback copy into the image
export HOME=/root
curl -fsSL https://claude.ai/install.sh | bash
cp -L /root/.local/bin/claude /usr/local/bin/claude     # -L: installer leaves a symlink
chmod 755 /usr/local/bin/claude
rm -rf /root/.local/bin/claude /root/.local/share/claude /root/.claude /root/.claude.json
/usr/local/bin/claude --version || echo "WARNING: ... (no AVX2 in build VM)"

# %environment: a host-side copy (bind-mounted $HOME) wins over the baked copy
export PATH=$HOME/.local/bin:$PATH

# %runscript actions
claude          -> claude "$@"
remote-control  -> claude remote-control "$@"
claude-update   -> curl -fsSL https://claude.ai/install.sh | bash   (writes ~/.local/bin on the host)
claude-which    -> command -v claude; claude --version
```

bubblewrap >= 0.8 (built from source, v0.12.0) and socat stay in the image: Claude Code's
optional sandbox and the Claude Science remote-compute connection use them.

## How users start Claude (replaces `claude-science serve --no-browser --dangerously-no-sandbox --port 8889`)

| Route | Command inside the container | Browser |
|---|---|---|
| Claude Science in Claude | paste the *Add compute* command from claude.ai/science (Compute > Add compute) | claude.ai/science, pick the machine, Connect, Allow |
| Claude Code CLI | `claude` (first time `/login`) | none |
| Claude Code in the browser | `claude remote-control` | claude.ai/code |

No SSH port forward is needed for Claude. Data to keep off the home quota:
`~/.claude` and `~/.local/share/claude` (symlink to `/nemo/stp/babs/working/boeings/claude/claude-data/`).

Shortest route on a permanent node (babs003):

```bash
ml Singularity/3.6.4
SIF=/flask/apps/containers/all-singularity-images/r450.python310.ubuntu.22.04.v4.sif
singularity run --bind /nemo:/nemo,/camp:/camp $SIF claude-update   # once
singularity shell --bind /nemo:/nemo,/camp:/camp,/flask:/flask $SIF
command -v claude && claude --version
claude
```

## Pitfalls seen in testing

- `claude-update`/`claude-which` inside `singularity shell` -> `command not found` (runscript
  actions only). In-shell equivalents: `curl -fsSL https://claude.ai/install.sh | bash`,
  `command -v claude; claude --version`.
- `which claude` -> `Illegal option --` (NEMO exports a Rocky `which` function). Use `command -v`.
- `claude -p ...` -> `Not logged in · Please run /login` until the first sign-in.
- `claude remote-control` -> `Error: Remote Control is disabled by your organization's policy`:
  not fixable in the container. A Team/Enterprise Owner must turn on Remote Control in
  claude.ai/admin-settings/claude-code (and, with custom roles, grant *Claude Code remote control*
  plus cloud sessions). The CLI (`claude`) is unaffected. Also unset `DISABLE_TELEMETRY`,
  `DO_NOT_TRACK`, `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC` if set.
- Not yet verified: the *Add compute* command inside the container (nested bubblewrap); Team /
  Enterprise owners must enable Remote compute.
