# Repository sources

## Active review-target mappings

The parent-model table below is a source catalogue. Before reviewing a repository, add or update its binding record here. A review assesses only the snapshot and report bound by the same immutable revision.

| Repository | PR or branch | Commit SHA | Snapshot path, relative to repository | Report artifact URL or local path, relative to repository | Mode | Verified date |
| --- | --- | --- | --- | --- | --- | --- |
| Atomoxetine-Model | [evaluation](https://github.com/SRuedesh/Atomoxetine-Model/tree/evaluation) | `65b7a3e5dcbb03524d9b0dd98ce8821e1643c4c0` | `Atomoxetine-model.json` | [Markdown](https://github.com/SRuedesh/Create-Qualification-Reports/blob/SRuedeshAtomoxetine-Model-16/Atomoxetine/Atomoxetine_evaluation_report.md) · [PDF](https://github.com/SRuedesh/Create-Qualification-Reports/blob/SRuedeshAtomoxetine-Model-16/Atomoxetine/Atomoxetine_evaluation_report.pdf) | Online | 2026-07-21 |
| Risperidone-Model | [evaluation](https://github.com/SRuedesh/Risperidone-Model/tree/evaluation) | `fe986e62c88e834086cf70e2c29dbca4b7711a51` | `Risperidone-model.json` | [Markdown](https://github.com/SRuedesh/Create-Qualification-Reports/blob/SRuedeshRisperidone-Model-17/Risperidone/Risperidone_evaluation_report.md) · [PDF](https://github.com/SRuedesh/Create-Qualification-Reports/blob/SRuedeshRisperidone-Model-17/Risperidone/Risperidone_evaluation_report.pdf) | Online | 2026-07-21 |
| Desipramine-Model | [evaluation](https://github.com/SRuedesh/Desipramine-Model/tree/evaluation) | `44a857174b1745fa4926116c67b6a8bbc551da98` | `Desipramine-Model.json` | [Markdown](https://github.com/SRuedesh/Create-Qualification-Reports/blob/SRuedeshDesipramine-Model-18/Desipramine/Desipramine_evaluation_report.md) · [PDF](https://github.com/SRuedesh/Create-Qualification-Reports/blob/SRuedeshDesipramine-Model-18/Desipramine/Desipramine_evaluation_report.pdf) | Online | 2026-07-21 |
| Quinidine-Model | [evaluation](https://github.com/SRuedesh/Quinidine-Model/tree/evaluation) | `73db839fd671df15f13819cbab6f622cf5227a23` | `Quinidine-Model.json` | [Markdown](https://github.com/SRuedesh/Create-Qualification-Reports/blob/SRuedeshQuinidine-Model-19/Quinidine/Quinidine_evaluation_report.md) · [PDF](https://github.com/SRuedesh/Create-Qualification-Reports/blob/SRuedeshQuinidine-Model-19/Quinidine/Quinidine_evaluation_report.pdf) | Online | 2026-07-21 |
| Clomiphene-Model | [evaluation](https://github.com/SRuedesh/Clomiphene-Model/tree/evaluation) | `6f28df71f773a035ba6a4de481f5c70ec31c2b06` | `Clomiphene-Model.json` | [Markdown](https://github.com/SRuedesh/Create-Qualification-Reports/blob/SRuedeshClomiphene-Model-20/Clomiphene/Clomiphene_evaluation_report.md) · [PDF](https://github.com/SRuedesh/Create-Qualification-Reports/blob/SRuedeshClomiphene-Model-20/Clomiphene/Clomiphene_evaluation_report.pdf) | Online | 2026-07-21 |
| Ketoconazole-Model | [evaluation](https://github.com/SRuedesh/Ketoconazole-Model/tree/evaluation) | `4ccbe486af84a203a43266115f9f3e2d600534d4` | `Ketoconazole-Model.json` | [Markdown](https://github.com/SRuedesh/Create-Qualification-Reports/blob/SRuedeshKetoconazole-Model-21/Ketoconazole/Ketoconazole_evaluation_report.md) · [PDF](https://github.com/SRuedesh/Create-Qualification-Reports/blob/SRuedeshKetoconazole-Model-21/Ketoconazole/Ketoconazole_evaluation_report.pdf) | Online | 2026-07-21 |
| Paroxetine-Model | [main](https://github.com/SRuedesh/Paroxetine-Model/tree/main) | `f70e08cc2820b718535bb5b41179d515cfecef69` | `Paroxetine-Model.json` | [Markdown](https://github.com/SRuedesh/Create-Qualification-Reports/blob/SRuedeshParoxetine-Model-22/Paroxetine/Paroxetine_evaluation_report.md) · [PDF](https://github.com/SRuedesh/Create-Qualification-Reports/blob/SRuedeshParoxetine-Model-22/Paroxetine/Paroxetine_evaluation_report.pdf) | Online | 2026-07-21 |
| Metoprolol-Model | [evaluation2](https://github.com/SRuedesh/Metoprolol-Model/tree/evaluation2) | `a7197008c29959f9db57f029e5a3d5c0539a778c` | `Metoprolol-Model.json` | [Markdown](https://github.com/SRuedesh/Create-Qualification-Reports/blob/SRuedeshMetoprolol-Model-23/Metoprolol/Metoprolol_evaluation_report.md) · [PDF](https://github.com/SRuedesh/Create-Qualification-Reports/blob/SRuedeshMetoprolol-Model-23/Metoprolol/Metoprolol_evaluation_report.pdf) | Online | 2026-07-21 |

### Maintaining active mappings

1. Use a pull-request URL when one exists. Otherwise record the branch.
2. Resolve and record the commit SHA before reviewing. A local copy must be checked out at that SHA.
3. Use a report artifact from the same revision. If no matching online report exists, record the local rendered report and set mode to `Local`.
4. Replace the template row with one row per repository under review. Mark incomplete records as `Pending`; do not use them for a review decision.
5. Update the record whenever the snapshot, mapping, report, branch, or pull request changes.
6. For an external review, resolve the pull-request head commit and artifact URL at review start. Record the retrieval date. Restart the affected review if the pull request or online artifact changes.

## Parent models

| Repository | Source | Fork | Current branch | Literature (local) | Rendered artifacts |
| --- | --- | --- | --- | --- | --- |
| Atomoxetine-Model | https://github.com/Open-Systems-Pharmacology/Atomoxetine-Model | https://github.com/SRuedesh/Atomoxetine-Model | `evaluation` | [Primary manuscript](/C:/Users/sruedesh/work/tries/osp-qualification/literature/pharmaceutics-14-01734-v2.pdf) · [Primary supplement](/C:/Users/sruedesh/work/tries/osp-qualification/literature/pharmaceutics-1836000-supplementary.pdf) · [CYP2D6 manuscript](</C:/Users/sruedesh/work/tries/osp-qualification/literature/Rüdesheim et al. - 2025 - A Comprehensive CYP2D6 Drug-Drug-Gene Interaction Network for Application in Precision Dosing and Dr.pdf>) · [CYP2D6 supplement](/C:/Users/sruedesh/work/tries/osp-qualification/literature/cpt3604-sup-0001-supinfo.pdf) | [Markdown](https://github.com/SRuedesh/Create-Qualification-Reports/blob/SRuedeshAtomoxetine-Model-16/Atomoxetine/Atomoxetine_evaluation_report.md) · [PDF](https://github.com/SRuedesh/Create-Qualification-Reports/blob/SRuedeshAtomoxetine-Model-16/Atomoxetine/Atomoxetine_evaluation_report.pdf) |
| Clomiphene-Model | https://github.com/Open-Systems-Pharmacology/Clomiphene-Model | https://github.com/SRuedesh/Clomiphene-Model | `evaluation` | [Primary manuscript](/C:/Users/sruedesh/work/tries/osp-qualification/literature/pharmaceutics-14-02604-v4.pdf) · [Primary supplement](/C:/Users/sruedesh/work/tries/osp-qualification/literature/pharmaceutics-2020207-supplementary.pdf) · [CYP2D6 manuscript](</C:/Users/sruedesh/work/tries/osp-qualification/literature/Rüdesheim et al. - 2025 - A Comprehensive CYP2D6 Drug-Drug-Gene Interaction Network for Application in Precision Dosing and Dr.pdf>) · [CYP2D6 supplement](/C:/Users/sruedesh/work/tries/osp-qualification/literature/cpt3604-sup-0001-supinfo.pdf) | [Markdown](https://github.com/SRuedesh/Create-Qualification-Reports/blob/SRuedeshClomiphene-Model-20/Clomiphene/Clomiphene_evaluation_report.md) · [PDF](https://github.com/SRuedesh/Create-Qualification-Reports/blob/SRuedeshClomiphene-Model-20/Clomiphene/Clomiphene_evaluation_report.pdf) |
| Desipramine-Model | https://github.com/Open-Systems-Pharmacology/Desipramine-Model | https://github.com/SRuedesh/Desipramine-Model | `evaluation` | [CYP2D6 manuscript](</C:/Users/sruedesh/work/tries/osp-qualification/literature/Rüdesheim et al. - 2025 - A Comprehensive CYP2D6 Drug-Drug-Gene Interaction Network for Application in Precision Dosing and Dr.pdf>) · [CYP2D6 supplement](/C:/Users/sruedesh/work/tries/osp-qualification/literature/cpt3604-sup-0001-supinfo.pdf) | [Markdown](https://github.com/SRuedesh/Create-Qualification-Reports/blob/SRuedeshDesipramine-Model-18/Desipramine/Desipramine_evaluation_report.md) · [PDF](https://github.com/SRuedesh/Create-Qualification-Reports/blob/SRuedeshDesipramine-Model-18/Desipramine/Desipramine_evaluation_report.pdf) |
| Ketoconazole-Model | https://github.com/Open-Systems-Pharmacology/Ketoconazole-Model | https://github.com/SRuedesh/Ketoconazole-Model | `evaluation` | [Primary manuscript](/C:/Users/sruedesh/work/tries/osp-qualification/literature/pharmaceutics-15-00679-v2.pdf) · [Primary supplement](/C:/Users/sruedesh/work/tries/osp-qualification/literature/pharmaceutics-2148764-supplementary.pdf) · [CYP2D6 manuscript](</C:/Users/sruedesh/work/tries/osp-qualification/literature/Rüdesheim et al. - 2025 - A Comprehensive CYP2D6 Drug-Drug-Gene Interaction Network for Application in Precision Dosing and Dr.pdf>) · [CYP2D6 supplement](/C:/Users/sruedesh/work/tries/osp-qualification/literature/cpt3604-sup-0001-supinfo.pdf) | [Markdown](https://github.com/SRuedesh/Create-Qualification-Reports/blob/SRuedeshKetoconazole-Model-5/Ketoconazole/Ketoconazole_evaluation_report.md) · [PDF](https://github.com/SRuedesh/Create-Qualification-Reports/blob/SRuedeshKetoconazole-Model-5/Ketoconazole/Ketoconazole_evaluation_report.pdf) |
| Metoprolol-Model | https://github.com/Open-Systems-Pharmacology/Metoprolol-Model | https://github.com/SRuedesh/Metoprolol-Model | `evaluation2` | [Primary manuscript](/C:/Users/sruedesh/work/tries/osp-qualification/literature/pharmaceutics-12-01200-v5.pdf) · [Primary supplement](/C:/Users/sruedesh/work/tries/osp-qualification/literature/pharmaceutics-12-01200-s001.pdf) · [CYP2D6 manuscript](</C:/Users/sruedesh/work/tries/osp-qualification/literature/Rüdesheim et al. - 2025 - A Comprehensive CYP2D6 Drug-Drug-Gene Interaction Network for Application in Precision Dosing and Dr.pdf>) · [CYP2D6 supplement](/C:/Users/sruedesh/work/tries/osp-qualification/literature/cpt3604-sup-0001-supinfo.pdf) | — |
| Paroxetine-Model | https://github.com/Open-Systems-Pharmacology/Paroxetine-Model | https://github.com/SRuedesh/Paroxetine-Model | `main` | [Primary manuscript](/C:/Users/sruedesh/work/tries/osp-qualification/literature/pharmaceutics-14-01734-v2.pdf) · [Primary supplement](/C:/Users/sruedesh/work/tries/osp-qualification/literature/pharmaceutics-1836000-supplementary.pdf) · [CYP2D6 manuscript](</C:/Users/sruedesh/work/tries/osp-qualification/literature/Rüdesheim et al. - 2025 - A Comprehensive CYP2D6 Drug-Drug-Gene Interaction Network for Application in Precision Dosing and Dr.pdf>) · [CYP2D6 supplement](/C:/Users/sruedesh/work/tries/osp-qualification/literature/cpt3604-sup-0001-supinfo.pdf) | — |
| Quinidine-Model | https://github.com/Open-Systems-Pharmacology/Quinidine-Model | https://github.com/SRuedesh/Quinidine-Model | `evaluation` | [Primary manuscript](</C:/Users/sruedesh/work/tries/osp-qualification/literature/CPT Pharmacom Syst Pharma - 2023 - Feick - Physiologically‐based pharmacokinetic modeling of quinidine to establish a.pdf>) · [Primary supplement](/C:/Users/sruedesh/work/tries/osp-qualification/literature/psp412981-sup-0001-supinfo01.pdf) · [CYP2D6 manuscript](</C:/Users/sruedesh/work/tries/osp-qualification/literature/Rüdesheim et al. - 2025 - A Comprehensive CYP2D6 Drug-Drug-Gene Interaction Network for Application in Precision Dosing and Dr.pdf>) · [CYP2D6 supplement](/C:/Users/sruedesh/work/tries/osp-qualification/literature/cpt3604-sup-0001-supinfo.pdf) | [Markdown](https://github.com/SRuedesh/Create-Qualification-Reports/blob/SRuedeshQuinidine-Model-7/Quinidine/Quinidine_evaluation_report.md) · [PDF](https://github.com/SRuedesh/Create-Qualification-Reports/blob/SRuedeshQuinidine-Model-7/Quinidine/Quinidine_evaluation_report.pdf) |
| Risperidone-Model | https://github.com/Open-Systems-Pharmacology/Risperidone-Model | https://github.com/SRuedesh/Risperidone-Model | `evaluation` | [Primary manuscript](/C:/Users/sruedesh/work/tries/osp-qualification/literature/pharmaceutics-14-01734-v2.pdf) · [Primary supplement](/C:/Users/sruedesh/work/tries/osp-qualification/literature/pharmaceutics-1836000-supplementary.pdf) · [CYP2D6 manuscript](</C:/Users/sruedesh/work/tries/osp-qualification/literature/Rüdesheim et al. - 2025 - A Comprehensive CYP2D6 Drug-Drug-Gene Interaction Network for Application in Precision Dosing and Dr.pdf>) · [CYP2D6 supplement](/C:/Users/sruedesh/work/tries/osp-qualification/literature/cpt3604-sup-0001-supinfo.pdf) | [Markdown](https://github.com/SRuedesh/Create-Qualification-Reports/blob/SRuedeshRisperidone-Model-5/Risperidone/Risperidone_evaluation_report.md) · [PDF](https://github.com/SRuedesh/Create-Qualification-Reports/blob/SRuedeshRisperidone-Model-5/Risperidone/Risperidone_evaluation_report.pdf) |

## Qualification

| Repository | Source | Fork | Current branch |
| --- | --- | --- | --- |
| DDGI-CYP2D6 | https://github.com/Open-Systems-Pharmacology/DDGI-CYP2D6 | — | `qualification-cyp2d6-split` |

## DDI and DDGI scenarios

1. https://github.com/Open-Systems-Pharmacology/Atomoxetine-Desipramine-DDI
2. https://github.com/Open-Systems-Pharmacology/Atomoxetine-Midazolam-DDI
3. https://github.com/Open-Systems-Pharmacology/Carbamazepine-Quinidine-DDI
4. https://github.com/Open-Systems-Pharmacology/Cimetidine-Metoprolol-DDI
5. https://github.com/Open-Systems-Pharmacology/Cimetidine-Quinidine-DDI
6. https://github.com/Open-Systems-Pharmacology/Clarithromycin-Clomiphene-DDGI
7. https://github.com/Open-Systems-Pharmacology/Erythromycin-Quinidine-DDI
8. https://github.com/Open-Systems-Pharmacology/Fluvoxamine-Atomoxetine-DDI
9. https://github.com/Open-Systems-Pharmacology/Fluvoxamine-Quinidine-DDI
10. https://github.com/Open-Systems-Pharmacology/Itraconazole-Paroxetine-DDI
11. https://github.com/Open-Systems-Pharmacology/Itraconazole-Quinidine-DDI
12. https://github.com/Open-Systems-Pharmacology/Ketoconazole-Risperidone-DDI
13. https://github.com/Open-Systems-Pharmacology/Omeprazole-Quinidine-DDI
14. https://github.com/Open-Systems-Pharmacology/Paroxetine-Alprazolam-DDI
15. https://github.com/Open-Systems-Pharmacology/Paroxetine-Atomoxetine-DDGI
16. https://github.com/Open-Systems-Pharmacology/Paroxetine-Clomiphene-DDGI
17. https://github.com/Open-Systems-Pharmacology/Paroxetine-Desipramine-DDGI
18. https://github.com/Open-Systems-Pharmacology/Paroxetine-Dextromethorphan-DDGI
19. https://github.com/Open-Systems-Pharmacology/Paroxetine-Metoprolol-DDI
20. https://github.com/Open-Systems-Pharmacology/Quinidine-Desipramine-DDI
21. https://github.com/Open-Systems-Pharmacology/Quinidine-Dextromethorphan-DDI
22. https://github.com/Open-Systems-Pharmacology/Quinidine-Digoxin-DDI
23. https://github.com/Open-Systems-Pharmacology/Quinidine-Metoprolol-DDGI
24. https://github.com/Open-Systems-Pharmacology/Quinidine-Mexiletine-DDGI
25. https://github.com/Open-Systems-Pharmacology/Quinidine-Paroxetine-DDI
26. https://github.com/Open-Systems-Pharmacology/Rifampicin-Metoprolol-DDI
27. https://github.com/Open-Systems-Pharmacology/Rifampicin-Quinidine-DDI
28. https://github.com/Open-Systems-Pharmacology/Rifampicin-Risperidone-DDI
29. https://github.com/Open-Systems-Pharmacology/Verapamil-Quinidine-DDI
30. https://github.com/Open-Systems-Pharmacology/Verapamil-Risperidone-DDI
