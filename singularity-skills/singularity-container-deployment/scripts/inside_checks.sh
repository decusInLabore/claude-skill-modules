#!/bin/bash
# Runs INSIDE a container; prints "KEY<TAB>value" lines.
k(){ printf '%s\t%s\n' "$1" "$(eval "$2" 2>&1 | tr '\n' ' ' | sed 's/ *$//' | cut -c1-200)"; }
k os            'grep PRETTY_NAME /etc/os-release'
k R             'R --version | head -1'
k libR.so       'ls /usr/local/lib/R/lib/libR.so'
k R.h_Calloc    'grep -c "define Calloc" /usr/local/lib/R/include/R.h'
k libRblas      'readlink -f /usr/local/lib/R/lib/libRblas.so'
k libRlapack    'readlink -f /usr/local/lib/R/lib/libRlapack.so'
k R_capabilities 'Rscript -e "cat(names(which(capabilities())))"'
k R_BLAS        'Rscript -e "si<-sessionInfo(); cat(basename(si\$BLAS), basename(si\$LAPACK))"'
for p in IRkernel renv quarto remotes BiocManager limma reticulate sceasy; do
  k "Rpkg_$p" "R_LIBS_USER= Rscript -e 'cat(as.character(packageVersion(\"$p\")))'"
done
k python3.10    'python3.10 --version'
k python3       'python3 --version'
for p in rpy2 jupyter notebook jupyterlab ipykernel pip setuptools wheel; do
  k "py_$p" "python3.10 -m pip show $p 2>/dev/null | grep ^Version"
done
k rpy2_roundtrip 'python3.10 -c "import rpy2.robjects as ro; print(ro.r(\"sum(1:10)\")[0])"'
k py_ssl        'python3.10 -c "import ssl,sqlite3,bz2,lzma,ctypes,readline,tkinter; print(ssl.OPENSSL_VERSION)"'
k kernelspecs   'jupyter kernelspec list | tail -n +2 | awk "{print \$1}" | sort'
k aws           'aws --version'
k conda         '/opt/conda/bin/conda --version'
k code-server   'code-server --version | head -1'
k quarto        'quarto --version'
k pandoc        'pandoc --version | head -1'
k xelatex       'xelatex --version | head -1'
k java          'java -version 2>&1 | head -1'
k nvcc          'nvcc --version | tail -1'
k gdal          'gdal-config --version'
k bwrap         'bwrap --version'
k socat         'socat -V | grep "socat version"'
k git           'git --version'
k locale        'locale | grep -E "^LANG="'
k timezone      'readlink /etc/localtime'
k PATH          'echo $PATH'
k baked_claude  '/usr/local/bin/claude --version'
k baked_claude_science '/usr/local/bin/claude-science --version'
k dpkg_count    'dpkg-query -W | wc -l'
dpkg-query -W -f '${Package}\n' | sort > "$OUTDIR/dpkg_$TAG.txt"
python3.10 -m pip list --format=freeze 2>/dev/null | cut -d= -f1 | sort > "$OUTDIR/pip_$TAG.txt"
Rscript -e 'cat(sort(rownames(installed.packages(lib.loc=.Library))), sep="\n")' > "$OUTDIR/rlib_$TAG.txt" 2>/dev/null
