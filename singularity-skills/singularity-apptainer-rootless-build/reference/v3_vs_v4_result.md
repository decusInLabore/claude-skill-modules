# v3 vs v4 comparison (first run of this skill, 8 Dec 2026)

- Build: `apptainer build --fakeroot` on NEMO, Apptainer 1.4.2, job 65987622 on cn056, 27 min,
  BUILD_EXIT=0, 4,711,936,000 bytes after mode repair. The first attempt (job 65985478, cn024)
  hung 54 min in `apt-get update` and was cancelled.
- Definition file: `r450.python310.ubuntu.22.04.v4.def`, sha256 prefix `5b8328d4fabf5f3f`.
- Reference: `/flask/apps/containers/all-singularity-images/r450.python310.ubuntu.22.04.v3.sif`.

| item | result |
|---|---|
| dpkg packages | 981 vs 981; only `nvidia-firmware-580-580.173.02` -> `580.196.07` |
| pip packages (python3.10) | 456 vs 456, identical names |
| R base library | 83 vs 83, identical |
| functional checks | 39/47 identical; differing: renv 1.2.4->1.3.1, rpy2 3.6.7->3.6.9, conda python3 3.14.7->3.14.10, aws-cli 2.36.39->2.43.5, conda 26.7.1->26.10.0, OpenJDK 1.8.0_502->_514, claude-science 0.1.41 -> Claude Code 2.1.340 |
| identical | R 4.5.0, libR.so, R.h Calloc patch, BLAS/LAPACK links, Python 3.10.0, Jupyter stack, kernelspecs, rpy2 round trip, AWS/conda present, code-server 4.104.0, Quarto 1.8.27, pandoc, XeTeX, nvcc, GDAL, bwrap 0.12.0, socat, git, locale, timezone, PATH |
| file modes before repair | 20 differences (600/700 instead of 644/755) |
| file modes after repair | 4 differences: 3 apt doc `changelog.gz` (symlink 777 in v3, file 644 in v4), `/usr/lib/udev/hwdb.bin` 444 -> 644 |
| ownership | service groups (shadow, utmp, staff, man) -> root:root; setuid/setgid/sticky identical |
| runtime | Singularity 3.6.4 and Apptainer 1.4.2: R, python3.10, claude 2.1.340, bwrap 0.12.0 OK |
