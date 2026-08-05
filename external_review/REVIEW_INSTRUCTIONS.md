# External Review Instructions for Compound and CYP2D6 Qualification Reports

## 1. Purpose

Use these instructions to review:

1. Eight compound evaluation reports that support the CYP2D6 qualification package.
2. The integrated CYP2D6 DDI, DGI, and DDGI qualification report.

Assess each report for:

1. Scientific rigor.
2. Internal consistency and traceability.
3. Parity with comparable OSP reports.
4. Correct statistical interpretation.
5. Clear, accurate, and consistent language.
6. Publication readiness.

A successful report render is not evidence of scientific validity. A qualified human owns the final decision.

External review is online only. Use the linked rendered artifact and the linked source or fork repository. Do not require a local checkout, local render, or local evidence package.

## 2. Review Status and Target

Treat the reports as draft qualification reports unless the review request identifies them as final release candidates.

For each report under review, record:

1. Report name.
2. Direct rendered-artifact URL.
3. Source or fork repository and branch, pull request, release, or commit when available.
4. Retrieval date.
5. Files that were not available.

Use these maturity rules:

1. A branch, pull request, release, or commit link is acceptable.
2. Do not require immutable commits or releases.
3. If the reviewed report or its linked source changes during review, identify the affected checks that must be repeated.

### 2.1 External review workflow

For each report:

1. Open the direct rendered-artifact link.
2. Record the report name, artifact URL, linked repository reference, and retrieval date.
3. Open the linked source or fork repository.
4. Perform the common checks in Section 5.
5. Perform the applicable report-specific checks in Section 8 or Section 9.
6. Check the publications or supplements only when they are needed to verify a stated claim, study fact, or source attribution.
7. Record each finding or incomplete check using Section 12.
8. Assign a provisional decision. Ask the human reviewer when the decision requires scientific judgment.

Do not start a review when the rendered-artifact link is unavailable. Record the target as unavailable and ask the requester for a working artifact link.

### 2.2 Evidence availability and changes

1. If an online file is unavailable, access-restricted, incomplete, or unreadable, record the file and the affected checks as not completed.
2. Do not infer the missing content from a local file, an earlier review, or another repository.
3. If the rendered artifact changes during review, repeat every check that depends on the changed content.
4. If a linked source or fork changes during review, repeat checks of the affected claim, table, figure, or mapping.
5. Ask the requester when the artifact link, repository reference, or intended review scope is ambiguous.

## 3. Evidence and Review Principles

Use this evidence order:

1. The reviewed rendered report and its generated tables and figures.
2. The linked online source or fork repository.
3. The linked online qualification plan, mappings, and observed-data inputs when available.
4. The cited publications and supplements when they are needed to verify study facts or source attribution.
5. Comparable released OSP reports for structure and presentation.

Apply these principles:

1. Verify a specific claim against its direct source.
2. Do not infer missing facts.
3. Use `NR` when a source does not report information.
4. Distinguish study-reported information from simulated or assumed information.
5. Distinguish a report defect from a limitation of the model or evidence.
6. Do not require content that is absent from comparable OSP qualification or PBPK model reports.
7. Do not require an exhaustive machine-generated comparison of parent and interaction snapshots in the report.
8. Do not require a complete parameter-difference manifest when comparable OSP reports do not contain one.
9. Require all known material deviations that the report discusses to be accurate, traceable, and clearly identified as final information or draft placeholders.

Use these terms consistently:

1. **Expected profile:** a concentration-time profile that the report identifies as part of its evaluated evidence.
2. **Material deviation:** a difference that changes a result, a scientific interpretation, a traceability statement, or the stated qualification scope.
3. **Appropriate comparable report:** a released OSP report with the same report type or a closely related model application.
4. **Human scientific judgment:** a decision about clinical relevance, biological plausibility, acceptance, or publication suitability that the evidence does not determine directly.

## 4. Review Against Other OSP Reports

Compare each report with appropriate released OSP qualification and PBPK model reports. Assess parity for:

1. Report purpose and scope.
2. Section order and depth.
3. Terminology and abbreviations.
4. Study documentation.
5. Parameter and clinical-study tables.
6. Qualification plots and diagnostic tables.
7. Concentration-time profiles.
8. Conclusions and limitations.
9. References and glossary.
10. Language, notation, and formatting.

Report material omissions and unjustified deviations. Do not require exact visual identity or content that is not relevant to the evaluated model.

## 5. Common Scientific and Statistical Checks

For all reports, confirm that:

1. The stated purpose agrees with the evaluated scenarios.
2. The report identifies the compounds, analytes, routes, doses, regimens, formulations, populations, and CYP2D6 groups that it evaluates.
3. Tables, figures, captions, narrative text, and conclusions describe the same evidence.
4. Ratio direction, numerator, denominator, units, and group definitions are consistent.
5. Observed results and predicted results are clearly distinguished.
6. A generated result is traceable to the applicable study, scenario, and model output.
7. Statistical summaries use the correct observations, grouping, stratification, and denominator.
8. Missing data and small groups are not treated as precise population evidence.
9. The report does not infer model validity from visual agreement alone.
10. Conclusions do not extend beyond the evidence in the report.

Do not require generated qualification values to be copied into static narrative text. Values such as GMFE, result counts, the percentage within Guest limits, and the percentage within two-fold limits should remain in generated figures and tables. This approach prevents stale duplicate values.

When the narrative contains a numerical result, verify it against the generated output from the same report version.

## 6. Parameter Statements

Review parameter text only when the report makes a specific parameter claim.

For each reported parameter, verify:

1. Parameter name and modeled process.
2. Compound or metabolite to which it applies.
3. Enzyme, transporter, formulation, phenotype, or activity-score context when applicable.
4. Value and unit.
5. Agreement with the cited executable snapshot.
6. Whether the value is in the parent model, the interaction project, or both.
7. Whether the statement is verified text or a draft placeholder.

Use the executable snapshot as the primary verification source. Do not require a manuscript or supplement comparison for every reported value. Use publications to verify source attribution or a claim that depends on the publication.

Require unresolved parameter placeholders to be completed or removed before final release. Treat the documented but unexplained fluvoxamine CYP2D6 K<sub>i</sub> values as draft placeholders, not as final scientific interpretations.

## 7. Study and Reference Consistency

Use one canonical study key throughout a report. Check consistency across:

1. DataID.
2. Author and publication year.
3. Compound and analyte.
4. Dose, route, regimen, and formulation.
5. Population and sample size.
6. CYP2D6 genotype, phenotype, or activity-score group.
7. Clinical-study table row.
8. Ratio table row.
9. Plot caption.
10. Bibliography entry.

Flag:

1. Incorrect publication years.
2. Misspelled author names.
3. Inconsistent `a` and `b` year suffixes.
4. Study keys that do not resolve to the bibliography.
5. Conflicts between clinical-study sections and generated qualification tables.
6. References that are not cited, unless they are identified as background sources.
7. Citations that do not resolve to one reference entry.

## 8. Review of the Eight Compound Reports

Review each compound report independently. Then compare all eight reports for parity.

### 8.1 Scope and model description

Confirm that each report:

1. States its purpose and intended model use.
2. Describes only the mechanisms, formulations, populations, and applications that are relevant to that compound.
3. Distinguishes model-building evidence from verification evidence.
4. Does not claim to qualify the full CYP2D6 interaction network.
5. Does not claim to qualify an untested victim model, perpetrator model, population, interaction, or dosing recommendation.

### 8.2 Clinical evidence

Confirm that each report contains a harmonized clinical-study table for all evaluated arms or profiles. Check, when the source supports the fields:

1. Study key.
2. Dose, route, regimen, and formulation.
3. Population, age, weight, sex, and sample size.
4. Fed or fasted state.
5. CYP2D6 genotype, phenotype, or activity score.
6. Model-building or verification assignment.

Confirm that table assignments agree with the corresponding report sections and figures. Require explicit assumptions when the publication does not contain enough information to reconstruct the simulated population.

### 8.3 Model performance

Confirm that:

1. Each evaluated simulation has the expected concentration-time profile.
2. The observed and simulated analytes match.
3. Dose, route, regimen, formulation, population, and CYP2D6 group match the mapped study.
4. Diagnostic plots and generated performance tables are present when the report refers to them or uses them to support a conclusion.
5. Residual definitions and calculations are correct when residual plots are present.
6. The report does not label apparent overprediction or underprediction as acceptable or unacceptable without a prespecified criterion and human scientific judgment.

### 8.4 Conclusions and limitations

Confirm that each conclusion:

1. States the evaluated scope.
2. Uses restrained claims.
3. Identifies material exclusions and limitations.
4. Refers to generated results without repeating values that can become stale.
5. Separates model capability from what the report has qualified.

### 8.5 Cross-report parity

After the individual reviews, compare the eight reports for:

1. Similar depth for similar scientific content.
2. Consistent section names and ordering.
3. Consistent clinical-study table fields.
4. Consistent parameter notation and units.
5. Consistent definitions of model building, verification, and qualification.
6. Consistent figure and table caption quality.
7. Consistent limitation and conclusion style.
8. Consistent reference and glossary format.

Do not force identical content when the compounds have different evidence or model structures.

## 9. Review of the CYP2D6 Qualification Report

### 9.1 DDI, DGI, and DDGI classification

Confirm that the report explains the relationship between:

1. A DDI comparison with and without a perpetrator at one fixed genotype, phenotype, or activity score.
2. A set of genotype-stratified DDI profiles.
3. A DDGI comparison of DDI magnitude across CYP2D6 groups.

Confirm that:

1. Individual profile terminology is scientifically defensible.
2. Section labels are consistent.
3. Studies are not double-counted without explanation.
4. Fixed-activity-score DDI results and DDGI ratios are traceable to each other.
5. The CYP2D6 comparison field is populated or explained when applicable.

### 9.2 Guest criterion and other acceptance limits

Review the implementation of the Guest et al. criterion. Confirm that the report:

1. States why `δ = 1.25` is used.
2. Explains its relation to the accepted 0.80-1.25 bioequivalence interval.
3. States whether the value was prespecified.
4. Applies the value consistently to DDI, DGI, and DDGI results when applicable.
5. Uses the same value in method text, figures, tables, and captions.
6. Distinguishes the Guest limit from a two-fold limit and from any other descriptive interval.

Do not interpret a result inside a limit as proof of universal predictive validity. Apply the criterion only to its defined endpoint and evaluated scenario.

### 9.3 DataID handling

Do not require every clinical dataset or reference group to have a DataID. Confirm that:

1. Available DataIDs are correct.
2. Missing DataIDs use one consistent representation.
3. A dash is clearly defined.
4. The report does not imply that a DataID exists when it does not.
5. Observed-data identifiers are not confused with generated ratio identifiers.
6. A reference group without a separate DataID remains traceable by study, regimen, analyte, and CYP2D6 group.

The DGI convention that a dash identifies a ratio reference group without a separate DataID is acceptable when the report defines it consistently.

### 9.4 Population and study interpretation

Review:

1. Poorly reported populations and `NR` entries.
2. The definition and use of `HV`.
3. Mixed-sex notation.
4. Small samples and groups with `N = 1`.
5. Assumed demographic characteristics.
6. Study-reported population compared with simulated population.
7. Genotype-to-activity-score mapping.
8. Phenotype assignment.

Require the report to state material assumptions when a publication does not contain enough information to reconstruct the simulated population. Require cautious interpretation of sparse groups.

### 9.5 Figures and captions

Confirm that every caption contains enough information to understand the figure without reliance on the image legend. Include, when applicable:

1. Study.
2. Compound and analyte.
3. DDI, DGI, or DDGI context.
4. CYP2D6 group or group comparison.
5. Treatment comparison.
6. Route or regimen.
7. Observation period when it is necessary for interpretation.

Flag missing, clipped, overlapping, or unreadable content. Do not treat font size alone as a finding when the content is readable.

### 9.6 CYP2D6 conclusion

Confirm that the conclusion:

1. Matches the qualification objective and prespecified decision framework.
2. Uses neutral language when no prespecified acceptance decision supports a stronger claim.
3. States the evaluated DDI, DGI, and DDGI scope.
4. States explicit exclusions and material limitations.
5. Links to the generated qualification sections.
6. Does not repeat generated numerical values.

When evidence does not support a qualification decision, prefer a descriptive claim such as: "The report characterizes predictive performance for the evaluated DDI, DGI, and DDGI scenarios."

## 10. Language and Editorial Review

Review all reports for:

1. Scientific terminology and PK notation.
2. Grammar and spelling.
3. Author names and publication years.
4. Compound, metabolite, and analyte capitalization.
5. Unit format and spacing.
6. Reference format.
7. Glossary definitions and capitalization.
8. Repetitive or ambiguous wording.
9. Broken internal links and unresolved references.
10. Draft placeholders, build notes, and stale metadata.

Apply these preferred forms:

1. Use C<sub>max</sub>, not `CMAX` or plain `Cmax`.
2. Use "comparisons" instead of "correlations" unless the report calculates a correlation statistic.
3. Use "DDI ratios", not "DDIs Ratio".
4. Use `α-hydroxymetoprolol` consistently.
5. Use consistent bibliography formatting.
6. Use lowercase glossary definitions unless capitalization is required.
7. Define `parent-model snapshot`, `interaction snapshot`, `released snapshot`, and `qualification input`.
8. Use a central snapshot or input table instead of repeated raw-link sentences.

Preserve author-name diacritics and scientific symbols.

## 11. Finding Classification

Classify findings as:

1. **Critical:** The defect invalidates or reverses a central result, breaks essential study or result identity, or creates a material safety or scientific interpretation risk.
2. **Major:** The defect prevents scientific approval or final release but does not invalidate the complete report.
3. **Minor:** The defect should be corrected but does not prevent scientific interpretation.
4. **Editorial:** The defect affects spelling, grammar, notation, formatting, or consistency without changing scientific meaning.
5. **Release readiness:** The item is acceptable in a draft but must be resolved before final publication.
6. **Question:** Scientific judgment or missing information requires an answer from the authors or a qualified reviewer.

Do not inflate severity. Explain the scientific or traceability consequence of each critical or major finding.

## 12. Required Review Output

When an external review is performed, provide one review record for each compound report and one record for the CYP2D6 report. Also provide one short cross-report parity summary for the eight compound reports. No prior review record is required to start an external review.

Save each record in `external_review/outputs/` using `YYYY-MM-DD_<report-name>_external-review.md`. Save the cross-report summary as `YYYY-MM-DD_cross-report-parity.md`.

Each record must contain:

1. Review target and maturity status.
2. Decision: `Pass`, `Pass with minor issues`, `Major revision`, or `Fail`.
3. Critical and major findings.
4. Minor and editorial findings.
5. Scientific concerns.
6. Statistical concerns.
7. Parameter issues limited to claims made in the report.
8. Traceability and release-readiness items.
9. Questions for the authors or human reviewer.
10. Checks that could not be completed.

For each finding, state:

1. Finding ID and severity.
2. Affected report, section, table, figure, study, or DataID.
3. Observed issue.
4. Evidence.
5. Scientific or editorial consequence.
6. Required correction or question.
7. Status, such as open, resolved, accepted, or rejected with reason.

Ask the human reviewer when:

1. A finding depends on clinical relevance, biological plausibility, or an acceptance decision.
2. A source conflict cannot be resolved from the linked evidence.
3. A missing artifact or source prevents a critical or major check.
4. The requested scope is unclear.

Do not post findings to GitHub unless the review request explicitly authorizes this action. Human sign-off is required before final approval.
