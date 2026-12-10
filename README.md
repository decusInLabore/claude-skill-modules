# claude-skill-modules
Claude Skill Module Collection

## Recent additions

### 2026-12-10 - `singularity-skills/`

New folder with two skill modules for Singularity/Apptainer containers on the Crick NEMO HPC,
written in the [ClawBio skill-builder](https://github.com/ClawBio/ClawBio/tree/main/skills/skill-builder)
layout (all 13 ClawBio checklist sections pass `skill_builder.py --validate-only`):

| skill | purpose |
|---|---|
| [`singularity-apptainer-rootless-build`](singularity-skills/singularity-apptainer-rootless-build/) | Build a `.sif` from a definition file on NEMO without root (`apptainer build --fakeroot` + self-compiled fakeroot, as Slurm jobs), repair fakeroot file modes, prove equivalence with the previous image; Claude Code in the container (rebuild-free updates). Used for the r450.python310 v4 image (Dec 2026). |
| [`singularity-container-deployment`](singularity-skills/singularity-container-deployment/) | Release a validated image: checked copy to `/flask/apps/containers/all-singularity-images/`, public Docker Hub push from NEMO with crane (`boeings/<repo>:<YYYY.MM>`, optional `latest`), Docker Hub description pointing to the GitHub repo and definition file, pull-back verification, README/DOCKERHUB.md update. Used for the v4 release (10 Dec 2026: `/flask` copy, Docker Hub `2026.12` + `latest`, v3 kept as `2026.11`). |

Source of the container work: [decusInLabore/singularityInstance](https://github.com/decusInLabore/singularityInstance), branch `claude-code-integration`.
