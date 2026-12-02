# MyDQTrak HEI-2020 Computational Validation: Data and Analysis Scripts

## Purpose

This repository holds the data and analysis scripts for the Phase I computational validation of
the MyDQTrak app's HEI-2020 scoring on iOS and Android, against the NCI SAS macro and the
dietaryindex R package.

Article: Manuscript under review

## What is included

- **Input data**: the three CSV files given to the app test harnesses, one per validation stage.
- **App outputs**: the HEI-2020 scores produced by the iOS and Android apps for Stages 2 and 3.
- **Reference outputs**: the NCI SAS reference scores, the raw dietaryindex output, and the
  intraclass correlation (ICC) results.
- **Analysis scripts**: the SAS driver, two R scripts and a Python notebook.

`CODEBOOK.md` describes every CSV file: its stage, row and column counts, each column (meaning,
units, type and range), how the file was produced and how it is rounded. It also lists the
software versions and five notes to read before using the data.

## What is not included

- The MyDQTrak app source code is proprietary and not public.
- The validation test harness code is Supplementary File S4 of the article and is available to
  reviewers and qualified researchers on reasonable request to the corresponding author.

## Stage names

The file names use the older internal names. The article uses the stage names.

| Older name (in file names) | Stage (in the article) |
|---|---|
| Layer 1 | Stage 1 — Hand-Calculated Verification (27 test diets) |
| Layer 2 Option A | Stage 2 — Scoring Algorithm Validation (NHANES 2017–2018, n = 7,122) |
| Layer 2 Option B | Stage 3 — Full Pipeline Validation (n = 7,121) |

For example, `Layer2_OptionA_Input.csv` is the Stage 2 input, and `iOS_HEI2020_Layer2B_Output.csv`
is the iOS Stage 3 output.

## Folder layout

```
README.md
CODEBOOK.md
LICENSE                       CC BY 4.0 (data, README.md and CODEBOOK.md)
LICENSE-SCRIPTS               MIT (scripts)
data/
  inputs/
    HEI2020_Layer1_Combined.csv                Stage 1 input (27 test diets)
    Layer2_OptionA_Input.csv                   Stage 2 input (7,122 person-days)
    Layer2_OptionB_Input.csv                   Stage 3 input (106,117 food lines)
  outputs/
    ios/
      iOS_HEI2020_Layer2A_Output.csv           iOS Stage 2 scores
      iOS_HEI2020_Layer2B_Output.csv           iOS Stage 3 scores
    android/
      Android_Layer2_OptionA_Output_Scores.csv Android Stage 2 scores
      Android_Layer2_OptionB_Scores.csv        Android Stage 3 scores
    reference/
      hei2020_full.csv                         NCI SAS reference scores
      dietaryindex_HEI2020_1718.csv            dietaryindex output (raw)
      ICC_Component_Results.csv                ICC results, iOS Stage 3 vs SAS
scripts/
  python/
    MyDQTrak_Layer2_Python_Scripts.ipynb
  r/
    stage2_dietaryindex_hei2020.R
    stage3_icc_blandaltman.R
  sas/
    jan2825.hei2020.adult.perday.nh1718.modified.sas
```

The input files are the same for iOS and Android, so one copy of each is stored. There is no
Stage 1 output file; see the Notes in `CODEBOOK.md`.

## How to reproduce

**Before running anything:** the file paths inside the scripts point to the original author's
folders. Update them to your own folders.

1. **Stage 2 dietaryindex.** Run `scripts/r/stage2_dietaryindex_hei2020.R`. It installs the
   dietaryindex R package, scores the NHANES 2017–2018 data that ships with the package using
   `HEI2020_NHANES_FPED()`, and writes the raw output, `dietaryindex_HEI2020_1718.csv`. The
   results here were produced with dietaryindex v2.1.

2. **SAS reference.** Run the SAS driver,
   `scripts/sas/jan2825.hei2020.adult.perday.nh1718.modified.sas`, with the NCI HEI-2020 scoring
   macro. The macro is not included; get it from NCI together with the NHANES and FPED files
   named under "Data sources". On line 10 of the driver, replace `[PATH TO YOUR HOME FOLDER]`
   with the folder where you saved them. The driver writes `hei2020_full.csv`.

3. **Stage 3 ICC and Bland-Altman.** Run `scripts/r/stage3_icc_blandaltman.R`. It reads
   `iOS_HEI2020_Layer2B_Output.csv` and `hei2020_full.csv`, writes `ICC_Component_Results.csv`
   and draws the Bland-Altman plots (Table 4 and Figures 1-2 of the article).

4. **Data preparation (Python notebook).** Run
   `scripts/python/MyDQTrak_Layer2_Python_Scripts.ipynb`. It was written for Google Colab and asks
   you to upload each file it needs. Its scripts:
   - build the Stage 3 input, `Layer2_OptionB_Input.csv`, from the NHANES individual foods file
     (DR1IFF_J), keeping the person-days in `hei2020_full.csv`;
   - list the food codes that were not found in Stage 3, from `Android_Layer2_OptionB_Scores.csv`,
     and summarise them by food group;
   - align the dietaryindex output to the Stage 2 person-days. Script 4 does this from Excel
     copies of two of the CSV files; Script 5 does it from the CSV files.

5. **Match rates and agreement statistics (Tables 1–2 of the article).** Round the SAS and dietaryindex scores to 2 decimal
   places (half-up) and count exact matches with the app scores, per component and per
   person-day (Table 1). Mean differences and standard deviations (Table 2) are computed from the app scores and the unrounded SAS scores. The dietaryindex output must first be aligned as described in `CODEBOOK.md`.

**Reading the CSVs in Python.** Script 5 in the notebook reads CSVs with pandas' default float
parser, which can change the last digits of values. To reproduce the comparisons exactly, read
the files with `float_precision='round_trip'`, for example
`pd.read_csv(path, float_precision='round_trip')`.

## Data sources

The data files here were derived from, or scored with, the following public sources. None of them
is redistributed in this repository; get them from their publishers.

- **NHANES 2017–2018** (CDC National Center for Health Statistics): the day-1 total nutrient
  intakes file (DR1TOT_J), the day-1 individual foods file (DR1IFF_J) and the demographics file
  (DEMO_J).
- **FNDDS 2021–2023** (USDA Food and Nutrient Database for Dietary Studies): the food
  composition database used by the app.
- **FPED 2017–2018** and **FPED 2017–March 2020 prepandemic** (USDA Food Patterns Equivalents
  Database).
- **The NCI HEI-2020 SAS macro** (National Cancer Institute, per-day scoring macro, version 1.0).
- **dietaryindex v2.1** (R package).

## License

- Data, `README.md` and `CODEBOOK.md`: Creative Commons Attribution 4.0 International
  (CC BY 4.0). See `LICENSE`.
- Scripts: MIT License. See `LICENSE-SCRIPTS`.

## Copyright

© 2026 Oklahoma State University
