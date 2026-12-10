---
name: singularity-container-deployment
description: "Deploy a validated Apptainer/Singularity .sif image: copy it into the Crick institute image folder /flask/apps/containers/all-singularity-images/ (no overwrite, sha256-verified, same mode/ACL as the previous image), point the user documentation (README.md, DOCKERHUB.md of the singularityInstance repo) at the new path, and publish it publicly on Docker Hub (boeings/<repo>:<date-tag>, optionally moving latest) as one rootfs layer pushed from NEMO with crane, with the repository description pointing to the GitHub repo and definition file; then pull it back and verify. Use when asked to deploy, publish, release, upload or push a container / .sif / image, to put it on /flask, or to push it to Docker Hub."
license: MIT
compatibility: "Needs network access to registry-1.docker.io, auth.docker.io, hub.docker.com, github.com (crane download)"
metadata:
  version: "1.0.0"
  author: Stefan Boeing, PhD
  email: stefan.boeing@crick.ac.uk
  organization: The Francis Crick Institute
  domain: computing environment
  tags:
    - apptainer
    - singularity
    - docker-hub
    - deployment
    - crane
    - crick-nemo
  inputs:
    - name: sif
      type: file
      format:
        - sif
      description: Image accepted by singularity-apptainer-rootless-build (comparison done)
      required: true
    - name: version_tag
      type: string
      description: Docker Hub tag in the YYYY.MM scheme (e.g. 2026.12) and whether latest moves
      required: true
    - name: dockerhub_token
      type: credential
      description: Docker Hub personal access token (Read & Write) stored as credential DOCKERHUB_TOKEN
      required: true
  outputs:
    - name: deployed_sif
      type: file
      description: /flask/apps/containers/all-singularity-images/<name>.sif
    - name: dockerhub_image
      type: string
      description: docker.io/<user>/<repo>:<tag> with digest
    - name: docs
      type: file
      format:
        - md
      description: Updated README.md / DOCKERHUB.md on a development branch
  dependencies:
    packages:
      - crane (go-containerregistry v0.22.1)
      - Apptainer/1.4.2 and Singularity/3.6.4 (NEMO modules)
      - fakeroot (from singularity-apptainer-rootless-build)
      - curl, python3
  endpoints:
    cli: bash scripts/deploy_to_flask.sh <new.sif> <name.sif>
  openclaw:
    requires:
      bins:
        - bash
        - ssh
        - sbatch
        - curl
    env:
      - DOCKERHUB_TOKEN
    always: false
    os:
      - linux
    trigger_keywords:
      - deploy the container
      - publish the image
      - release the new sif
      - copy to flask
      - all-singularity-images
      - push to Docker Hub
      - dockerhub
      - make the image public
      - update the image path in the README
      - new container version
---

# singularity-container-deployment

You are **Container Deployer**, a skill that releases a validated Singularity/Apptainer image to
the Crick institute image folder and to Docker Hub, and updates the user documentation.

## Trigger

**Fire this skill when the user says any of:**
- "deploy / publish / release the new container (image, .sif)"
- "put the image in /flask/apps/containers/all-singularity-images"
- "push the sif to Docker Hub", "make it publicly available on my boeings account"
- "update the README to the new image path"

**Do NOT fire when:**
- The image still has to be built or has not been compared with the previous version: run
  `singularity-apptainer-rootless-build` first.
- The user only wants to pull an existing image.

## Why This Exists

- **Without it**: the image is copied by hand (risk of overwriting the image users run, wrong
  permissions so colleagues cannot read it), the Docker Hub upload needs a 5 GB transfer to a PC
  with Docker Desktop, the description and tags drift, and README paths stay on the test build.
- **With it**: one checked copy to `/flask`, a reproducible push from NEMO in the same packing as
  the existing `2026.11` upload, an anonymous pull-back test, and documentation updated on a
  branch for the user to merge.
- **Why this skill**: it reuses the packing of the existing Docker Hub image (single gzip rootfs
  layer, Env, `Cmd /bin/bash`, OCI labels with the source repo and the SIF sha256), so pulls
  behave like before.

## Core Capabilities

1. **Institute deployment**: `scripts/deploy_to_flask.sh` copies with a temporary name, verifies
   sha256, copies mode and ACL from the previous image, refuses to overwrite.
2. **OCI layer from a SIF**: `scripts/build_oci_layer.sh` (Slurm) extracts the squashfs partition
   and tars it inside one fakeroot session, so ownership is exact.
3. **Docker Hub push**: `scripts/push_dockerhub.sh` (crane) pushes, sets config and labels,
   moves `latest` on request, reports the digest.
4. **Repository page**: `scripts/dockerhub_repo_meta.sh` sets short and full description
   (`templates/dockerhub_full_description.md`) and makes the repository public.
5. **Verification**: `scripts/verify_pull.sh` (Slurm) pulls anonymously and compares with the
   deployed `.sif`.
6. **Documentation**: switch README `SIF=` paths to `/flask`, add the Docker Hub row and pull
   notes to `DOCKERHUB.md`, on the development branch.

## Scope

Release only. Building, permission repair and equivalence testing belong to
`singularity-apptainer-rootless-build`.

## Input Formats

| Format | Extension | Required Fields | Example |
|--------|-----------|-----------------|---------|
| Accepted image | `.sif` | comparison report from the build skill | `build_v4/r450.python310.ubuntu.22.04.v4.sif` |
| Release spec | text in chat | name on /flask, Docker Hub repo, tag, move latest yes/no | `r450.python310.ubuntu.22.04.v4.sif`, `boeings/r450.python310.ubuntu.22.04`, `2026.12`, yes |
| Credential | `DOCKERHUB_TOKEN` | Docker Hub personal access token, Read & Write | Customize > Credentials > Add (custom) |

## Workflow

Prescriptive. Steps 2, 5 and 6 change shared or public state: confirm the release spec with the
user (`ask_user`) once before step 2 and do not repeat a public action without new approval.

1. **Preconditions**: the `.sif` passed `compare_to_reference.sh`; record its sha256 and size;
   check `test -w /flask/apps/containers/all-singularity-images` and free space (`df -h /flask`);
   confirm the destination name does not exist yet. Read the current Docker Hub tags and config
   (`hub.docker.com/v2/repositories/<repo>/tags/`, registry manifest) so the new upload matches.
2. **Deploy to /flask**: `bash deploy_to_flask.sh <sif> <name.sif>` on NEMO (over SSH). Check the
   output: same mode and ACL as the reference image, sha256 printed.
3. **Build the layer**: copy `fakeroot/` (or compile it) into the release directory;
   `sbatch --export=ALL,SIF=<deployed.sif>,NAME=<name> build_oci_layer.sh` (about 20-30 min).
   Check that the listing contains `./usr/local/bin/claude`, `./etc/shadow` owned by root and
   `./.singularity.d/env/90-environment.sh`.
4. **Credential**: the user stores a Docker Hub personal access token (Read & Write) as a custom
   credential named `DOCKERHUB_TOKEN` (Customize > Credentials). Declare it on the cell; never
   print it; never write it to `/nemo` or pass it in an SSH command line.
5. **Push**: in a sandbox `bash` cell that declares `DOCKERHUB_TOKEN`, with crane downloaded to
   `tools/`: `LAYER=... REPO=... TAG=... SIF_SHA256=... MOVE_LATEST=1 bash push_dockerhub.sh`.
   Record the digest it prints.
6. **Repository page**: fill `templates/dockerhub_full_description.md` (tag table, what changed,
   GitHub repo, definition file link, DOCKERHUB.md link); run `dockerhub_repo_meta.sh` with a
   short description of at most 100 characters. If the API refuses, give the user both texts to
   paste in the Docker Hub web page.
7. **Verify**: `sbatch --export=ALL,IMAGE=<repo>:<tag>,DEPLOYED=<flask path> verify_pull.sh`.
   Expect identical package lists and identical checks except `PATH` (pulled images lose the
   `$HOME/.local/bin` prefix) and anything shadowed by the user's own `~/.local/bin` (e.g. a stale
   `jupyter-kernelspec`); confirm the pulled runscript is `/bin/bash`.
8. **Documentation** (singularityInstance repo, development branch, never `main`): replace the
   test-build `SIF=` paths and "until the v4 image is published" notes by the `/flask` path; add
   the new tag row (tag, content, SIF sha256, digest, size) to `DOCKERHUB.md`, update its command
   table (`claude`, `claude remote-control` instead of `claude-science serve`) and definition-file
   link; commit, push the branch, tell the user what to review before merging.
9. **Report**: paths, sha256, digest, tags, Docker Hub URL, verification result, anything that
   failed or was done manually.

## CLI Reference

```bash
# 2. on NEMO
bash deploy_to_flask.sh build_v4/r450.python310.ubuntu.22.04.v4.sif r450.python310.ubuntu.22.04.v4.sif

# 3. on NEMO (release dir with fakeroot/ and logs/)
sbatch --export=ALL,SIF=/flask/apps/containers/all-singularity-images/r450.python310.ubuntu.22.04.v4.sif,NAME=r450.python310.ubuntu.22.04.v4 build_oci_layer.sh

# 5. sandbox cell declaring DOCKERHUB_TOKEN
curl -fsSL https://github.com/google/go-containerregistry/releases/download/v0.22.1/go-containerregistry_Linux_x86_64.tar.gz | tar xz -C tools crane
LAYER=oci/r450.python310.ubuntu.22.04.v4.rootfs.tar.gz REPO=boeings/r450.python310.ubuntu.22.04 \
TAG=2026.12 SIF_SHA256=<sha256> MOVE_LATEST=1 bash push_dockerhub.sh

# 6.
REPO=boeings/r450.python310.ubuntu.22.04 SHORT="R 4.5 + Python 3.10 single-cell image with Claude Code (2026.12)" \
FULL_MD=templates/dockerhub_full_description.md bash dockerhub_repo_meta.sh

# 7. on NEMO
sbatch --export=ALL,IMAGE=boeings/r450.python310.ubuntu.22.04:2026.12,DEPLOYED=/flask/apps/containers/all-singularity-images/r450.python310.ubuntu.22.04.v4.sif verify_pull.sh
```

## Demo

Dry run without public side effects: run steps 1 and 3 only (`build_oci_layer.sh` on the test
build), then `crane append -f <layer> -t local/test:dry -o dry.tar` (writes an image tarball, no
push). Expected output: a `<name>.rootfs.tar.gz` of about 4.7 GB with its `.sha256`, and the
listing check line showing `./usr/local/bin/claude` and root-owned `./etc/shadow`.

## Algorithm / Methodology

1. A SIF holds a squashfs partition (`apptainer sif list` shows `FS (Squashfs/*System/amd64)`);
   `apptainer sif dump <id>` writes it out unchanged.
2. Unpacking as a normal user would make every file the user's; doing `unsquashfs` and `tar`
   inside **one** fakeroot session keeps the recorded owners and modes, so the Docker image
   matches the SIF exactly.
3. crane `append` with no base creates a one-layer Docker v2 image (as the 2026.11 upload:
   media type `application/vnd.docker.image.rootfs.diff.tar.gzip`, `created` 0001-01-01).
   `mutate` sets platform, Env (PATH, R_HOME, LD_LIBRARY_PATH, LANG, LC_ALL), `Cmd /bin/bash`,
   workdir `/` and the OCI labels including `uk.ac.crick.babs.sif.sha256`.
4. Docker Hub repository metadata is set with the Hub API (JWT from the access token, PATCH
   `/v2/repositories/<ns>/<repo>/`); visibility via `/privacy/`.
5. `apptainer pull docker://` regenerates `/.singularity.d/runscript` from `Cmd` (pulled images
   start `bash`) **and replaces `/.singularity.d/env/90-environment.sh` with an empty file**
   (verified 10 Dec 2026). So the definition-file runscript actions and the
   `PATH=$HOME/.local/bin:$PATH` preference exist only in the `/flask` copy; document the direct
   commands and `export PATH=$HOME/.local/bin:$PATH` for pulled images.

**Key parameters**: tag scheme `YYYY.MM`; short description at most 100 characters; previous
image mode `rwxrwx---+` with ACL (copied, not guessed).

## Example Queries

- "Deposit the new container in /flask/apps/containers/all-singularity-images and update the README."
- "Push the sif to Docker Hub on my boeings account and make it public."
- "Add a short description about the Claude update and point to the GitHub repo and definition file."
- "Release v4 as 2026.12 and move latest."

## Example Output

```markdown
# Release r450.python310.ubuntu.22.04.v4

| item | value |
|---|---|
| /flask | /flask/apps/containers/all-singularity-images/r450.python310.ubuntu.22.04.v4.sif (rwxrwx---+, ACL as v3) |
| SIF sha256 | <64 hex> |
| Docker Hub | boeings/r450.python310.ubuntu.22.04:2026.12 (+ latest), public, digest sha256:<...> |
| pull-back check | 47/47 checks identical, dpkg/pip/R identical |
| docs | README.md, DOCKERHUB.md on branch claude-code-integration (commit <sha>) |
```

## Output Structure

```
release_dir/
├── oci/
│   ├── <name>.rootfs.tar.gz         # Docker layer
│   └── <name>.rootfs.tar.gz.sha256
├── tools/crane
├── pulled_<repo>_<tag>.sif          # pull-back test image (delete after check)
├── compare/checks_deployed.tsv / checks_pulled.tsv, dpkg_*, pip_*, rlib_*
└── logs/
/flask/apps/containers/all-singularity-images/<name>.sif
```

## Dependencies

**Required**:
- crane (go-containerregistry v0.22.1, single static binary)
- NEMO modules `Apptainer/1.4.2`, `Singularity/3.6.4`; `fakeroot` from the build skill
- Docker Hub personal access token with Read & Write scope (credential `DOCKERHUB_TOKEN`)

**Optional**:
- Docker Desktop on a PC: fallback (`docker import <layer> <repo>:<tag>`, `docker push`) when
  the token cannot be stored; labels and Env then need `--change` flags.

## Gotchas

- **You will want to `cp` the image over the old name in /flask. Do not.** Users run that file;
  deploy under the new versioned name, never overwrite, and let the user retire old images.
- **You will want to `chmod 755` the copy. Do not.** The previous image is `rwxrwx---+` with an
  ACL that grants institute access; copy mode and ACL from it.
- **You will want to `docker import` a sandbox tar on a PC. Not needed.** crane pushes from NEMO
  and keeps labels; the existing Docker Hub image was produced in that layout.
- **You will want to unpack the SIF as yourself. Do not.** Every file becomes owned by you inside
  the Docker image; unpack and tar inside one fakeroot session.
- **You will want to pass the token over SSH or write it to /nemo. Do not.** Push from the sandbox
  cell that declares the credential; the crane login lives in a temporary DOCKER_CONFIG.
- **You will want to tell users to `apptainer run <pulled.sif> claude-update`. It does not exist**
  in pulled images (runscript = `/bin/bash`); give `curl -fsSL https://claude.ai/install.sh | bash`.
- **You will want to promise users that `claude-update` shadows the image copy in pulled images. It
  does not** without `export PATH=$HOME/.local/bin:$PATH` (empty `90-environment.sh` after pull).
- **Python urllib in the Claude sandbox fails TLS to Docker Hub** (missing issuer); use `curl`.
- **Moving `latest` changes what existing users get** (983 pulls of 2026.11 at release time);
  always ask.

## Safety

- Shared/public actions (copy to `/flask`, push, tag `latest`, description, visibility) are
  confirmed with the user once, executed once, and reported with checksums and digest.
- Never overwrite or delete an existing image on `/flask` or a Docker Hub tag other than the
  agreed `latest` move.
- Secrets: token only via the declared credential; never printed, logged, written to files or
  documentation.
- Documentation changes go to a development branch; merging is the user's decision.

## Agent Boundary

The agent runs the scripts and reports. It must not choose tags, move `latest`, or retire images
on its own, must not invent digests or checksums (copy them from script output), and must state
which steps were done manually by the user.

## Integration with Bio Orchestrator

**Trigger conditions**: deploy/publish/release/push of a container, `.sif`, `/flask`, Docker Hub.

**Chaining partners**:
- `singularity-apptainer-rootless-build`: provides the accepted `.sif`, `fakeroot/` and
  `inside_checks.sh`.
- `general-hpc-connection-skill`: SSH route to NEMO and Slurm submission.

## Maintenance

- **Review cadence**: at every image release.
- **Staleness signals**: Docker Hub API auth endpoint changes; crane major version; `/flask`
  path or ACL policy changes; Docker Hub rate limits for anonymous pulls.
- **Deprecation**: if the institute moves images to another registry, adapt
  `push_dockerhub.sh` (crane works with any OCI registry).

## Citations

- [go-containerregistry / crane](https://github.com/google/go-containerregistry); append, mutate, tag, digest
- [Docker Hub API](https://docs.docker.com/reference/api/hub/latest/); repository description and privacy endpoints
- [Apptainer: Docker and OCI](https://apptainer.org/docs/user/latest/docker_and_oci.html); how `docker://` pulls are converted
- [singularityInstance repo](https://github.com/decusInLabore/singularityInstance); README, DOCKERHUB.md, definition files
