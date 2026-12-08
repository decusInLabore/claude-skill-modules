# RN26289-project-conventions

House rules / project skill for project RN26289 (bulk RNA-seq, Prlr knockout vs control, virgin and lactating mice).
Load at the start of every conversation in this project.

Content = project rules (plan first, confirm the plan with the analyst) + the bulk RNA-seq base approach for this
project (design file, contrasts `comp_1`..`comp_5`, naming, output paths) + the list of `general-` skill modules to
follow + the decisions still open. Rules: `SKILL.md`.

| file | purpose |
|---|---|
| `SKILL.md` | the rules |
| `scripts/design_txt_to_yaml.py` | converts `data/metadata/base.data.txt` into the design yaml + sample sheet |
| `templates/design.yaml.template` | design file layout (values to confirm are marked `ASK`) |
| `templates/samples.csv.template` | sample sheet layout |
| `templates/analysis_section.qmd.template` | skeleton of an analysis section |
| `examples/` | design yaml and sample sheet generated from the current `base.data.txt` |
