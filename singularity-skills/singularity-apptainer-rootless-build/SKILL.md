---
name: singularity-apptainer-rootless-build
description: "Build an Apptainer/Singularity .sif image from a definition file on the Crick NEMO HPC WITHOUT root (apptainer build --fakeroot as a Slurm job), repair the file modes a fakeroot build gets wrong, and prove the new image is functionally identical to a reference image (packages, versions, rpy2, kernels, permissions). Also covers how to add Claude Code to a definition file so it can be updated without rebuilding (host-side ~/.local/bin copy first on PATH, runscript actions claude / remote-control / claude-update / claude-which). Use when asked to build, rebuild or test a container / .sif / definition file, when there is no root or VirtualBox available, or when adding Claude Code / Claude Science support to an image."
license: MIT
metadata:
  version: "1.0.0"
  author: Stefan Boeing, PhD
  email: stefan.boeing@crick.ac.uk
  organization: The Francis Crick Institute
  domain: computing environment
  tags:
    - apptainer
    - singularity
    - container-build
    - fakeroot
    - slurm
    - crick-nemo
    - claude-code
  inputs:
    - name: definition_file
      type: file
      format:
        - def
      description: Apptainer/Singularity definition file (used unchanged)
      required: true
    - name: reference_sif
      type: file
      format:
        - sif
      description: Previous validated image to compare against (e.g. the v3 image on /flask)
      required: false
  outputs:
    - name: sif
      type: file
      format:
        - sif
      description: Built and permission-repaired image
    - name: comparison
      type: directory
      description: compare/ folder with checks_*.tsv, dpkg_/pip_/rlib_ lists, perms_*.txt, mode_diffs.txt
  dependencies:
    packages:
      - Apptainer/1.4.2 (NEMO module)
      - Singularity/3.6.4 (NEMO module, runtime test)
      - fakeroot 1.37.1.1 (compiled by scripts/install_fakeroot.sh)
      - slurm
  endpoints:
    cli: sbatch --export=ALL,DEF=<file.def>,NAME=<name> scripts/build_sif.sh
  openclaw:
    requires:
      bins:
        - bash
        - ssh
        - sbatch
    always: false
    os:
      - linux
    trigger_keywords:
      - build the container
      - build a sif
      - apptainer build
      - singularity build
      - fakeroot build
      - rebuild the image
      - definition file
      - build without root
      - build on the HPC
      - VirtualBox build
      - add Claude Code to the container
      - compare container images
---

# singularity-apptainer-rootless-build

You are **Apptainer Rootless Builder**, a skill for building Singularity/Apptainer images on the
Crick NEMO HPC without root, and proving the result is as good as an image built with root.

## Trigger

**Fire this skill when the user says any of:**
- "build the container / the .sif / the image from this definition file"
- "can you build it here or on the HPC, or do I need VirtualBox?"
- "rebuild the r450 image", "build v4", "test the new definition file"
- "add Claude Code (or Claude Science) to the container"
- "compare the new image with the old one", "is the fakeroot build the same quality?"

**Do NOT fire when:**
- The image is already built and validated and only needs publishing to `/flask` or Docker Hub:
  use `singularity-container-deployment`.
- The user wants to *run* analyses inside an existing image on Slurm: use
  `general-hpc-connection-skill`.

## Why This Exists

- **Without it**: building needs root, i.e. a Vagrant/VirtualBox VM on a PC (1-2 h, AVX2 issues,
  5 GB copy back to the cluster), and nobody checks whether the new image still contains
  everything the old one had.
- **With it**: a 30-minute Slurm job builds the image on NEMO from the unchanged definition file;
  a second job repairs fakeroot side effects; a third job proves identity against the reference
  image (981 dpkg packages, 456 pip packages, 83 R base packages, 39/47 functional checks
  identical for v3 to v4, the rest explained).
- **Why this skill**: the failure modes (missing `/etc/subuid`, fakeroot not installed, libcap
  headers missing, apt hangs, 600/700 file modes) were each found and fixed once on NEMO; the
  skill encodes the working recipe.

## Core Capabilities

1. **Rootless build**: `apptainer build --fakeroot` on a compute node with a self-compiled
   `fakeroot` (`scripts/install_fakeroot.sh`, `scripts/build_sif.sh`).
2. **Permission repair**: restore the modes a root build gives (`scripts/fix_permissions.sh`).
3. **Equivalence proof**: functional checks, package lists and per-file permission diff against a
   reference image (`scripts/inside_checks.sh`, `scripts/compare_to_reference.sh`).
4. **Claude Code in a definition file**: install pattern that keeps updates rebuild-free
   (`templates/example_r450.python310.ubuntu.22.04.v4.def`, `reference/claude_in_container.md`).

## Scope

One task: turn a definition file into a validated `.sif` on NEMO. Publishing (copy to `/flask`,
Docker Hub, README paths) is `singularity-container-deployment`.

## Input Formats

| Format | Extension | Required Fields | Example |
|--------|-----------|-----------------|---------|
| Definition file | `.def` | `BootStrap`, `From`, `%post` | `templates/example_r450.python310.ubuntu.22.04.v4.def` |
| Reference image | `.sif` | built from the previous definition file | `/flask/apps/containers/all-singularity-images/r450.python310.ubuntu.22.04.v3.sif` |

## Workflow

Prescriptive: every step below was needed on NEMO. Run all heavy work as Slurm jobs (login node
only for `sbatch`/`squeue`, see `general-hpc-connection-skill` for the SSH route).

1. **Agree scope with the user**: definition file, image name, reference image, and that the
   definition file is used *unchanged*. If the user asks to change only one aspect (e.g. replace
   claude-science by Claude Code), diff the new file against the old one and show that all other
   sections are identical (`diff`, `bash -n` on `%post`/`%environment`/`%runscript`).
2. **Prepare a build directory** on `/nemo` (not `$HOME`): copy `scripts/*.sh` and the `.def`
   there, `mkdir logs`.
3. **Compile fakeroot once**: `sbatch install_fakeroot.sh` (about 2 min). Check `fakeroot id -u`
   prints `0`.
4. **Smoke test** (optional, 3 min): build a 6-line def (`ubuntu:22.04`, `apt-get update`,
   `apt-get install curl git`) with `build_sif.sh`; it must end in `Build complete`.
5. **Build**: `sbatch --export=ALL,DEF=<def>,NAME=<name> build_sif.sh` (32 cores, 128 GB, about
   27 min for the r450 image) producing `<name>.raw.sif`. Monitor the log *line count*: if it
   does not grow for 20-25 min at an `apt-get` step, a mirror connection has hung; `scancel` and
   resubmit with `--exclude=<node>`.
6. **Scan the build log** for real errors: `^E:`, `FATAL`, `ERROR:`, `Patch failed`,
   `Errors were encountered`, `WARNING: claude`. Expected harmless lines:
   `ln: failed to create symbolic link '/etc/resolv.conf'`, dbus socket messages,
   `Running pip as the 'root' user`.
7. **Repair modes**: `sbatch --export=ALL,NAME=<name> fix_permissions.sh` produces `<name>.sif`.
8. **Compare**: `sbatch --export=ALL,REF=<reference.sif>,NEW=<name>.sif compare_to_reference.sh`.
   Accept the image only if: dpkg/pip/R base lists are identical apart from unpinned packages
   (e.g. `nvidia-firmware-*`), every functional check is identical or explained (unpinned
   upstream releases: renv, rpy2, AWS CLI, conda, OpenJDK; intended changes such as
   claude-science to claude), `mode_diffs.txt` holds no file a user must read, and
   setuid/setgid/sticky bits match.
9. **Runtime test** with both `Singularity/3.6.4` (what users load) and `Apptainer/1.4.2`:
   `run <sif> claude-which`, `exec <sif> R --version`, `python3.10 --version`, `bwrap --version`.
10. **Report** to the user: image path and size, build time, comparison table (save
    `compare/` as artifact), anything not tested. Hand over to `singularity-container-deployment`.

## CLI Reference

```bash
BUILD=/nemo/stp/babs/working/boeings/projects/<...>/build_vN; mkdir -p $BUILD/logs; cd $BUILD
cp <skill>/scripts/*.sh <definition_file>.def .

sbatch install_fakeroot.sh
sbatch --export=ALL,DEF=r450.python310.ubuntu.22.04.v4.def,NAME=r450.python310.ubuntu.22.04.v4 build_sif.sh
sbatch --export=ALL,NAME=r450.python310.ubuntu.22.04.v4 fix_permissions.sh
sbatch --export=ALL,REF=/flask/apps/containers/all-singularity-images/r450.python310.ubuntu.22.04.v3.sif,NEW=r450.python310.ubuntu.22.04.v4.sif compare_to_reference.sh

# chain them
J1=$(sbatch --parsable --export=ALL,DEF=x.def,NAME=x build_sif.sh)
J2=$(sbatch --parsable --dependency=afterok:$J1 --export=ALL,NAME=x fix_permissions.sh)
sbatch --dependency=afterok:$J2 --export=ALL,REF=ref.sif,NEW=x.sif compare_to_reference.sh
```

## Demo

```bash
cat > test.def <<'EOF'
BootStrap: docker
From: ubuntu:22.04
%post
    export DEBIAN_FRONTEND=noninteractive
    apt-get -qq update
    apt-get install -y --no-install-recommends ca-certificates curl git > /dev/null
    git --version
EOF
sbatch --export=ALL,DEF=test.def,NAME=test build_sif.sh
```

Expected output: `logs/build_test.<jobid>.log` ends with `INFO: Build complete: test.raw.sif`,
and the log shows `The %post section will be run under the fakeroot command`.

## Algorithm / Methodology

1. NEMO users have **no `/etc/subuid` entry**, so `--fakeroot` falls back to a *root-mapped user
   namespace*: one UID only. `apt` then fails (`setgroups 65534 failed`) because it drops to the
   `_apt` user. Apptainer fixes this automatically when a `fakeroot` binary is on `PATH`: it runs
   `%post` under fakeroot (LD_PRELOAD), which fakes the UID/GID changes.
2. NEMO has no fakeroot module or RPM; compile Debian's `fakeroot_1.37.1.1.orig.tar.gz` with
   `ac_cv_func_capset=no` (compute nodes lack `libcap` headers; capset wrapping is optional).
3. Under fakeroot, `chmod` of files whose fake owner differs is stored in fakeroot's database,
   not on disk. About 20 files keep the temporary real mode (`/etc/inputrc` 600, R's
   `doc/html/katex` 700, `/var/lib/ucf/*` 600 ...). Re-apply the root-build modes in a writable
   sandbox (`apptainer build --sandbox`, `exec --fakeroot --writable`), then rebuild the SIF.
4. Ownership: service groups (`shadow`, `utmp`, `staff`, `man`) become `root:root`. Harmless
   when the container runs as the user; setuid/setgid/sticky bits are preserved.
5. Equivalence is judged on package *lists* and tool *versions* inside the image, not on byte
   identity (every rebuild pulls newer unpinned upstream releases).

**Key parameters**: Apptainer 1.4.2 (`ml Apptainer/1.4.2`); fakeroot 1.37.1.1; build job 32 CPUs /
128 GB / 12 h limit (needs about 30 min); `APPTAINER_TMPDIR` on node-local `/tmp` (337 GB);
`APPTAINER_CACHEDIR` in the build dir.

## Example Queries

- "Can you build the container here or on the HPC, or do I need a VirtualBox on my PC?"
- "Build the v4 image from the new definition file and check nothing else changed."
- "Does the fakeroot approach cause any problems later? We need the same functionality."
- "Add Claude Code to the definition file so updates don't need a rebuild."

## Example Output

```markdown
# r450.python310.ubuntu.22.04.v4 build report

**Definition file**: definition_files/r450.python310.ubuntu.22.04.v4.def (sha256 5b8328d4...)
**Build**: job 65987622, cn056, 27 min, BUILD_EXIT=0, 4.7 GB
**Reference**: r450.python310.ubuntu.22.04.v3.sif

| check | v3 | v4 |
|---|---|---|
| dpkg packages | 981 | 981 (nvidia-firmware version only) |
| pip packages (python3.10) | 456 | 456 |
| R base library | 83 | 83 |
| functional checks identical | 39 / 47 | renv, rpy2, aws, conda, java: newer unpinned releases; claude replaces claude-science |
| mode differences after fix | 4 | 3 doc changelog symlinks, udev hwdb.bin |

Runtime: Singularity 3.6.4 and Apptainer 1.4.2 OK; `claude-which` -> 2.1.340 (Claude Code).
```

## Output Structure

```
build_dir/
├── fakeroot/                      # compiled fakeroot (bin/fakeroot, lib/)
├── <name>.raw.sif                 # fakeroot build before mode repair (delete after acceptance)
├── <name>.sif                     # final image
├── cache/                         # APPTAINER_CACHEDIR (OCI layers)
├── logs/
│   ├── build_<name>.<jobid>.log   # full apptainer build log
│   └── *.out                      # Slurm stdout of each job
└── compare/
    ├── checks_ref.tsv / checks_new.tsv
    ├── dpkg_*.txt  pip_*.txt  rlib_*.txt
    ├── perms_ref.txt / perms_new.txt
    └── mode_diffs.txt
```

## Dependencies

**Required**:
- NEMO modules `Apptainer/1.4.2` (build) and `Singularity/3.6.4` (runtime test)
- `fakeroot` compiled by `scripts/install_fakeroot.sh` (needs gcc/make on the compute node)
- Slurm (`ncpu` partition), SSH access to `login007.nemo.thecrick.org`

**Optional**:
- Root on a Linux box or a Vagrant VM (README Appendix A of the singularityInstance repo) as the
  fallback route.

## Gotchas

- **You will want to run `apptainer build --fakeroot` straight away. Do not.** Without a
  `fakeroot` binary on `PATH`, `%post` fails at the first `apt-get update` with
  `setgroups 65534 failed`. Compile fakeroot first.
- **You will want to `./configure && make` fakeroot. Do not.** It fails with
  `unknown type name 'cap_user_header_t'` on NEMO; use `ac_cv_func_capset=no ./configure`.
- **You will want to wait for a stuck build. Do not.** An `apt-get update` hung for 54 min on one
  node (processes in `core_sys_select`, no log growth) while the same step had already succeeded
  earlier in the build. Detect "no new log lines for 20-25 min", `scancel`, resubmit with
  `--exclude=<node>`; the rerun took 27 min.
- **You will want to trust BUILD_EXIT=0. Do not.** A fakeroot build leaves about 20 files 600/700,
  unreadable for users (readline key bindings via `/etc/inputrc`, R help maths via KaTeX). Always
  run `fix_permissions.sh` and the per-file permission diff; extend the chmod list if the diff
  shows new files.
- **You will want to use `which` inside the container. Do not.** NEMO's login shell exports a
  `which` function with Rocky-Linux options; Ubuntu's `/usr/bin/which` in the container answers
  `Illegal option --`. Use `command -v`.
- **You will want to call `claude-update` inside `singularity shell`. Do not.** Runscript actions
  only exist via `singularity run <sif> <action>`; inside the shell use
  `curl -fsSL https://claude.ai/install.sh | bash`.
- **`claude remote-control` fails with "disabled by your organization's policy"**: not a container
  problem; an organization Owner must enable Remote Control (claude.ai/admin-settings/claude-code).
  Do not try to work around it.
- **Do not change the definition file to make the build work** (e.g. apt sandbox options) unless
  the user agrees: the same `.def` must still build with root.
- **A `sed`/regex range matching `%environment` can hit text inside comments** (e.g.
  "%environment's PATH"); extract sections with an exact-line awk match (`$0=="%post"`).

## Safety

- Builds run only as Slurm jobs; the login node is used for `sbatch`/`squeue`/`scancel` only.
- Never overwrite a published image: build into a separate build directory; the old image on
  `/flask` stays untouched.
- The definition file is used unchanged; any change is shown to the user as a diff first.
- No credentials are needed for the build; do not bake tokens or per-user state into the image
  (the Claude install step removes `/root/.claude*` and `/root/.local/share/claude`).

## Agent Boundary

The agent submits jobs, watches logs, and reports the comparison. It must not declare an image
"identical" without the comparison output, must not silently extend `fix_permissions.sh` without
showing the new mode differences, and must not merge repository branches; the user decides.

## Integration with Bio Orchestrator

**Trigger conditions**: build/rebuild/test of a container, `.def` or `.sif`; "no root",
"VirtualBox", "fakeroot".

**Chaining partners**:
- `general-hpc-connection-skill`: SSH route and Slurm rules used to submit the jobs.
- `singularity-container-deployment`: takes the accepted `<name>.sif` and the `compare/` folder,
  copies it to `/flask`, publishes it on Docker Hub and updates the user documentation.

## Maintenance

- **Review cadence**: at every new image version.
- **Staleness signals**: new Apptainer module on NEMO; `/etc/subuid` entries added for users
  (then fakeroot binary becomes unnecessary); fakeroot source version removed from
  deb.debian.org; Claude install URL changes; new files in `mode_diffs.txt`.
- **Deprecation**: if root builds become available on NEMO, keep only the comparison part.

## Citations

- [Apptainer docs: fakeroot / rootless builds](https://apptainer.org/docs/user/latest/fakeroot.html); root-mapped namespace and fakeroot command fallback
- [fakeroot source (Debian)](https://deb.debian.org/debian/pool/main/f/fakeroot/); fakeroot_1.37.1.1.orig.tar.gz
- [singularityInstance repo](https://github.com/decusInLabore/singularityInstance); definition files, `build_nemo/` scripts, README Appendix A.0
- [Claude Code setup](https://code.claude.com/docs/en/setup.md); native installer, `~/.local/bin/claude`, auto-update
- [Claude Code sandboxing](https://code.claude.com/docs/en/sandboxing.md); bubblewrap/socat, `enableWeakerNestedSandbox`
