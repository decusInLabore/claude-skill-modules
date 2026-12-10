# Release record: r450.python310.ubuntu.22.04 v4 / 2026.12 (10 Dec 2026)

| step | result |
|---|---|
| /flask copy | `/flask/apps/containers/all-singularity-images/r450.python310.ubuntu.22.04.v4.sif`, 4,711,936,000 bytes, sha256 `6e8393111fd73977e6624079d7e42ac80154acd9f4df0f0fc7df3b27b9e347e5`, mode `rwxrwx---+`, ACL copied from v3 (job 66274869) |
| layer | `oci/r450.python310.ubuntu.22.04.v4.rootfs.tar.gz`, 4,735,286,205 bytes, 265,907 entries, 11 min 48 s (job 66274870) |
| push | `boeings/r450.python310.ubuntu.22.04:2026.12` and `latest` -> `sha256:3561cec22318b5e8edbcda687583c14a86bf9040d9df5549a65976aa2c42ef23`, amd64, Cmd `/bin/bash`, 8 labels |
| kept | `2026.11` (v3) `sha256:224110de13b8c71294e0c37d544dd55e982d7187ce8a953ad952a9fdb59b1b2c`, `2026.02` unchanged |
| description | PATCH HTTP 200, repository public |
| pull-back (job 66275633) | dpkg, pip, R base identical; checks identical except PATH (no `$HOME/.local/bin` prefix in pulled image, empty `90-environment.sh`) and kernelspecs (stale `~/.local/bin/jupyter-kernelspec` of the user shadows the image in the /flask copy) |
