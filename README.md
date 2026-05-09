# Income Opportunity Segmentation

Business-facing analytics project using the UCI Adult Census Income dataset to identify which demographic, education, and workforce signals are most associated with higher-income outcomes.

The original analysis was a class-style R Markdown model comparison. This version reframes it as a practical portfolio project: a reproducible pipeline, clear stakeholder narrative, model benchmarking, and decision-oriented recommendations for workforce development, nonprofit program design, and resource allocation.

## Business Question

If an organization wants to expand economic mobility, which population segments should receive the most attention, and which measurable factors best predict income opportunity?

## What This Project Shows

- Cleans and documents a public census-style dataset with missing value handling and feature engineering.
- Converts raw categorical fields into analysis-ready features.
- Benchmarks interpretable and predictive models: logistic regression, LASSO, and random forest.
- Evaluates models using ROC-AUC and accuracy rather than accuracy alone.
- Translates model findings into practical targeting insights for education, career support, and outreach strategy.

## Repository Structure

```text
.
├── R/
│   └── prepare_data.R
├── assets/
│   └── figures/
├── data/
│   └── raw/                 # downloaded locally, ignored by git
├── docs/
│   └── index.html           # rendered portfolio report
├── outputs/
│   └── tables/
├── scripts/
│   ├── download_data.R
│   └── run_analysis.R
├── report.Rmd
└── README.md
```

## Quick Start

```bash
Rscript scripts/download_data.R
Rscript scripts/run_analysis.R
Rscript -e "rmarkdown::render('report.Rmd', output_dir = 'docs')"
```

The rendered report is written to `docs/index.html`, which can also be published with GitHub Pages.

## Data Source

The project uses the public Adult Census Income dataset from the UCI Machine Learning Repository. Raw data is downloaded by script and excluded from git.

## Portfolio Highlights

- **Problem framing:** moves beyond “predict income” into economic opportunity segmentation.
- **Business relevance:** connects model outputs to program allocation, workforce readiness, and outreach strategy.
- **Reproducibility:** all data acquisition, cleaning, modeling, and report generation are scripted.
- **Interpretability:** prioritizes coefficient and feature-importance views that a non-technical stakeholder can understand.

## Limitations

This dataset is historical, observational, and contains sensitive demographic attributes. The project treats model outputs as decision-support signals, not as automated eligibility rules. Any real deployment would require fairness testing, policy review, and stakeholder validation.
