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
8. For every numerical performance statistic cited in the narrative, compare the reported value and label with the generated table or machine-readable diagnostic output from the same render. Do not retain stale values from an earlier render.

## 4.1 Automated Review Checks

1. Reconcile each simulation and observed-data mapping against the intended study arm. Compare study identifier, dose, route, formulation, analyte, population, and CYP2D6 phenotype or activity-score group.
2. Validate observed-data files for parseable numeric values, non-negative concentrations, non-negative times, duplicate time points, time ordering, units, and available sample-size metadata. A literal `NaN` is permitted only in an auxiliary uncertainty column when it is the documented snapshot representation of an unavailable value. It is not permitted in time or concentration data, and missing uncertainty must not be imputed.
3. Require every observed-data file to be mapped exactly once or explicitly excluded with a documented rationale.
4. Compare every narrative GMFE, ratio, prediction-success rate, and other numerical performance statement with the generated table or machine-readable diagnostic output from the same render.

## 4.2 Local Render Required Checks

The following checks require a local render of the repository and access to raw simulation outputs, not just the final PDF and online repo files.

1. Compare the current snapshot with the reviewed baseline. Require a source citation and a documented rationale for every changed parameter, output selection, observed-data mapping, or simulation label, except a parameter explicitly classified as optimized. For an optimized parameter, confirm the `ParameterIdentification` classification only.
2. Validate simulation outputs for finite, non-negative concentrations, expected analytes, monotonic time grids, and explicit simulation completion. Do not accept partial or failed outputs as qualification evidence.
3. Reconcile study metadata across observed-data name, simulation, mapping, figure caption, and report text. Check route, formulation, dose regimen, analyte, population, CYP2D6 phenotype or activity score, sex, and fed state where applicable.
4. The review pipeline must record a cryptographic hash for each local manuscript and supplement used as a source. Its local provenance records must link every observed-data study and key parameter group to a stable source location, such as a table, figure, page, or section. Do not add these review records to qualification reports.
5. The review pipeline must produce a qualification-coverage summary that counts studies and stratifies them by analyte, route, formulation, dose regimen, population, and CYP2D6 phenotype or activity score. Flag strata with no qualifying observed data or simulations. Do not add this review summary to qualification reports.
6. Perform a granular comparison of in-scope parameters before approval. The scope is limited to drug-dependent parameters, formulation parameters, and parameters of active metabolism or transport pathways. Preserve every active in-scope profile-specific override. Do not treat a parameter class as reviewed when only one relevant analyte, metabolite, phenotype, activity-score, formulation, or population-specific value was checked.

## 4.3 Local Review Pipeline Records

Store generated review records only in the ignored `Evaluation/review/` folder of each model repository:

1. `source-hashes.csv` records the SHA-256 identity of locally available source files.
2. `observed-data-provenance.csv` is the reviewer-maintained source-location and study-metadata record.
3. `coverage.md` summarizes qualification coverage and lists unresolved provenance fields.
4. `snapshot-parameters.csv` inventories in-scope drug-dependent, formulation, and metabolism or transport pathway parameters outside observed-data records.
5. `parameter-comparison.csv` joins each in-scope parameter to a manually verified manuscript or supplement value, unit, stable source location, and comparison status.
6. `tmp/review-source-text/` contains page-marked local text extracts used to locate manuscript and supplement evidence.
7. `parameter-issues.md` contains grouped local issue drafts when the review instructions do not permit GitHub posting.

Generate or refresh these records with `reviews/run-review-pipeline.ps1`. They are review evidence and must not be copied into report inputs or artifacts.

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
