# Tracker data

[global_sites_trackers_balanced.rds](global_sites_trackers_balanced.rds) is an unchanged copy of [the authors’ file](https://github.com/karlolukic/impact-of-GDPR-on-online-tracking/blob/4f0cf0068a05cfe96fe71320e4ee606c07a36db9/01_data/global_sites_trackers_balanced.rds) from Miller, Lukic, and Skiera (2026). The source commit is `4f0cf0068a05cfe96fe71320e4ee606c07a36db9`.

The file contains 157,013 rows and 139 columns. The tracker records retain the company identifiers needed to follow provider relationships. The authors’ aggregated publisher-month panel omits this detail.

| Field | Use |
| --- | --- |
| `site` | Publisher identifier |
| `ym` | Calendar month. May 2018 is event month zero. |
| `is_treated_target_audience` | Authors’ audience classification, fixed within publisher |
| `company` | Provider identifier. Missing and `unknown` values are excluded from provider counts. |
| `tracker` | Distinct tracker IDs within each publisher, provider, and month determine product counts. |

The 294 publishers contribute 9,408 publisher-months. The turnover analysis retains months with zero identified providers. The first month has no observable transition. The three-month absence measure requires three prior observations. Returning providers can qualify.

The size comparison fixes the provider universe in May–August 2017. The concentration analysis counts all identified providers, including later entrants, and retains publishers with defined shares in every month. Both analyses begin in September 2017. The project takes the authors’ sample selection and classifications as given.

To verify the file on macOS, run `shasum -a 256 data/global_sites_trackers_balanced.rds` from the repository root. The expected SHA-256 is

```text
de8b42a96a6e765ffee3bb899910394c9d05d0063521c9d7e9a852f103d6648c
```
