# r450.python310.ubuntu.22.04

R 4.5.0 and Python 3.10 on Ubuntu 22.04 for single-cell analysis (Jupyter with R and Python
kernels, rpy2, code-server, Quarto, TeX, CUDA toolkit, conda), built as a Singularity/Apptainer
image and published here so it can be pulled without building.

## What's new in 2026.12: Claude Code instead of claude-science

The standalone Claude Science app is retired; Claude Science now runs inside Claude
(claude.ai/science). This image replaces `claude-science` with **Claude Code** (`claude`):

- `claude` - Claude Code in the terminal
- `claude remote-control` - Claude Code in the browser at claude.ai/code
- the image can also act as compute for Claude Science: run the *Add compute* command from
  claude.ai/science inside the container

**Updating Claude needs no new image.** Run `curl -fsSL https://claude.ai/install.sh | bash` once
inside the container (or `apptainer run <sif> claude-update` on an image built from the
definition file). Claude Code then lives in your home folder (`~/.local/bin/claude`) and keeps
itself up to date. In an image pulled from here, put it first on `PATH` once per shell:
`export PATH=$HOME/.local/bin:$PATH` (images built from the definition file do this themselves).

Everything else is unchanged from `2026.11`.

## Pull

```bash
apptainer pull r450.python310.ubuntu.22.04_2026.12.sif docker://boeings/r450.python310.ubuntu.22.04:2026.12
# Singularity 3.x: replace apptainer by singularity
docker pull boeings/r450.python310.ubuntu.22.04:2026.12
```

| Tag | Content |
|---|---|
| `2026.12`, `latest` | v4 image with Claude Code |
| `2026.11` | v3 image with claude-science (retired app) |

## Instructions and definition file

- Full instructions (NEMO/HPC sessions, Jupyter, Claude, building): https://github.com/decusInLabore/singularityInstance
- Definition file: https://github.com/decusInLabore/singularityInstance/blob/main/definition_files/r450.python310.ubuntu.22.04.v4.def
- Pull-specific notes: https://github.com/decusInLabore/singularityInstance/blob/main/DOCKERHUB.md
