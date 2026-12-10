#!/bin/bash
#SBATCH --job-name=compare_images
#SBATCH --partition=ncpu
#SBATCH --time=02:00:00
#SBATCH --cpus-per-task=4
#SBATCH --mem=32G
#SBATCH --output=logs/%x.%j.out
# Functional + permission comparison of a new image against a reference image.
#   sbatch --export=ALL,REF=/flask/apps/containers/all-singularity-images/r450.python310.ubuntu.22.04.v3.sif,NEW=r450.python310.ubuntu.22.04.v4.sif compare_to_reference.sh
# Then diff compare/checks_ref.tsv vs compare/checks_new.tsv, and the dpkg_/pip_/rlib_/perms_ files.
B=$SLURM_SUBMIT_DIR; cd $B; OUT=$B/compare; mkdir -p $OUT
ml Singularity/3.6.4
for t in ref new; do img=$REF; [ $t = new ] && img=$NEW
  singularity exec --cleanenv --env OUTDIR=$OUT,TAG=$t --bind /nemo:/nemo,/camp:/camp,/flask:/flask $img bash $B/inside_checks.sh > $OUT/checks_$t.tsv 2>$OUT/checks_$t.err
  singularity exec --cleanenv $img bash -c 'for d in /bin /etc /lib /opt /root /sbin /tmp /usr /var; do find $d -xdev -printf "%m %u %g %p\n" 2>/dev/null; done' | sort -k4 > $OUT/perms_$t.txt
done
diff <(sort $OUT/checks_ref.tsv) <(sort $OUT/checks_new.tsv)
diff $OUT/dpkg_ref.txt $OUT/dpkg_new.txt; diff $OUT/pip_ref.txt $OUT/pip_new.txt; diff $OUT/rlib_ref.txt $OUT/rlib_new.txt
join -1 4 -2 4 -o 0,1.1,2.1 <(awk '{print $1,$2,$3,$4}' $OUT/perms_ref.txt) <(awk '{print $1,$2,$3,$4}' $OUT/perms_new.txt) | awk '$2!=$3' > $OUT/mode_diffs.txt
echo "mode differences: $(wc -l < $OUT/mode_diffs.txt) (see compare/mode_diffs.txt)"
singularity run $NEW claude-which
