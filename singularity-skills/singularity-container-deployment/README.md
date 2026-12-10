# singularity-container-deployment

Skill module: release a validated Singularity/Apptainer image - copy to
`/flask/apps/containers/all-singularity-images/`, publish publicly on Docker Hub (one rootfs
layer pushed from NEMO with crane), set the Docker Hub description, verify by pulling back, and
update README/DOCKERHUB.md on a development branch. Rules and background: `SKILL.md`.

| file | content |
|---|---|
| `SKILL.md` | the skill (ClawBio layout) |
| `scripts/deploy_to_flask.sh` | checked copy to /flask (no overwrite, sha256, mode + ACL from previous image) |
| `scripts/build_oci_layer.sh` | Slurm job: SIF squashfs -> rootfs tar.gz inside one fakeroot session |
| `scripts/push_dockerhub.sh` | crane push + config/labels + optional `latest`, token from `$DOCKERHUB_TOKEN` |
| `scripts/dockerhub_repo_meta.sh` | Docker Hub short/full description and public visibility via the Hub API |
| `scripts/verify_pull.sh` | Slurm job: anonymous pull-back and comparison with the deployed image |
| `scripts/inside_checks.sh` | in-image checks (shared with the build skill) |
| `templates/dockerhub_full_description.md` | Docker Hub page text: Claude update, pull commands, GitHub and definition-file links |

Status: used for the v4 release on 10 Dec 2026 (deploy to /flask, layer build 12 min, push
`2026.12` + `latest`, description via API HTTP 200, pull-back check). See `reference/release_2026.12.md`.
