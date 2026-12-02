# Code book — MyDQTrak HEI-2020 validation data

This code book describes every CSV file under `data/`: three
harness inputs, four harness outputs (two from iOS, two from Android) and three reference and
analysis outputs. It describes columns only; no data rows are reproduced.

## Stage mapping

The file names use the older internal names. The article uses the stage names:

| Older name (in file names) | Stage (in the article) |
|---|---|
| Layer 1 | Stage 1 — Hand-Calculated Verification (27 test diets) |
| Layer 2 Option A | Stage 2 — Scoring Algorithm Validation (NHANES 2017–2018, n = 7,122) |
| Layer 2 Option B | Stage 3 — Full Pipeline Validation (n = 7,121) |

## Files

| § | File | Folder | Stage | Type | Rows | Columns |
|---|---|---|---|---|---|---|
| 1 | `HEI2020_Layer1_Combined.csv` | `data/inputs/` | 1 | input | 27 | 18 |
| 2 | `Layer2_OptionA_Input.csv` | `data/inputs/` | 2 | input | 7,122 | 30 |
| 3 | `Android_Layer2_OptionA_Output_Scores.csv` | `data/outputs/android/` | 2 | output (Android) | 7,122 | 15 |
| 4 | `Layer2_OptionB_Input.csv` | `data/inputs/` | 3 | input | 106,117 | 3 |
| 5 | `Android_Layer2_OptionB_Scores.csv` | `data/outputs/android/` | 3 | output (Android) | 7,121 | 20 |
| 6 | `iOS_HEI2020_Layer2A_Output.csv` | `data/outputs/ios/` | 2 | output (iOS) | 7,122 | 15 |
| 7 | `iOS_HEI2020_Layer2B_Output.csv` | `data/outputs/ios/` | 3 | output (iOS) | 7,121 | 20 |
| 8 | `hei2020_full.csv` | `data/outputs/reference/` | 2 and 3 | reference output (NCI SAS) | 7,122 | 44 |
| 9 | `dietaryindex_HEI2020_1718.csv` | `data/outputs/reference/` | 2 | reference output (dietaryindex) | 7,284 | 16 |
| 10 | `ICC_Component_Results.csv` | `data/outputs/reference/` | 3 | analysis output | 14 | 4 |

Row counts exclude the header row. Every file has one header row.

The three input files are shared by the two platforms. The iOS and Android copies were compared
byte for byte and are identical, so one copy of each is stored in `data/inputs/`.

**Score columns.** Every score column below is in HEI-2020 score points. The scoring caps are:
- 0–5: Total Fruits, Whole Fruits, Total Vegetables, Greens and Beans, Total Protein Foods, and
  Seafood and Plant Proteins.
- 0–10: Whole Grains, Dairy, Fatty Acids, Refined Grains, Sodium, Added Sugars, and Saturated Fats.
- 0–100: the total.

For Refined Grains, Sodium, Added Sugars and Saturated Fats, a higher score means lower intake.

## Toolchain

**iOS**

| Component | Version |
|---|---|
| Xcode | 26.1.1 |
| Swift compiler | 6.2.1 (Swift 5 language mode) |
| Simulator | iPhone 17 Pro, iOS 26.1 |

**Android**

| Component | Version |
|---|---|
| Kotlin | 2.0.21 |
| Android Gradle Plugin | 8.6.0 |
| Gradle | 8.13 |
| JUnit | 4.13.2 |
| sqlite-jdbc | 3.43.0.0 (recorded May 2026) |

**Reference and analysis software**

| Component | Version |
|---|---|
| SAS | 9.4 (TS1M7) |
| NCI HEI-2020 scoring macro (per day) | 1.0 |
| R | 4.4.2 |
| dietaryindex (R package) | 2.1 |
| irr (R package) | 0.84.1 |

The three input files (sections 1, 2 and 4) are the same files on both platforms; an **iOS** paragraph is added under each of them.

---

## 1. `HEI2020_Layer1_Combined.csv`

- **Stage:** Stage 1 — Hand-Calculated Verification (27 test diets)
- **Type:** input to the harness
- **Rows:** 27 (excluding the header)
- **Columns:** 18

| Column | Meaning | Units | Type | Allowed range |
|---|---|---|---|---|
| `id` | Test-diet identifier. Diets 1–11 and 101–116; the numbering is not contiguous. | — | integer | 1–11, 101–116 |
| `gender` | Sex code, carried over from the reference layout. Not used by the harness. | code | integer | 2 in every row |
| `age` | Age, carried over from the reference layout. Not used by the harness. | years | integer | 18 in every row |
| `kcal` | Total energy for the day | kcal | number | ≥ 0 (0–2,000 in this file) |
| `total_fruit` | Total fruit | cup eq | number | ≥ 0 |
| `whole_fruit` | Whole fruit (fruit other than juice) | cup eq | number | ≥ 0 |
| `total_vegetable` | Total vegetables, including legumes | cup eq | number | ≥ 0 |
| `green_and_bean` | Dark-green vegetables plus legumes | cup eq | number | ≥ 0 |
| `total_protein` | Total protein foods, including legumes | oz eq | number | ≥ 0 |
| `seafood_plant_protein` | Seafood plus plant proteins, including legumes | oz eq | number | ≥ 0 |
| `whole_grain` | Whole grains | oz eq | number | ≥ 0 |
| `dairy` | Total dairy | cup eq | number | ≥ 0 |
| `fatty_acid` | Ratio of unsaturated to saturated fat, (MUFA + PUFA) / SFA | ratio (no unit) | number | ≥ 0 (0–10 in this file) |
| `refined_grain` | Refined grains | oz eq | number | ≥ 0 |
| `sodium` | Sodium | mg | number | ≥ 0 |
| `added_sugar` | Added sugars | tsp eq | number | ≥ 0 |
| `saturated_fat` | Saturated fat | g | number | ≥ 0 |
| `monopoly` | MUFA + PUFA. Blank for diets 1–11, where the harness recovers it as `fatty_acid` × `saturated_fat`. Given for diets 101–116, including those with zero saturated fat. | g | number or blank | ≥ 0 (0–30 in this file) |

**How it was produced.** The 27 diets were constructed for hand-calculated verification. The file
was given to the Stage 1 harness (`HEI2020Layer1ScoreGeneratorTest`). The harness entered each
diet as one food entry carrying that day's totals and scored it with the app's production HEI-2020
scoring code.

**Rounding.** Not applicable, because this is an input file. Values are stored with 0 to 14 decimal
places; the long decimals are repeating fractions from the construction of the diets.

**iOS.** The same file was given to the iOS Stage 1 harness (`HEI2020_Layer1_ScoreGeneratorTests`),
which treats it in the same way: each diet is entered as one food entry carrying that day's totals
and scored with the app's production HEI-2020 scoring code. `gender` and `age` are not used, and
`monopoly` is recovered as `fatty_acid` × `saturated_fat` for diets 1–11.

---

## 2. `Layer2_OptionA_Input.csv`

- **Stage:** Stage 2 — Scoring Algorithm Validation (NHANES 2017–2018, n = 7,122)
- **Type:** input to the harness
- **Rows:** 7,122 (excluding the header), one per person-day
- **Columns:** 30

NHANES 2017–2018 day-1 totals per person-day. The `DR1T_` prefix marks NHANES day-1 total
variables; the FPED (Food Patterns Equivalents Database) components are day-1 totals.

| Column | Meaning | Units | Type | Allowed range |
|---|---|---|---|---|
| `SEQN` | NHANES respondent sequence number (person-day key) | — | integer | unique per row |
| `DR1TKCAL` | Energy | kcal | number | ≥ 0 |
| `DR1TSFAT` | Saturated fat | g | number | ≥ 0 |
| `DR1TMFAT` | Monounsaturated fat | g | number | ≥ 0 |
| `DR1TPFAT` | Polyunsaturated fat | g | number | ≥ 0 |
| `DR1TSODI` | Sodium | mg | number | ≥ 0 |
| `DR1T_F_TOTAL` | Total fruit | cup eq | number | ≥ 0 |
| `DR1T_F_CITMLB` | Citrus, melons and berries | cup eq | number | ≥ 0 |
| `DR1T_F_OTHER` | Other fruit | cup eq | number | ≥ 0 |
| `DR1T_F_JUICE` | Fruit juice | cup eq | number | ≥ 0 |
| `DR1T_V_TOTAL` | Total vegetables, excluding legumes | cup eq | number | ≥ 0 |
| `DR1T_V_DRKGR` | Dark-green vegetables | cup eq | number | ≥ 0 |
| `DR1T_V_LEGUMES` | Legumes counted as vegetables | cup eq | number | ≥ 0 |
| `DR1T_G_WHOLE` | Whole grains | oz eq | number | ≥ 0 |
| `DR1T_G_REFINED` | Refined grains | oz eq | number | ≥ 0 |
| `DR1T_PF_MPS_TOTAL` | Meat, poultry and seafood | oz eq | number | ≥ 0 |
| `DR1T_PF_SEAFD_HI` | Seafood high in n-3 fatty acids | oz eq | number | ≥ 0 |
| `DR1T_PF_SEAFD_LOW` | Seafood low in n-3 fatty acids | oz eq | number | ≥ 0 |
| `DR1T_PF_EGGS` | Eggs | oz eq | number | ≥ 0 |
| `DR1T_PF_SOY` | Soy products | oz eq | number | ≥ 0 |
| `DR1T_PF_NUTSDS` | Nuts and seeds | oz eq | number | ≥ 0 |
| `DR1T_PF_LEGUMES` | Legumes counted as protein | oz eq | number | ≥ 0 |
| `DR1T_D_TOTAL` | Total dairy | cup eq | number | ≥ 0 |
| `DR1T_ADD_SUGARS` | Added sugars | tsp eq | number | ≥ 0 |
| `FWHOLEFRT` | Whole fruit, precomputed. Not read by the Android harness. | cup eq | number | ≥ 0 |
| `MONOPOLY` | MUFA + PUFA, precomputed. Not read by the Android harness. | g | number | ≥ 0 |
| `VTOTALLEG` | Total vegetables plus legumes, precomputed. Not read by the Android harness. | cup eq | number | ≥ 0 |
| `VDRKGRLEG` | Dark-green vegetables plus legumes, precomputed. Not read by the Android harness. | cup eq | number | ≥ 0 |
| `PFALLPROTLEG` | Total protein foods plus legumes, precomputed. Not read by the Android harness. | oz eq | number | ≥ 0 |
| `PFSEAPLANTLEG` | Seafood and plant proteins plus legumes, precomputed. Not read by the Android harness. | oz eq | number | ≥ 0 |

**How it was produced.** The person-day totals come from the NHANES 2017–2018 day-1 dietary
recall, with FPED components. The file was given to the Stage 2 harness
(`HEI2020Layer2OptionAScoreGenerator`), which read the first 24 columns and built the composite
components itself, using the app's own logic.

**Rounding.** Not applicable, because this is an input file. Fats are stored with up to
3 decimal places, FPED components with up to 2, and energy and sodium as whole numbers.

**iOS.** The same file was given to the iOS Stage 2 harness
(`HEI2020_Layer2_OptionA_ScoreGenerator`). It also read only the first 24 columns and built the
composite components itself, so the six precomputed columns (`FWHOLEFRT` to `PFSEAPLANTLEG`) are
not read by the iOS harness either.

**Relation to the SAS reference.** The 30 columns of this file are the first 30 columns of
`hei2020_full.csv` (section 8), with the same values in every row. The six precomputed columns are
the composites built by the SAS driver; their formulas are given in section 8.

---

## 3. `Android_Layer2_OptionA_Output_Scores.csv`

- **Stage:** Stage 2 — Scoring Algorithm Validation (NHANES 2017–2018, n = 7,122)
- **Type:** output from the harness
- **Rows:** 7,122 (excluding the header), one per person-day
- **Columns:** 15

| Column | Meaning | Units | Type | Allowed range |
|---|---|---|---|---|
| `SEQN` | NHANES respondent sequence number (person-day key) | — | integer | unique per row |
| `TotalFruit` | Total Fruits component score | score points | number | 0–5 |
| `WholeFruit` | Whole Fruits component score | score points | number | 0–5 |
| `TotalVeg` | Total Vegetables component score | score points | number | 0–5 |
| `GreensBeans` | Greens and Beans component score | score points | number | 0–5 |
| `TotalProtein` | Total Protein Foods component score | score points | number | 0–5 |
| `SeaPlantPro` | Seafood and Plant Proteins component score | score points | number | 0–5 |
| `WholeGrain` | Whole Grains component score | score points | number | 0–10 |
| `Dairy` | Dairy component score | score points | number | 0–10 |
| `FattyAcid` | Fatty Acids component score | score points | number | 0–10 |
| `RefinedGrain` | Refined Grains component score (moderation) | score points | number | 0–10 |
| `Sodium` | Sodium component score (moderation) | score points | number | 0–10 |
| `AddedSugar` | Added Sugars component score (moderation) | score points | number | 0–10 |
| `SatFat` | Saturated Fats component score (moderation) | score points | number | 0–10 |
| `TOTAL` | HEI-2020 total score | score points | number | 0–100 |

**How it was produced.** The Stage 2 harness (`HEI2020Layer2OptionAScoreGenerator`) was given
`Layer2_OptionA_Input.csv`. It entered each person-day's totals as one food entry and scored it
with the app's production HEI-2020 scoring code. The harness's own name for this file is
`Layer2_OptionA_Scores.csv`; the copy here was renamed.

**Rounding.**
- Scores are written with 2 decimal places using the platform's standard number formatting. iOS
  and Android handle scores ending in 5 at the third decimal differently; in Stage 2 this changed
  10 component scores by 0.01 in 9 person-days (iOS lower). Total scores are identical across
  platforms.
- `TOTAL` is rounded from the unrounded component scores, not summed from the rounded ones. As a
  result it differs from the sum of the 13 rounded components by up to 0.03 points in about half
  the rows.

---

## 4. `Layer2_OptionB_Input.csv`

- **Stage:** Stage 3 — Full Pipeline Validation (n = 7,121)
- **Type:** input to the harness
- **Rows:** 106,117 (excluding the header), one per reported food line
- **Columns:** 3

| Column | Meaning | Units | Type | Allowed range |
|---|---|---|---|---|
| `SEQN` | NHANES respondent sequence number. Repeats once per food line; there are 7,121 distinct values. | — | integer | — |
| `DR1IFDCD` | USDA food code of the item reported, from the NHANES day-1 individual foods file | — | 8-digit integer code | valid USDA food codes |
| `DR1IGRMS` | Amount eaten | g | number | > 0 (0.04–15,360 in this file) |

**How it was produced.** The food lines come from the NHANES 2017–2018 day-1 individual foods
recall. The file was given to the Stage 3 harness (`HEI2020Layer2OptionBPipelineTest`).

**Rounding.** Not applicable, because this is an input file. Grams are stored with 1 or
2 decimal places.

**iOS.** The same file was given to the iOS Stage 3 harness
(`HEI2020_Layer2_OptionB_PipelineTest`). The file holds 4,424 distinct food codes.

---

## 5. `Android_Layer2_OptionB_Scores.csv`

- **Stage:** Stage 3 — Full Pipeline Validation (n = 7,121)
- **Type:** output from the harness
- **Rows:** 7,121 (excluding the header), one per person-day
- **Columns:** 20

| Column | Meaning | Units | Type | Allowed range |
|---|---|---|---|---|
| `SEQN` | NHANES respondent sequence number (person-day key) | — | integer | unique per row |
| `TotalFruit` | Total Fruits component score | score points | number | 0–5 |
| `WholeFruit` | Whole Fruits component score | score points | number | 0–5 |
| `TotalVeg` | Total Vegetables component score | score points | number | 0–5 |
| `GreensBeans` | Greens and Beans component score | score points | number | 0–5 |
| `TotalProtein` | Total Protein Foods component score | score points | number | 0–5 |
| `SeaPlantPro` | Seafood and Plant Proteins component score | score points | number | 0–5 |
| `WholeGrain` | Whole Grains component score | score points | number | 0–10 |
| `Dairy` | Dairy component score | score points | number | 0–10 |
| `FattyAcid` | Fatty Acids component score | score points | number | 0–10 |
| `RefinedGrain` | Refined Grains component score (moderation) | score points | number | 0–10 |
| `Sodium` | Sodium component score (moderation) | score points | number | 0–10 |
| `AddedSugar` | Added Sugars component score (moderation) | score points | number | 0–10 |
| `SatFat` | Saturated Fats component score (moderation) | score points | number | 0–10 |
| `TOTAL` | HEI-2020 total score | score points | number | 0–100 |
| `n_foods_total` | Food lines reported for the person-day in the input file | count | integer | ≥ 1 |
| `n_foods_fped` | Food lines found in the app's FNDDS and with FPED values | count | integer | 0 to `n_foods_total` |
| `n_foods_no_fped` | Food lines found in the app's FNDDS but with no FPED values (kept, with no food-group contribution) | count | integer | 0 to `n_foods_total` |
| `n_foods_not_found` | Food lines whose food code was not in the app's FNDDS (skipped) | count | integer | 0 to `n_foods_total` |
| `unmapped_codes` | Semicolon-separated list of the food codes counted in `n_foods_no_fped` and `n_foods_not_found`. Blank when there are none. | — | text | — |

`n_foods_total` always equals `n_foods_fped` + `n_foods_no_fped` + `n_foods_not_found`.

**How it was produced.**
1. The Stage 3 harness (`HEI2020Layer2OptionBPipelineTest`) was given `Layer2_OptionB_Input.csv`
   and ran as a JVM unit test.
2. It read the app's FNDDS 2021–2023 and FPED (prepandemic 2017–2020) database files directly and
   looked up each food code's nutrients and food-pattern equivalents per 100 g.
3. It scaled those values to the grams consumed and summed them per person-day.
4. It passed the totals to the app's production HEI-2020 scoring code.

Food codes not found in the app's FNDDS were skipped. `n_foods_not_found` counts them per
person-day, and `unmapped_codes` lists them. The harness's own name for this file is
`Layer2_OptionB_Scores.csv`; the copy here was renamed.

**Rounding.**
- Scores are written with 2 decimal places using the platform's standard number formatting. iOS
  and Android handle scores ending in 5 at the third decimal differently; in Stage 2 this changed
  10 component scores by 0.01 in 9 person-days (iOS lower). Total scores are identical across
  platforms. In Stage 3, the iOS and Android outputs are identical.
- `TOTAL` is rounded from the unrounded component scores, not summed from the rounded ones.
- Count columns are whole numbers.

---

## 6. `iOS_HEI2020_Layer2A_Output.csv`

- **Stage:** Stage 2 — Scoring Algorithm Validation (NHANES 2017–2018, n = 7,122)
- **Type:** output from the iOS harness
- **Rows:** 7,122 (excluding the header), one per person-day
- **Columns:** 15

| Column | Meaning | Units | Type | Allowed range |
|---|---|---|---|---|
| `SEQN` | NHANES respondent sequence number (person-day key) | — | integer | unique per row |
| `TotalFruit` | Total Fruits component score | score points | number | 0–5 |
| `WholeFruit` | Whole Fruits component score | score points | number | 0–5 |
| `TotalVeg` | Total Vegetables component score | score points | number | 0–5 |
| `GreensBeans` | Greens and Beans component score | score points | number | 0–5 |
| `TotalProtein` | Total Protein Foods component score | score points | number | 0–5 |
| `SeaPlantPro` | Seafood and Plant Proteins component score | score points | number | 0–5 |
| `WholeGrain` | Whole Grains component score | score points | number | 0–10 |
| `Dairy` | Dairy component score | score points | number | 0–10 |
| `FattyAcid` | Fatty Acids component score | score points | number | 0–10 |
| `RefinedGrain` | Refined Grains component score (moderation) | score points | number | 0–10 |
| `Sodium` | Sodium component score (moderation) | score points | number | 0–10 |
| `AddedSugar` | Added Sugars component score (moderation) | score points | number | 0–10 |
| `SatFat` | Saturated Fats component score (moderation) | score points | number | 0–10 |
| `TOTAL` | HEI-2020 total score | score points | number | 0–100 (0.00–97.88 in this file) |

The columns have the same names, order and meaning as in the Android Stage 2 output (section 3).

**How it was produced.** The iOS Stage 2 harness (`HEI2020_Layer2_OptionA_ScoreGenerator`) ran as a
unit test in the iOS Simulator and was given `Layer2_OptionA_Input.csv`. It read the first
24 columns, entered each person-day's totals as one food entry, and scored it with the app's
production HEI-2020 scoring code. The composite components (whole fruit, MUFA + PUFA, vegetables
and greens with legumes, and the two protein groups) were built by the app's own logic, not taken
from the six precomputed columns. The person-day with zero energy (SEQN 93792) scores 0.00 in every
column.

**Rounding.**
- Scores are written with 2 decimal places using the platform's standard number formatting. iOS
  and Android handle scores ending in 5 at the third decimal differently; in Stage 2 this changed
  10 component scores by 0.01 in 9 person-days (iOS lower). Total scores are identical across
  platforms.
- `TOTAL` is rounded from the unrounded component scores, not summed from the rounded ones. As a
  result it differs from the sum of the 13 rounded components by up to 0.03 points in about half
  the rows (3,487 of 7,122).

---

## 7. `iOS_HEI2020_Layer2B_Output.csv`

- **Stage:** Stage 3 — Full Pipeline Validation (n = 7,121)
- **Type:** output from the iOS harness
- **Rows:** 7,121 (excluding the header), one per person-day
- **Columns:** 20

| Column | Meaning | Units | Type | Allowed range |
|---|---|---|---|---|
| `SEQN` | NHANES respondent sequence number (person-day key) | — | integer | unique per row |
| `TotalFruit` | Total Fruits component score | score points | number | 0–5 |
| `WholeFruit` | Whole Fruits component score | score points | number | 0–5 |
| `TotalVeg` | Total Vegetables component score | score points | number | 0–5 |
| `GreensBeans` | Greens and Beans component score | score points | number | 0–5 |
| `TotalProtein` | Total Protein Foods component score | score points | number | 0–5 |
| `SeaPlantPro` | Seafood and Plant Proteins component score | score points | number | 0–5 |
| `WholeGrain` | Whole Grains component score | score points | number | 0–10 |
| `Dairy` | Dairy component score | score points | number | 0–10 |
| `FattyAcid` | Fatty Acids component score | score points | number | 0–10 |
| `RefinedGrain` | Refined Grains component score (moderation) | score points | number | 0–10 |
| `Sodium` | Sodium component score (moderation) | score points | number | 0–10 |
| `AddedSugar` | Added Sugars component score (moderation) | score points | number | 0–10 |
| `SatFat` | Saturated Fats component score (moderation) | score points | number | 0–10 |
| `TOTAL` | HEI-2020 total score | score points | number | 0–100 (0.00–97.62 in this file) |
| `Kcal` | Energy for the person-day, summed over the food lines that were found in the app's FNDDS | kcal | number | ≥ 0 (0.0–10,922.0 in this file) |
| `FoodCount` | Food lines reported for the person-day in the input file | count | integer | ≥ 1 (1–46 in this file) |
| `FoundFPED` | Food lines found in the app's FNDDS and with FPED values | count | integer | 0 to `FoodCount` |
| `FoundNoFPED` | Food lines found in the app's FNDDS but with no FPED values (kept for energy, fats and sodium, with no food-group contribution) | count | integer | 0 to `FoodCount` (0 in every row of this file) |
| `NotFound` | Food lines whose food code was not in the app's FNDDS (skipped) | count | integer | 0 to `FoodCount` (0–8 in this file) |

`FoodCount` always equals `FoundFPED` + `FoundNoFPED` + `NotFound`.

**How it was produced.**
1. The iOS Stage 3 harness (`HEI2020_Layer2_OptionB_PipelineTest`) ran as a unit test in the iOS
   Simulator and was given `Layer2_OptionB_Input.csv`.
2. It used the app's production database code to look up each food code in the app's FNDDS
   (2021–2023) and to retrieve that food's FPED equivalents (FPED 2017–March 2020 prepandemic),
   both per 100 g.
3. It scaled those values to the grams eaten and summed them per person-day.
4. It scored each person-day's totals with the app's production HEI-2020 scoring code.

Food codes not found in the app's FNDDS were skipped: their food lines add nothing to the
person-day. `NotFound` counts them per person-day. Across the file, 6,176 of the 106,117 food
lines were skipped, in 4,002 of the 7,121 person-days. This file does not list the skipped codes;
the Android Stage 3 output (section 5) lists them per person-day in `unmapped_codes`, and its
four count columns equal the four count columns here in every row.

**Rounding.**
- Scores are written with 2 decimal places using the platform's standard number formatting. iOS
  and Android handle scores ending in 5 at the third decimal differently; in Stage 2 this changed
  10 component scores by 0.01 in 9 person-days (iOS lower). Total scores are identical across
  platforms. In Stage 3, the iOS and Android outputs are identical.
- `TOTAL` is rounded from the unrounded component scores, not summed from the rounded ones. As a
  result it differs from the sum of the 13 rounded components by up to 0.03 points in about half
  the rows (3,364 of 7,121).
- `Kcal` is written with exactly 1 decimal place.
- Count columns are whole numbers.

---

## 8. `hei2020_full.csv`

- **Stage:** reference for Stage 2 — Scoring Algorithm Validation (NHANES 2017–2018, n = 7,122) and
  for Stage 3 — Full Pipeline Validation (n = 7,121)
- **Type:** reference output (NCI SAS scores), with the inputs it was scored from
- **Rows:** 7,122 (excluding the header), one per person-day
- **Columns:** 44

| Column | Meaning | Units | Type | Allowed range |
|---|---|---|---|---|
| Columns 1–30, `SEQN` to `PFSEAPLANTLEG` | The same 30 columns as `Layer2_OptionA_Input.csv`, in the same order and with the same values in every row. See section 2. | see section 2 | see section 2 | see section 2 |
| `HEI2020_TOTALFRUIT` | Total Fruits component score | score points | number | 0–5 |
| `HEI2020_WHOLEFRUIT` | Whole Fruits component score | score points | number | 0–5 |
| `HEI2020_TOTALVEG` | Total Vegetables component score | score points | number | 0–5 |
| `HEI2020_GREEN_AND_BEAN` | Greens and Beans component score | score points | number | 0–5 |
| `HEI2020_WHOLEGRAIN` | Whole Grains component score | score points | number | 0–10 |
| `HEI2020_TOTALDAIRY` | Dairy component score | score points | number | 0–10 |
| `HEI2020_TOTPROT` | Total Protein Foods component score | score points | number | 0–5 |
| `HEI2020_SEAPLANT_PROT` | Seafood and Plant Proteins component score | score points | number | 0–5 |
| `HEI2020_FATTYACID` | Fatty Acids component score | score points | number | 0–10 |
| `HEI2020_REFINEDGRAIN` | Refined Grains component score (moderation) | score points | number | 0–10 |
| `HEI2020_SODIUM` | Sodium component score (moderation) | score points | number | 0–10 |
| `HEI2020_ADDSUG` | Added Sugars component score (moderation) | score points | number | 0–10 |
| `HEI2020_SFAT` | Saturated Fats component score (moderation) | score points | number | 0–10 |
| `HEI2020_TOTAL_SCORE` | HEI-2020 total score | score points | number | 0–100 (0–97.88 in this file) |

The score columns are in the order shown, which differs from the order in the app output files.

**How it was produced.** These are the NCI SAS reference scores. They were produced by the NCI
HEI-2020 per-day scoring macro (version 1.0), run through the driver program in `scripts/sas/`.
The driver:
1. reads the NHANES 2017–2018 day-1 total nutrient intakes (DR1TOT_J), the demographics file
   (DEMO_J) and the FPED 2017–2018 day-1 totals;
2. keeps person-days with a reliable dietary recall (`DR1DRSTZ` = 1) and age 2 years or older;
3. builds the six composite variables: `FWHOLEFRT` = `DR1T_F_CITMLB` + `DR1T_F_OTHER`;
   `MONOPOLY` = `DR1TMFAT` + `DR1TPFAT`; `VTOTALLEG` = `DR1T_V_TOTAL` + `DR1T_V_LEGUMES`;
   `VDRKGRLEG` = `DR1T_V_DRKGR` + `DR1T_V_LEGUMES`; `PFALLPROTLEG` = meat, poultry and seafood +
   eggs + nuts and seeds + soy + legumes; `PFSEAPLANTLEG` = seafood (high and low n-3) + nuts and
   seeds + soy + legumes;
4. runs the scoring macro and exports this file.

The person-day with zero energy (SEQN 93792) is in the file and scores 0 in every column.

**Rounding.** The scores are not rounded. SAS's CSV export writes each value with up to
11 significant digits (for example 3.0303030303). Input columns are stored as in section 2.

---

## 9. `dietaryindex_HEI2020_1718.csv`

- **Stage:** reference for Stage 2 — Scoring Algorithm Validation (NHANES 2017–2018, n = 7,122)
- **Type:** reference output (dietaryindex R package), raw
- **Rows:** 7,284 (excluding the header), one per person-day. This is more rows than the analysis
  used; see "Aligning it for the Stage 2 comparison" below.
- **Columns:** 16

| Column | Meaning | Units | Type | Allowed range |
|---|---|---|---|---|
| `SEQN` | NHANES respondent sequence number (person-day key) | — | integer | unique per row |
| `RIDAGEYR` | Age at screening, from the NHANES demographics file | years | integer | 1–80 in this file (NHANES records ages of 80 and over as 80) |
| `HEI2020_ALL` | HEI-2020 total score | score points | number | 0–100 (6.26–97.88 in this file) |
| `HEI2020_TOTALFRT` | Total Fruits component score | score points | number | 0–5 |
| `HEI2020_FRT` | Whole Fruits component score | score points | number | 0–5 |
| `HEI2020_VEG` | Total Vegetables component score | score points | number | 0–5 |
| `HEI2020_GREENNBEAN` | Greens and Beans component score | score points | number | 0–5 |
| `HEI2020_TOTALPRO` | Total Protein Foods component score | score points | number | 0–5 |
| `HEI2020_SEAPLANTPRO` | Seafood and Plant Proteins component score | score points | number | 0–5 |
| `HEI2020_WHOLEGRAIN` | Whole Grains component score | score points | number | 0–10 |
| `HEI2020_DAIRY` | Dairy component score | score points | number | 0–10 |
| `HEI2020_FATTYACID` | Fatty Acids component score | score points | number | 0–10 |
| `HEI2020_REFINEDGRAIN` | Refined Grains component score (moderation) | score points | number | 0–10 |
| `HEI2020_SODIUM` | Sodium component score (moderation) | score points | number | 0–10 |
| `HEI2020_ADDEDSUGAR` | Added Sugars component score (moderation) | score points | number | 0–10 |
| `HEI2020_SATFAT` | Saturated Fats component score (moderation) | score points | number | 0–10 |

**How it was produced.** This is the raw output of `HEI2020_NHANES_FPED()` from the dietaryindex
R package, version 2.1, produced by `scripts/r/stage2_dietaryindex_hei2020.R`. The script scores
the NHANES 2017–2018 day-1 data that ships with the package and writes the result without any
filtering.

**Aligning it for the Stage 2 comparison.** The file contains more rows than the analysis used:
7,284 rows, against 7,122 Stage 2 person-days.
- To align it, restrict it to the 7,122 Stage 2 SEQNs (the SEQNs in `Layer2_OptionA_Input.csv`).
  That leaves 7,121 rows. The 163 rows removed all have `RIDAGEYR` = 1; the SAS reference keeps
  ages 2 and older.
- SEQN 93792 (zero energy intake) is excluded internally by dietaryindex, so it is not in this
  file. For the comparison it is assigned 0 for all scores, which brings the aligned set to 7,122.
- No aligned copy of this file is stored in the repository.

**Rounding.** The scores are not rounded. They are written at full double precision (up to
17 significant digits).

---

## 10. `ICC_Component_Results.csv`

- **Stage:** Stage 3 — Full Pipeline Validation (n = 7,121)
- **Type:** analysis output
- **Rows:** 14 (excluding the header): one per HEI-2020 component (13) and one for the total
- **Columns:** 4

| Column | Meaning | Units | Type | Allowed range |
|---|---|---|---|---|
| `Component` | Score being compared, named as in the iOS output columns: `TotalFruit`, `WholeFruit`, `TotalVeg`, `GreensBeans`, `TotalProtein`, `SeaPlantPro`, `WholeGrain`, `Dairy`, `FattyAcid`, `RefinedGrain`, `Sodium`, `AddedSugar`, `SatFat`, `TOTAL` | — | text | the 14 names listed |
| `ICC` | Intraclass correlation coefficient, ICC(A,1), between the iOS Stage 3 score and the SAS reference score | — (no unit) | number | up to 1 (0.7839–0.9931 in this file) |
| `LowerCI` | Lower limit of the 95% confidence interval of the ICC | — (no unit) | number | up to `ICC` |
| `UpperCI` | Upper limit of the 95% confidence interval of the ICC | — (no unit) | number | `ICC` to 1 |

**How it was produced.** These are ICC(A,1) results (two-way random, absolute agreement, single
measures) for the iOS Stage 3 output (`iOS_HEI2020_Layer2B_Output.csv`) against the SAS reference
(`hei2020_full.csv`), over the 7,121 person-days present in both. They were produced by
`scripts/r/stage3_icc_blandaltman.R` with the irr package, version 0.84.1, in R 4.4.2. The same
script draws the Bland-Altman plots for the total score; the plots are not stored in the
repository.

**Rounding.** Each value is rounded to 4 decimal places. Trailing zeros are not written, so
0.9490 appears as 0.949.

---

## Notes

**(a) Stage 1 has no output file.** The Stage 1 harnesses print their scores to the console and
write no CSV. The Stage 1 results are in Supplementary File S2 of the article.

**(b) The Android and iOS Stage 3 outputs are identical.** The Android Stage 3 output is identical
to the iOS Stage 3 output for all 7,121 person-days. This was checked for this code book: the two
files hold the same 7,121 SEQNs in the same order, all 14 score columns agree in every cell
(maximum absolute difference 0), and the four food-line count columns agree in every row. The
files differ only in their other columns: the iOS file has `Kcal`, and the Android file has
`unmapped_codes`. ICC and Bland-Altman were computed on the iOS output.

**(c) `TOTAL` and the sum of the components.** `TOTAL` is rounded from the unrounded component
scores, so it can differ from the sum of the rounded components by up to 0.03.

**(d) Stage 2 n and Stage 3 n.** The Stage 2 n of 7,122 includes one zero-energy person-day
(SEQN 93792) that has no food lines and so does not appear in Stage 3.

**(e) Reading the CSVs in Python.** Script 5 in the Python notebook reads CSVs with pandas'
default float parser, which can change the last digits of values. To reproduce the comparisons
exactly, read the files with `float_precision='round_trip'`.
