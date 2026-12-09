# Stat 5200 Final Project

## Did GDPR change which tracking providers publishers use?

Miller, Lukic, and Skiera (2026) find that websites targeting European audiences reduced their use of trackers relative to comparison websites after GDPR enforcement. I ask whether publishers added fewer providers, dropped more existing providers, or concentrated their tracking among a smaller set of firms.

Read the [final paper](report/final_project.pdf). To rebuild it, run `cd report/src && latexmk -pdf -outdir=.. final_project.tex` from the project root. The LaTeX manuscript is edited separately from the HTML.

See the [paper sketch](output/paper_sketch.html) for the three main questions and an appendix of estimates. The [working notebook](output/final_project.html) contains the full analysis and code. Download either HTML file and open it in a browser.

Run `Rscript --vanilla code/render_sketch.R` to rebuild the sketch from the saved CSV files. The [editable draft](code/paper_sketch.Rmd) reads the estimates directly. Review the accompanying interpretation when estimates change.

## References

Miller, K. M., Lukic, K., & Skiera, B. (2026). The impact of the General Data Protection Regulation (GDPR) on online tracking. _International Journal of Research in Marketing_, 43(1), 48–70. [Article](https://doi.org/10.1016/j.ijresmar.2025.03.002) · [Replication materials](https://github.com/karlolukic/impact-of-GDPR-on-online-tracking).

Arkhangelsky, D., Athey, S., Hirshberg, D. A., Imbens, G. W., & Wager, S. (2021). Synthetic difference-in-differences. _American Economic Review_, 111(12), 4088–4118. [Paper](https://arxiv.org/abs/1812.09970) · [R package](https://github.com/synth-inference/synthdid).

## Scope and implementation

I use the authors’ tracker-level data to follow relationships between publishers and providers from May 2017 through December 2019. The sample contains 67 treated and 227 comparison publishers. May 2018 is the first enforcement month.

1. I decompose changes in provider counts into additions and removals. I also count additions after at least three consecutive months of absence.
2. I rank providers by their reach in May–August 2017. Starting in September, I compare changes in the probability of observing a top-ten provider versus another baseline provider across the two audience groups.
3. I measure concentration within each publisher using the Herfindahl index of provider shares of distinct trackers and the combined share of the ten most widespread providers.
4. I compare ordinary and synthetic difference-in-differences (SDID) using two baseline windows. One uses all available pre-enforcement months. The other ends in December 2017 and reserves January–April 2018 to assess fit.

See [data/README.md](data/README.md) for provenance, variable definitions, and sample restrictions.

## Files

- [code/final_project.Rmd](code/final_project.Rmd) constructs the outcomes, specifies the comparisons, and explains the results.
- [code/sdid.R](code/sdid.R) prepares the outcome matrices, estimates weights, and bootstraps publisher histories.
- [code/quadprog.R](code/quadprog.R) implements the earlier quadratic programming estimator for comparison.
- [code/render.R](code/render.R) runs the notebook from the command line.
- [output/](output/) contains the working HTML, results, and R session information.

| Question | Main outputs in `output/` |
| --- | --- |
| How did provider turnover change? | `flows.csv`, `cumulative_flows.csv`, `site_month_flows.csv`, `flow_events.csv` |
| Did the most widespread providers gain ground? | `top_providers.csv`, `triple_difference_pp.csv`, `triple_events.csv` |
| Did concentration rise? | `concentration.csv`, `concentration_events.csv` |
| How sensitive are estimates to timing? | `sensitivity.csv`, `strict_exclusion.csv` |
| How do the estimators and windows compare? | [comparison.csv](output/comparison.csv) includes intervals. [point_estimates.csv](output/point_estimates.csv) puts the four estimates side by side. |
| Which publishers and months drive SDID? | `publisher_weights.csv`, `month_weights.csv`, `weight_diagnostics.csv`, `monthly_paths.csv`, `holdout_rmse.csv` |
| Does the earlier implementation agree? | `package_comparison.csv`, `reference_quadprog/` |

## Reproduce

Install R and Pandoc. RStudio includes Pandoc. Run the following once in R, skipping packages you already have.

```r
install.packages(c("data.table", "ggplot2", "knitr", "rmarkdown", "remotes"))
remotes::install_github("synth-inference/synthdid@70c1ce3eac58e28c30b67435ca377bb48baa9b8a",
                        upgrade = "never")
```

From the repository root, run

```sh
Rscript --vanilla code/render.R
```

Alternatively, open `code/final_project.Rmd` in RStudio and click Knit. Both routes write the working HTML and tables to `output/`. All inputs are included. The notebook is the editable analysis source, so there is no separate script to keep in sync.

The default run refits the main models and reads the saved quadratic programming estimates for the last comparison. To rebuild both sets of estimates, install `quadprog` in R and run

```sh
Rscript --vanilla code/render.R --reference
```

## Verification and interpretation

The code checks the calendar, publisher counts, treatment assignments, and the identity between changes in provider counts and net additions. It also checks ordinary DiD against publisher-level changes and reconstructs each SDID estimate from its weights.

The main comparison uses 399 bootstrap draws with seed 5200. Each draw resamples whole publishers within audience group and refits the weights. Intervals are pointwise and conditional on the initial ranking. The earlier descriptive DiD tables use Welch intervals for differences in publisher-level changes.

The comparison group may also have responded to GDPR. Publishers could have adjusted before May 2018, and a change in observed trackers can reflect measurement or ownership changes. The estimates therefore describe relative changes across audience groups. Within-publisher concentration alone cannot establish a change in market power.

## Provider reach and overlap

Section 5 asks whether publishers concentrated their tracking around the same providers. The top ten lost more reach in percentage points, but proportional changes were similar across size groups. Average overlap rose in both audience groups and rose less among treated publishers. Some divergence preceded enforcement. The aggregate share of links held by the top ten and the aggregate link HHI show no clear differential change.

[code/portfolios.R](code/portfolios.R) recomputes monthly measures in 999 publisher bootstrap draws. The notebook runs it automatically. The ranking is fixed and uncertainty intervals are pointwise.

- [Monthly paths](output/portfolio_paths.pdf) compare concentration and overlap by audience.
- [Group means](output/portfolio_monthly.csv) include reach, additions, concentration, and pairwise overlap.
- [Estimates](output/portfolio_estimates.csv) report group means before (T0, C0) and after (T1, C1) each cutoff. Full and Early use baselines ending April 2018 and December 2017. April uses April 2018 alone. Placebo compares January–April 2018 with September–December 2017. Level effects are additive DiD. Reach, additions, and top-ten share are in percentage points. Relative effects are percentage changes in the treated/control ratio. The large_over_other rows compare the two size groups directly.
- [Pooled HHI](output/pooled_link_hhi.csv) describes all publishers together without a counterfactual.
