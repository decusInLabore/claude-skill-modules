# singularity-apptainer-rootless-build

Skill module: build an Apptainer/Singularity image on the Crick NEMO HPC **without root**
(`apptainer build --fakeroot` as Slurm jobs), repair fakeroot file modes, and prove the new image
matches a reference image. Rules and background: `SKILL.md`.

| file | content |
|---|---|
| `SKILL.md` | the skill (ClawBio layout) |
| `scripts/install_fakeroot.sh` | Slurm job: compile fakeroot 1.37.1.1 into `./fakeroot` (capset disabled for NEMO) |
| `scripts/build_sif.sh` | Slurm job: `apptainer build --fakeroot` -> `<NAME>.raw.sif` |
| `scripts/fix_permissions.sh` | Slurm job: restore root-build file modes -> `<NAME>.sif` |
| `scripts/inside_checks.sh` | runs inside an image; prints tool versions, package lists |
| `scripts/compare_to_reference.sh` | Slurm job: functional, package and permission diff vs a reference image |
| `templates/example_r450.python310.ubuntu.22.04.v4.def` | worked example: r450/python310 image with Claude Code (rebuild-free updates) |
| `reference/claude_in_container.md` | how Claude Code / Claude Science are wired into the image, and how users start them |
| `reference/v3_vs_v4_result.md` | the recorded v3 vs v4 comparison (first use of this skill) |

Copy `scripts/*.sh` and the `.def` into a build directory on `/nemo`, `mkdir logs`, then follow
the CLI Reference in `SKILL.md`.
