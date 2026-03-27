# Using everyday smartphone touchscreen interactions to profile sleep patterns in people with epilepsy

This repository contains the analysis code for a study that analysed passively collected smartphone touchscreen interactions to profile ultra-long-term patterns of sleep in people with epilepsy.

## Sleep estimation

Sleep–wake timing was estimated from raw touchscreen interaction data using the algorithm described in:

> Borger JN, Huber R, Ghosh A. Capturing sleep–wake cycles by using day-to-day smartphone touchscreen interactions. *npj Digital Medicine*. 2019;2:1–8. [https://doi.org/10.1038/s41746-019-0147-4](https://doi.org/10.1038/s41746-019-0147-4)

The sleep estimation algorithm itself is not included in this codebase. The code here covers downstream processing of those estimates and the statistical analyses.

## Repository structure

### `processing/`

MATLAB scripts that digest the sleep estimations into derived measures. The main entry point is `processing/scripts/analysis.m`, which loads cached or raw sleep-timing data for both the epilepsy and healthy-control groups and calls functions to compute:

- Sleep duration
- Mid-sleep time
- Social jetlag
- Short sleep frequency
- Cumulative sleep debt
- Sleep fracture fraction

Helper and CSV-export scripts are in `processing/scripts/functions/`, `processing/scripts/helpers/`, and `processing/scripts/csvmakers/`, respectively.

### `statistics/`

Jupyter notebooks for statistical modelling and figure generation:

- `statistics-geemodels.ipynb` — GEE models for group comparisons
- `statistics-phenotyping.ipynb` — phenotyping analyses
- `figures-group_comparisons.ipynb` — group-comparison figures
- `figures-individual_plots.ipynb` — individual-level plots
- `figures-phenotyping.ipynb` — phenotyping figures

Generated figures are stored in `statistics/figures/`.

### Data

Data directories (`processing/data/` and `statistics/data/`) are excluded from the repository because the dataset contains sensitive patient information.

## Contributors

- **Arthur van Nieuw Amerongen** — [a.r.van_nieuw_amerongen@lumc.nl](mailto:a.r.van_nieuw_amerongen@lumc.nl)
- **Arko Ghosh** — [a.ghosh@fsw.leidenuniv.nl](mailto:a.ghosh@fsw.leidenuniv.nl)
- **Roland Thijs** — [rthijs@sein.nl](mailto:rthijs@sein.nl)

## Acknowledgements

This study was funded by Health-Holland, Top Sector Life Sciences and Netherlands Organisation for Health Research and Development (ZonMw) (Brain@home, Project number: 114025101) and by the Anna Teding van Berkhout Stichting.

R.D. Thijs is supported by research grants from the Dutch National Epilepsy Fund (EpilepsieNL), The Michael J. Fox Foundation, Vriendenloterij, and EU Pathfinder.

This study leveraged the support to A. Ghosh by a research grant from Velux Stiftung (Project number: 1283).
