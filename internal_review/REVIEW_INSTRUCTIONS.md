# Review Instructions

These instructions define how to review OSP parent, DDI, and DDGI repositories and their generated qualification reports.

## 1. Reviewer Roles

1. The LLM reviewer performs systematic traceability, consistency, parameter, statistical, and report checks.
2. The human reviewer confirms scientific judgment, accepts or rejects findings, and owns final sign-off.
3. A successful render is not sufficient for approval.

## 2. Review Scope

Review the following as one linked package:

1. Parent model repository
2. DDI or DDGI repository
3. Qualification plan
4. Observed data inputs
5. Simulation mappings and outputs
6. Generated qualification report
7. CI or render logs, if available
8. Original publication and supplement files

## 2.1 Review Target Binding

Before a review starts, update `../external_review/repository_links.md` with one active review-target record for each repository in scope. The record binds the reviewed snapshot and report to one revision.

1. Identify the source repository and either the pull-request URL or branch.
2. Record the immutable commit SHA used for the snapshot. A local repository copy is valid only when it is at that commit.
3. Record the snapshot path relative to the repository root.
4. Record either the online report URL for that revision or the local report path relative to the repository root. A local report is valid only when rendered from the same snapshot and mapping revision.
5. Record the review mode as `Online` or `Local` and the verification date.
6. Do not compare a local snapshot with an online report from another branch, pull request, or commit.
7. Do not issue a review decision when the target record is incomplete or marked `Pending`.

### External review freeze rule

1. At the start of an external review, resolve each specified pull request to its current head commit SHA.
2. Review the snapshot at that SHA and the online Markdown or PDF report artifact linked to the same pull request head or commit.
3. Record the commit SHA, artifact URL, and retrieval date in `../external_review/repository_links.md` before issuing findings.
4. If the pull request advances or its online report artifact changes during review, stop and restart the affected review target from the new head commit.

## 2.2 Review Exceptions

1. An offline review can use the current local working tree without an immutable commit binding. Record the reviewed local paths and date. Do not treat this review as release approval.
2. The rendered Markdown report is sufficient for an offline review. A PDF and PDF-specific checks are not required.
3. Draft release-version placeholders are acceptable in an offline report. Apply the release-readiness placeholder gate only to a release review. Do not list these placeholders as blocking or non-blocking findings in an offline review.
4. For the Risperidone Markowitz 2002 study, use `n = 12`. This curated exception supersedes the `n = 11` value in the publication supplement for report and snapshot consistency.
5. When a study does not report CYP2D6 information and the evaluated simulation uses the model-default extensive-metabolizer setting, use `EM` in the clinical-study table. State in the table caption that EM is the model default. Do not present it as a reported study phenotype.
6. In the Risperidone report, Markowitz 2002 can be grouped with studies that contain CYP2D6 phenotype or activity-score characterization because the evaluated simulation uses the curated EM default. Do not interpret this grouping as evidence that the publication reported the phenotype.
7. Do not require observation counts, pooling descriptions, or weighting descriptions for generated GMFE tables. Verify the reported GMFE value against the machine-readable diagnostic output only.
8. For the Risperidone Bondolfi 2002 poor-metabolizer simulation, use `n = 2`. This curated exception supersedes the `n = 3` value in the publication supplement for report and snapshot consistency.
9. The 9-hydroxyrisperidone P-gp K<sub>m</sub> of 149.6 µmol/L is an accepted documented model value. Do not flag the 26.3 µmol/L value reported in the Rüdesheim 2022 publication and supplement.
10. In Risperidone simulation and figure identifiers, `md` means multiple dose and is an accepted regimen abbreviation.
11. For the Atomoxetine Todor 2016 evaluated simulations, use `n = 18 (EM)` and `n = 2 (PM)`. Treat these simulation groups as authoritative for an offline report review. Do not flag the conflicting `n = 12` PM group in the older Rüdesheim 2022 model supplement.
12. For the Metoprolol Jin 2008 intermediate-metabolizer simulation, use `n = 5`. Treat this evaluated group as authoritative for an offline report review. Do not flag the conflicting `n = 15` group in the model supplement.
13. For the Metoprolol Damy 2004 normal-metabolizer simulation, use `n = 13`. Treat this evaluated group as authoritative for an offline report review. The model supplement reports `n = 15` for the complete study.
14. For Paroxetine unspecific hepatic clearance, retain the optimized snapshot value of 2.2538632474 1/min. The Rüdesheim 2022 supplement reports 1.37 1/min. Treat the snapshot value as authoritative for the offline report review.
15. Markdown line-ending style, CRLF or LF, is not a review finding and does not affect offline or release review decisions.
16. For the Clomiphene Mikkelson 1986 evaluated profile, use `n = 23`. Treat this evaluated profile as authoritative for the offline report review. Do not flag the publication's `n = 24` randomized-volunteer count.
17. In every parameter table, report one pK<sub>a</sub> value per row. State `pK<sub>a</sub>,acid` or `pK<sub>a</sub>,base` in the Parameter column and give the source for that specific value in the same row. Do not combine pK<sub>a</sub> values or use footnote markers to identify acid/base type.
18. Figure caption size and legend size are not review findings. Continue to flag missing, clipped, overlapping, or unreadable content.
19. The acceptability of residual patterns is a human scientific judgment. The LLM reviewer can verify the residual definition, calculation, data mapping, and report claims, but must not classify apparent overprediction or underprediction as a review issue when these elements are correct.

## 3. Primary Review Questions

1. Do the report claims match the repository inputs?
2. Are observed data, simulated outputs, and ratios traceable to source files?
3. Are DDI, DDGI, and parent-model assumptions scientifically defensible?
4. Are statistical summaries and plots correct, reproducible, and not misleading?
5. Are report sections stale after data, model, or mapping changes?
6. Are failures, warnings, deviations, and missing evidence clearly disclosed?

## 4. Required Technical Checks

1. Confirm that observed ratios come from curated observed-data files.
2. Confirm that predicted ratios are computed from simulation outputs and are not copied from observed tables.
3. Check that observed-data names, curve names, `ObservedData`, mappings, and report references are consistent.
4. Verify that report prose, tables, and plots describe the same dataset and assumptions.
5. Check units, dose definitions, analyte names, parent/metabolite naming, and inhibitor/perpetrator/victim roles.
6. Check whether statistical comparisons use the correct denominator, grouping, stratification, and uncertainty description.
7. Check that all deviations from source publications are documented and scientifically justified.
8. For every numerical performance statistic intentionally cited in the narrative, compare the reported value and label with its stated source. For publication-derived statistics, verify the publication or supplement. For render-derived statistics, verify the generated table or machine-readable diagnostic output from the same render. Static review must not require authors to discuss generated or calculated report results.

## 4.1 Rendered Report Content Gates

1. **Figure traceability.** Every figure and table must have a unique identifier and a stable simulation or scenario identifier. A reader must be able to locate the underlying mapped simulation without relying on a filename alone. Do not flag the reporting engine's repeated captions for paired predicted-versus-observed and residual-versus-time GOF figures when the figure identifiers are unique and the plot order or section identifies the plot type.
2. **Internal consistency.** Narrative values, tables, figures, and machine-readable diagnostics must agree on value, unit, ratio direction, denominator, and scenario. Treat any inconsistency as a review finding.
3. **Evidence-bounded conclusions.** Conclusions must be limited to the evaluated conditions, including analyte, route, dose, population, phenotype or activity-score group, and DDI or DDGI scenario. Do not extend clinical, dosing, or genotype claims beyond the represented evidence.
4. **Release readiness.** The rendered report must contain no draft metadata, placeholders, TODOs, internal build notes, stale dates, unresolved links, or unsupported claims.
5. **Applicable scope.** Classify the model before applying completeness checks. Require formulation, metabolite, transporter, inhibition or induction, DDI or DDGI, population, pediatric, genotype, activity-score, or tissue sections only when supported by the snapshot, evaluation plan, or evaluated scenarios.
6. **Minimal content.** Require identity and reproducibility metadata, purpose and evaluated scope, material evidence inputs and assumptions, evaluation design, final input parameters, diagnostics, mapped concentration-time profiles, an evidence-bounded conclusion, and resolvable references.
7. **Report-specific evidence.** Flag boilerplate conclusions and repeated narrative descriptions of simulation settings or parameter values. Prefer generated tables, figure captions, and linked artifacts for complete parameter and simulation detail. Do not require static authored text to interpret generated or calculated diagnostic results.
8. **Limitations.** Require disclosure of material limitations and known deviations. These may be stated within the conclusion rather than in a standalone limitations section.

## 4.2 Automated Review Checks

1. Validate observed-data files for parseable numeric values, non-negative concentrations, non-negative times, duplicate time points, time ordering, units, and available sample-size metadata. A literal `NaN` is permitted only in an auxiliary uncertainty column when it is the documented snapshot representation of an unavailable value. It is not permitted in time or concentration data, and missing uncertainty must not be imputed.
2. Require every observed-data file to be mapped exactly once or explicitly excluded with a documented rationale.
3. Do not include GMFE or other generated performance statistics in authored report narrative. Retain these statistics only in generated tables or plots.
4. Require exactly one mapping plot for every mapped simulation. Flag missing plots, duplicate plots, and plots that reference a simulation absent from the mapping.
5. Check rendered `report.md` time-profile image references against mapped simulations. Flag missing image files, duplicate rendered plots, plots without a mapped simulation, and mapped simulations without a rendered plot.
6. When a rendered `report.pdf` is available, verify that its time-profile caption count equals the mapped-simulation count. PDF captions are generic, so this count check does not establish simulation identity.
7. Verify that every stated study, profile, simulation, or dataset count equals the corresponding enumerated table and mapping records.
8. Verify bidirectional reference integrity. Every in-text citation must resolve to one reference-list entry, and every reference-list entry must be cited or explicitly labelled background-only. Citation author-year keys must match the bibliographic entry.
9. Validate all table-of-contents, cross-section, citation, figure, and internal Markdown links. Require unique, consistent anchor identifiers and a valid target for every link.
10. Require consistent scientific notation, unit spacing, compound and metabolite names, and defined abbreviations. Treat these as automated lint findings unless they change scientific interpretation.
11. Spell-check human-readable snapshot fields. Check `Name`, `Description`, `Title`, `Caption`, `Label`, and `Comment` with the shared OSP wordlists. Exclude identifiers, paths, URLs, units, and numerical values. Do not treat a technical spelling as an error without checking the compound-specific and global wordlists.
12. Audit journal references for missing or invalid DOIs. Verify every existing and proposed DOI against the publication, supplement, publisher record, Crossref, or PubMed. Resolve the DOI and confirm an exact match of the title, authors, journal, year, volume, and pages before retaining or adding it. Format a verified DOI as `https://doi.org/...`. Do not infer or construct a DOI. Leave the DOI absent when the evidence is ambiguous.
13. Flag snapshot `ValueOrigin` descriptions that expose dated parameter-identification run history, for example `Value updated from 'Parameter Identification 6' on 2020-09-11 14:49`. Require `Source` and `Method` to remain `ParameterIdentification` and use the concise report-facing description `Optimized`.

## 4.3 Local Render Required Checks

The following checks require a local render of the repository and access to raw simulation outputs, not just the final PDF and online repo files.

1. Compare the current snapshot with the reviewed baseline. Require a source citation and a documented rationale for every changed parameter, output selection, observed-data mapping, or simulation label, except a parameter explicitly classified as optimized. For an optimized parameter, confirm the `ParameterIdentification` classification only.
2. Validate simulation outputs for finite, non-negative concentrations, expected analytes, monotonic time grids, and explicit simulation completion. Do not accept partial or failed outputs as qualification evidence.
3. The review pipeline must record a cryptographic hash for each local manuscript and supplement used as a parameter source. Do not add these review records to qualification reports.
4. Perform a granular comparison of in-scope parameters before approval. The scope is limited to drug-dependent parameters, formulation parameters, and parameters of active metabolism or transport pathways. Preserve every active in-scope profile-specific override. Do not treat a parameter class as reviewed when only one relevant analyte, metabolite, phenotype, activity-score, formulation, or population-specific value was checked.

## 4.4 Local Review Pipeline Records

Store generated review records only in the ignored `Evaluation/review/` folder of each model repository:

1. `source-hashes.csv` records the SHA-256 identity of locally available source files.
2. `table-to-snapshot-comparison.csv` compares each reviewed source-table row with its snapshot path and value.
3. `snapshot-residuals.csv` lists non-default active snapshot values that are neither source-table mapped nor explicitly classified.
4. `snapshot-residual-classifications.csv` records approved inactive reference values.
5. `parameter-review.md` contains grouped local issue drafts when the review instructions do not permit GitHub posting.
6. `tmp/review-source-text/` contains page-marked local text extracts used to locate manuscript and supplement evidence.
7. `rendered-plot-check.md` records mapping, Markdown, and available-PDF plot checks.
8. `snapshot-spelling.md` records the extracted human-readable snapshot fields checked by the shared spell checker.

Generate or refresh these records with `internal_review/tools/run-review-pipeline.ps1`. They are review evidence and must not be copied into report inputs or artifacts.

## 5. Publication and Supplement Parameter Checks

For every parent, DDI, or DDGI repository, complete a granular comparison of in-scope parameters before approval:

1. Identify the original model publication and all supplement files used as sources.
2. Create one comparison row for every in-scope value in the reviewed snapshot. Include drug-specific physicochemical, binding, partitioning, permeability, clearance, and kinetic parameters, formulation and release or dissolution parameters, and active enzyme or transporter pathway parameters, including kinetics, inhibition, induction, and phenotype- or activity-score-specific scaling.
3. Exclude generic system physiology, system-level expression or ontogeny profiles, unrelated expression profiles, and default platform parameters. Include an expression or ontogeny value only when the manuscript or supplement explicitly presents it as a drug-specific pathway modification.
4. Preserve the full model context for each row. Include the compound, formulation, process or pathway, enzyme or transporter, parent or metabolite, phenotype or activity-score group, population, and profile category where applicable.
5. Extract corresponding values from the manuscript and supplement parameter tables. For each non-optimized row, compare the repository value against the source value after an explicit, reproducible unit conversion where needed. Optimized parameters do not require a source comparison, fit record, or derivation.
6. Compare the reviewed snapshot with the reviewed baseline. Every changed non-optimized in-scope parameter, output selection, observed-data mapping, or simulation label must link to a manuscript or supplement location, a repository revision note, or another documented scientific rationale. An optimized parameter requires only the `ParameterIdentification` classification.
7. Mark each parameter as one of:
   1. Exact match
   2. Unit-converted match
   3. Optimized
   4. Intentional deviation with documented rationale
   5. Unexplained mismatch
   6. Missing from repository
   7. Present in repository but not traceable to publication or supplement
8. For every changed, deviating, missing, or untraceable non-optimized parameter, cite the manuscript or supplement table, page, figure, or section and the exact repository file path, parameter path, and baseline comparison. State whether the evidence documents the deviation.
9. Treat unexplained mismatches in DDI-sensitive or DDGI-sensitive parameters as potentially blocking. These include enzyme or transporter kinetics, expression or ontogeny, intrinsic clearance, inhibition or induction constants, binding, formulation, and phenotype-specific scaling.
10. Do not close the parameter review with a generic statement such as "parameters checked". The comparison table must make every unresolved or undocumented in-scope value auditable.
11. For every reported pathway parameter, require the compound or metabolite, process, enzyme or transporter, phenotype or activity score where applicable, value, unit, and source. Flag a parameter assigned to the wrong entity, duplicate alternatives without an identified selected value, or conflicting source attribution.

## 5.1 Study Identity Consistency

For every report table, mapped simulation, figure caption, and relevant filename, require consistent study identity:

1. Publication and year
2. Route, dose, regimen, and formulation
3. Population and phenotype or activity-score group
4. Model-building or verification classification

Resolve any discrepancy against the cited source and the reviewed mapping before approval.

For compound reports, require one harmonized clinical-study table that lists every evaluated arm or profile and annotates model-building versus verification use. When supported by the source, include dose and schedule, population, age, weight, sex, subject count, formulation, fasted or fed state, and CYP2D6 group. Use `NR` for information that is not reported. Confirm that model-building rows map to section 331 and verification rows map to section 332. The table annotation and section assignment are complementary and must agree.

Use this table structure for parameter checks:

| Parameter | Source value | Repo value | Unit | Source location | Repo location | Status | Comment |
| --- | --- | --- | --- | --- | --- | --- | --- |

For each unresolved row, the comment must state its issue route: `Local review record`, `GitHub issue`, or `No issue required`. Use `No issue required` for an exact or unit-converted match, an optimized parameter, or an intentional deviation with a sufficient documented rationale.

## 6. Required Review Output

The reviewer must produce:

1. Decision: `Pass`, `Pass with minor issues`, `Major revision`, or `Fail`
2. Blocking issues
3. Non-blocking issues
4. Scientific concerns
5. Statistical concerns
6. Parameter issues
7. Traceability gaps
8. Suggested fixes
9. Human reviewer questions
10. Issue route for every unexplained, undocumented, missing, or untraceable parameter

Each finding must include enough evidence to reproduce the concern.

## 7. Human Sign-Off

Before final approval, each LLM-identified finding must be marked as:

1. Accepted and fixed
2. Accepted and documented
3. Rejected with reason
4. Out of scope

Human sign-off is required before the reviewed repository and report are considered approved.

## 8. GitHub Issue Grouping

Route identified issues according to the active review instructions:

1. When GitHub posting is prohibited or has not been approved, write grouped issue drafts to `Evaluation/review/parameter-issues.md` or the applicable local review record. Do not post them.
2. When the active workflow permits GitHub posting and a human has confirmed the grouped issue, post it in the respective repository.
3. A changed or diverging parameter without documented scientific rationale must be recorded through one of these routes. It must not be left only as an informal review note.

Do not create one GitHub issue per finding unless the finding is independently blocking.

Use these issue classes:

1. Parameter issues
2. Naming inconsistencies
3. Observed data issues
4. Simulation mapping issues
5. Report prose, table, or plot inconsistencies
6. Statistical or scientific concerns
7. Missing traceability or source evidence
8. Render or CI issues

## 9. Repository Assignment

Assign issues to the repository where the fix should start:

1. Parent-model issues go to the parent repository.
2. DDI-specific issues go to the DDI repository.
3. DDGI-specific issues go to the DDGI repository.
4. Report-generation or workflow issues go to the report-generation repository.
5. Cross-repository issues go to the primary owner repository and should link related repositories or issues.

## 10. GitHub Issue Format

Use this format for each grouped issue:

```markdown
## Summary

## Evidence

## Expected fix

## Review status

LLM-identified / Human-confirmed / Fixed / Rejected
```

Use this title format:

```text
[Review] <issue class>: <short affected area>
```

Example titles:

1. `[Review] Parameter issues: CYP2D6 activity-score kcat values`
2. `[Review] Naming inconsistencies: observed data curve names`
3. `[Review] Report inconsistency: DGI ratio prose does not match table`
4. `[Review] Traceability: parameter not linked to publication supplement`

## 11. Automation Rule

The LLM reviewer may draft and group local or GitHub issues. Automated GitHub posting is only allowed when the workflow explicitly permits it. Otherwise, a human must confirm each grouped issue before it is posted. When GitHub posting is not permitted, retain the grouped issue draft locally.

## 12. Local Review Execution Record, 2026-07-27

The eight-compound local review used this sequence:

1. Bind each local snapshot, evaluation plan, mapping, and report to a commit or mark the target `Pending`.
2. Refresh source hashes, source-table comparisons, snapshot residuals, plot checks, and cross-repository expression-profile checks.
3. Validate all observed-data files and existing simulation-result files for mapping coverage, numeric validity, non-negativity, time order, and finite outputs.
4. Compare report claims with current inputs, generated tables, plots, references, logs, and local literature evidence.
5. Apply release-readiness, limitation, parameter-traceability, study-identity, figure-traceability, and statistical-interpretation gates.
6. Store current findings and issue routes in a dated file under `internal_review/outputs/`.
7. Require a human decision for every finding before approval.

### Local correction round

The follow-up correction used only local files. It did not compare a local repository with a remote report artifact.

1. Read Atomoxetine competitive-inhibition values from Table S11 of the local CYP2D6 DDGI supplement.
2. Add the CYP2D6 K<sub>i</sub> of 3.60 µmol/L and CYP3A4 K<sub>i</sub> of 34.00 µmol/L to the source mapping. Confirm exact snapshot matches and publication provenance.
3. Derive each time-profile caption from its simulation identifier. Use the harmonized format `Study year: scenario`, as in the local CYP2D6 qualification plan.
4. Inspect Unicode warnings and literal `<U+....>` tokens in local reports and logs. Distinguish render-encoding defects from numerical model defects.
5. Trace Desipramine GOF configuration, generated images, report links, report timestamps, and current plan timestamps. Do not treat a narrative GMFE value as wrong only because its table was omitted.
6. Reconcile Paroxetine study identity against the local publication text, supplement table, clinical-data table, reference list, snapshot, and evaluation plan.
7. Assign the n = 12 activity-score 1.25 Paroxetine study to Yasui-Furukori 2006. Retain Yasui-Furukori 2007 for the n = 13 study.
8. Refresh the local parameter and cross-repository review records. Skip the unavailable spelling service explicitly.
9. Do not rerender a report unless the user requests a render.
10. Add a distinct limitation subsection to each compound report. Base the text on the applicable publication, supplement, and the scenarios that the report evaluates.
11. Distinguish model capability from report qualification. A compound report does not qualify an interaction network, a victim model, a dose recommendation, or an untested population unless it presents the applicable evidence.
12. For Windows rendering, clear inherited `LC_ALL`, `LC_CTYPE`, and `LANG` values. Set `LC_CTYPE` to `.UTF-8` when R is not already using UTF-8. Stop the workflow if `l10n_info()[["UTF-8"]]` remains false.
13. After rendering, search the report and log for literal `<U+....>` tokens and compare names, units, and analytes with the UTF-8 source.

### Atomoxetine report correction round

1. Use local repository publications and supplements for scientific content. Do not compare the local repository with an online Atomoxetine report artifact.
2. Use the Tizanidine and Itraconazole evaluation reports only as structural templates.
3. Revise the Section 2.2.1 parameter table. Remove `Atomoxetine` from parameter names, replace generic descriptions with scientific descriptions, and add a descriptive table caption.
4. Replace the separate model-building and verification study tables with one harmonized table that contains all 14 evaluated study arms. Make every demographic and study-design field traceable to the local publication, supplement, evaluation plan, or simulation files. Use `NR` when information is not reported. Do not infer missing values.
5. Add Section 2.3.4, `DDI Parameters`. Document competitive CYP2D6 inhibition with a K<sub>i</sub> of 3.60 µmol/L and competitive CYP3A4 inhibition with a K<sub>i</sub> of 34.00 µmol/L. State that the compound evaluation report does not independently qualify perpetrator predictions.
6. Truncate Results and Discussion after the introductory numbered list that follows `The next sections show:`. Remove the subsequent manually written metrics and interpretation.
7. Remove the `Rüdesheim et al. 2022, main article Table 2` suffix from the four applicable snapshot value-origin descriptions. Do not change parameter values or other provenance fields.
8. Expand the conclusion. Limit each claim to the formulations, regimens, populations, CYP2D6 groups, and model applications supported by the report evidence.
9. Audit and complete the reference section according to Section 4.2. Use the following verified DOIs:
   1. Belle 2002: `10.1177/009127002762491307`
   2. Byeon 2015: `10.1007/s12272-015-0646-z`
   3. Cui 2007: `10.1111/j.1365-2125.2007.02912.x`
   4. Kim 2018: `10.1038/s41598-018-30841-8`
   5. Nakano 2016: `10.1007/s40261-016-0430-y`
   6. Sauer 2003: `10.1124/dmd.31.1.98`
   7. Todor 2016: `10.18433/J3H03R`
   8. Ring 2002: `10.1124/dmd.30.3.319`
   9. Kuepfer 2016: `10.1002/psp4.12134`
   10. Willmann 2007: `10.1007/s10928-007-9059-5`
   11. Zhong 2013: `10.2174/15680266113139990034`
   12. Sauer 2004: `10.1124/jpet.103.058727`
   13. Rüdesheim et al. 2025: `10.1002/cpt.3604`
10. Format each DOI in the report reference list as a link with the form `https://doi.org/...`.
11. Preserve UTF-8 encoding and UNIX line endings in all edited files.
