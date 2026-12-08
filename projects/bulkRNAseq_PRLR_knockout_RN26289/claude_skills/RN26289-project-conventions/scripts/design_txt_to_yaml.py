#!/usr/bin/env python3
"""design_txt_to_yaml.py - convert the legacy BABS design table (base.data.txt) into the project design
yaml plus a sample sheet (skill RN26289-project-conventions).

    python design_txt_to_yaml.py <base.data.txt> <project_id> [outdir]

Input columns: sample.id, original.sample.name, sample.name, f_<factor>, LRT_<factor>, comp_<n>.
Contrast columns hold "1_<group>" for the numerator samples and "2_<group>" for the reference samples; empty
means the sample is not part of that contrast. Values that cannot be derived from the table are written as ASK.
"""
import csv
import sys
from collections import Counter, defaultdict
from pathlib import Path


def read_design(path):
    with open(path, newline="", encoding="utf-8-sig") as fh:
        rows = [{k: (v or "").strip() for k, v in r.items()} for r in csv.DictReader(fh, delimiter="\t")]
    if not rows:
        raise SystemExit("no rows in %s" % path)
    return rows


def contrasts(rows, factor_cols):
    """-> [{name, numerator, reference, n_numerator, n_reference, numerator_groups, reference_groups}]"""
    out = []
    for col in [c for c in rows[0] if c.startswith("comp_")]:
        sides = defaultdict(list)
        for r in rows:
            if r[col]:
                sides[r[col]].append(r)
        num = sorted(k for k in sides if k.startswith("1_"))
        ref = sorted(k for k in sides if k.startswith("2_"))
        if len(num) != 1 or len(ref) != 1:
            print("WARNING: %s does not have exactly one 1_ and one 2_ group: %s" % (col, sorted(sides)))
            continue
        def groups(label):
            c = Counter(tuple(r[f] for f in factor_cols) for r in sides[label])
            return ["+".join(k) + " (n=%d)" % v for k, v in sorted(c.items())]
        out.append({"name": col,
                    "numerator": num[0], "reference": ref[0],
                    "n_numerator": len(sides[num[0]]), "n_reference": len(sides[ref[0]]),
                    "numerator_groups": groups(num[0]), "reference_groups": groups(ref[0])})
    return out


def yaml_block(items, indent):
    pad = " " * indent
    return "\n".join(pad + "- " + str(i) for i in items)


def main():
    if len(sys.argv) < 3:
        raise SystemExit(__doc__)
    src, project_id = Path(sys.argv[1]), sys.argv[2]
    outdir = Path(sys.argv[3]) if len(sys.argv) > 3 else Path.cwd()
    outdir.mkdir(parents=True, exist_ok=True)

    rows = read_design(src)
    cols = list(rows[0])
    f_cols = [c for c in cols if c.startswith("f_")]
    lrt_cols = [c for c in cols if c.startswith("LRT_")]
    comp_cols = [c for c in cols if c.startswith("comp_")]
    cons = contrasts(rows, f_cols)

    lines = []
    lines.append("# %s.design.yaml - bulk RNA-seq analysis design (skill %s-project-conventions)" % (project_id, project_id))
    lines.append("# Generated from %s by design_txt_to_yaml.py; maintained by hand afterwards." % src.name)
    lines.append('# Fill in what is known; ask the analyst for anything still marked "ASK".')
    lines.append("")
    lines.append("project:")
    lines.append("  project_id: %s" % project_id)
    lines.append("  project_name: ASK")
    lines.append("  lab: ASK")
    lines.append("  scientist: ASK")
    lines.append("  analyst: ASK                       # Computational Biology author(s)")
    lines.append("  lims_id: %s" % project_id)
    lines.append("  experiment_type: bulk_rna_seq")
    lines.append("  species: ASK                       # expected mus_musculus")
    lines.append("  genome_build: ASK")
    lines.append("  ensembl_release: ASK")
    lines.append("")
    lines.append("documentation:")
    lines.append("  title: ASK")
    lines.append("  subtitle: ASK")
    lines.append("  abstract: ASK")
    lines.append("")
    lines.append("data:")
    lines.append("  design_table: %s" % src)
    lines.append("  fastq_dir: ASK                     # ASF delivery / nf-core input")
    lines.append("  pipeline_run: ASK                  # nf-core/rnaseq run directory + version")
    lines.append("  counts_raw: data/counts/%s.counts.raw.tsv" % project_id)
    lines.append("  counts_norm: data/counts/%s.counts.tpm.tsv" % project_id)
    lines.append("  samples_sheet: %s.samples.csv" % project_id)
    lines.append("")
    lines.append("design:")
    lines.append("  n_samples: %d" % len(rows))
    lines.append("  sample_key: sample.id")
    lines.append("  sample_label: sample.name")
    lines.append("  factors:")
    for c in f_cols:
        counts = Counter(r[c] for r in rows)
        lvls = ", ".join("%s (n=%d)" % (k, v) for k, v in sorted(counts.items()))
        lines.append("    - {column: %s, name: %s, levels: \"%s\"}" % (c, c[2:], lvls))
    lines.append("  lrt_models:")
    for c in lrt_cols:
        lines.append("    - {column: %s, factor: %s}" % (c, c[4:]))
    lines.append("  contrasts:                         # positive log2FC = higher in the 1_ (numerator) group")
    for con in cons:
        lines.append("    - column: %s" % con["name"])
        lines.append("      numerator: %s" % con["numerator"])
        lines.append("      reference: %s" % con["reference"])
        lines.append("      n_numerator: %d" % con["n_numerator"])
        lines.append("      n_reference: %d" % con["n_reference"])
        lines.append("      numerator_groups: [%s]" % ", ".join('"%s"' % g for g in con["numerator_groups"]))
        lines.append("      reference_groups: [%s]" % ", ".join('"%s"' % g for g in con["reference_groups"]))
        lines.append("      question: ASK")
    lines.append("")
    lines.append("analysis:")
    lines.append("  de_engine: ASK                     # proposed: DESeq2 (Wald per contrast, LRT per lrt_model)")
    lines.append("  model: ASK                         # e.g. ~ Genotype + Treatment")
    lines.append("  covariates: []")
    lines.append("  min_count: 10                      # gene kept if >= min_count in >= min_samples libraries")
    lines.append("  min_samples: 3")
    lines.append("  padj_cutoff: 0.05")
    lines.append("  lfc_highlight: 1                   # |log2FC| used for highlighting in figures only")
    lines.append("  shrink_lfc: true")
    lines.append("")
    lines.append("reporting:")
    lines.append("  colour_sheet: scripts/%s/design/sample.name.and.group.colors.csv" % project_id)
    lines.append("  dge_dir: workdir/<book>/dge")
    lines.append("  gene_table: workdir/<book>/%s.gene.table.tsv" % project_id)
    lines.append("  biologic_project_id: ASK           # only if a bioLOGIC site / viewer is wanted")
    lines.append("")

    design_path = outdir / ("%s.design.yaml" % project_id)
    design_path.write_text("\n".join(lines))

    sheet_cols = ["sampleName", "sampleID", "originalSampleName"] + f_cols + lrt_cols + comp_cols
    sheet_path = outdir / ("%s.samples.csv" % project_id)
    with open(sheet_path, "w", newline="") as fh:
        w = csv.writer(fh)
        w.writerow(sheet_cols)
        for r in rows:
            w.writerow([r["sample.name"], r["sample.id"], r["original.sample.name"]]
                       + [r[c] for c in f_cols + lrt_cols + comp_cols])

    print("written %s (%d contrasts)" % (design_path, len(cons)))
    print("written %s (%d samples)" % (sheet_path, len(rows)))


if __name__ == "__main__":
    main()
