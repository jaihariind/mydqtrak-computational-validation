install.packages(c("irr", "ggplot2", "dplyr", "readr"))
library(irr)
library(ggplot2)
library(dplyr)
library(readr)

# ============================================================
# STEP 1: Load files — UPDATE THESE PATHS
# ============================================================
ios <- read_csv("C:/Users/Public/Documents/iOS_HEI2020_Layer2B_Output.csv")
sas <- read_csv("C:/Users/Public/Documents/hei2020_full.csv")

cat("iOS rows:", nrow(ios), "\n")
cat("SAS rows:", nrow(sas), "\n")

# ============================================================
# STEP 2: Align to common SEQNs
# ============================================================
common_seqn <- intersect(ios$SEQN, sas$SEQN)
cat("Common SEQNs:", length(common_seqn), "\n")

ios <- ios %>% filter(SEQN %in% common_seqn) %>% arrange(SEQN)
sas <- sas %>% filter(SEQN %in% common_seqn) %>% arrange(SEQN)

# Map SAS columns to app columns
col_map <- data.frame(
    app = c("TotalFruit","WholeFruit","TotalVeg","GreensBeans","TotalProtein",
            "SeaPlantPro","WholeGrain","Dairy","FattyAcid","RefinedGrain",
            "Sodium","AddedSugar","SatFat","TOTAL"),
    sas = c("HEI2020_TOTALFRUIT","HEI2020_WHOLEFRUIT","HEI2020_TOTALVEG",
            "HEI2020_GREEN_AND_BEAN","HEI2020_TOTPROT","HEI2020_SEAPLANT_PROT",
            "HEI2020_WHOLEGRAIN","HEI2020_TOTALDAIRY","HEI2020_FATTYACID",
            "HEI2020_REFINEDGRAIN","HEI2020_SODIUM","HEI2020_ADDSUG",
            "HEI2020_SFAT","HEI2020_TOTAL_SCORE")
)

# ============================================================
# STEP 3: Get mapping status from iOS output
# ============================================================
# Adjust column names based on your iOS output
if ("NotFound" %in% colnames(ios)) {
    ios$mapping_status <- ifelse(ios$NotFound == 0, "Fully Mapped", "Partial")
} else if ("n_foods_not_found" %in% colnames(ios)) {
    ios$mapping_status <- ifelse(ios$n_foods_not_found == 0, "Fully Mapped", "Partial")
}

cat("Fully Mapped:", sum(ios$mapping_status == "Fully Mapped"), "\n")
cat("Partial:", sum(ios$mapping_status == "Partial"), "\n")

# ============================================================
# STEP 4: ICC for Total Score
# ============================================================
cat("\n========== ICC ANALYSIS ==========\n")
# Overall
icc_data_all <- data.frame(
    app = ios$TOTAL,
    sas = sas$HEI2020_TOTAL_SCORE
)
icc_all <- icc(icc_data_all, model="twoway", type="agreement", unit="single")
cat("\nICC Total Score (All, n=", nrow(icc_data_all), "):\n")
print(icc_all)

# Fully mapped
idx_full <- ios$mapping_status == "Fully Mapped"
icc_data_full <- data.frame(
    app = ios$TOTAL[idx_full],
    sas = sas$HEI2020_TOTAL_SCORE[idx_full]
)
icc_full <- icc(icc_data_full, model="twoway", type="agreement", unit="single")
cat("\nICC Total Score (Fully Mapped, n=", nrow(icc_data_full), "):\n")
print(icc_full)

# Partial
idx_partial <- ios$mapping_status == "Partial"
icc_data_partial <- data.frame(
    app = ios$TOTAL[idx_partial],
    sas = sas$HEI2020_TOTAL_SCORE[idx_partial]
)
icc_partial <- icc(icc_data_partial, model="twoway", type="agreement", unit="single")
cat("\nICC Total Score (Partial, n=", nrow(icc_data_partial), "):\n")
print(icc_partial)

# ============================================================
# STEP 5: ICC for each component
# ============================================================
cat("\n========== COMPONENT ICC ==========\n")
icc_results <- data.frame(
    Component = character(),
    ICC = numeric(),
    LowerCI = numeric(),
    UpperCI = numeric(),
    stringsAsFactors = FALSE
)

for (i in 1:nrow(col_map)) {
    comp_data <- data.frame(
        app = ios[[col_map$app[i]]],
        sas = sas[[col_map$sas[i]]]
    )
    comp_icc <- icc(comp_data, model="twoway", type="agreement", unit="single")
    icc_results <- rbind(icc_results, data.frame(
        Component = col_map$app[i],
        ICC = round(comp_icc$value, 4),
        LowerCI = round(comp_icc$lbound, 4),
        UpperCI = round(comp_icc$ubound, 4)
    ))
    cat(col_map$app[i], ": ICC =", round(comp_icc$value, 4),
        "(", round(comp_icc$lbound, 4), "-", round(comp_icc$ubound, 4), ")\n")
}

# ============================================================
# STEP 6: Bland-Altman Plot — Total Score (All)
# ============================================================
cat("\n========== BLAND-ALTMAN ==========\n")
ba_data <- data.frame(
    mean_score = (ios$TOTAL + sas$HEI2020_TOTAL_SCORE) / 2,
    diff = ios$TOTAL - sas$HEI2020_TOTAL_SCORE,
    status = ios$mapping_status
)

mean_diff <- mean(ba_data$diff)
sd_diff <- sd(ba_data$diff)
upper_loa <- mean_diff + 1.96 * sd_diff
lower_loa <- mean_diff - 1.96 * sd_diff

cat("Mean diff:", round(mean_diff, 4), "\n")
cat("SD:", round(sd_diff, 4), "\n")
cat("Upper LoA:", round(upper_loa, 4), "\n")
cat("Lower LoA:", round(lower_loa, 4), "\n")

# Plot 1: All person-days
p1 <- ggplot(ba_data, aes(x = mean_score, y = diff)) +
    geom_point(alpha = 0.3, size = 0.8, color = "steelblue") +
    geom_hline(yintercept = mean_diff, color = "red", linewidth = 0.8) +
    geom_hline(yintercept = upper_loa, color = "red", linetype = "dashed", linewidth = 0.6) +
    geom_hline(yintercept = lower_loa, color = "red", linetype = "dashed", linewidth = 0.6) +
    geom_hline(yintercept = 5, color = "darkgreen", linetype = "dotted", linewidth = 0.6) +
    geom_hline(yintercept = -5, color = "darkgreen", linetype = "dotted", linewidth = 0.6) +
    labs(
        title = "Bland-Altman: Total HEI-2020 Score (All Person-Days, n=7,121)",
        x = "Mean of App and SAS Total Score",
        y = "Difference (App - SAS)",
        caption = paste0("Mean diff = ", round(mean_diff, 2),
                         ", 95% LoA = ", round(lower_loa, 2), " to ", round(upper_loa, 2),
                         "\nGreen dotted lines = ±5 point reference")
    ) +
    theme_minimal(base_size = 12) +
    theme(plot.title = element_text(face = "bold", size = 13))

ggsave("BlandAltman_TotalScore_All.png", p1, width = 10, height = 6, dpi = 300)
cat("Saved: BlandAltman_TotalScore_All.png\n")

# Plot 2: Stratified by mapping status
p2 <- ggplot(ba_data, aes(x = mean_score, y = diff, color = status)) +
    geom_point(alpha = 0.3, size = 0.8) +
    geom_hline(yintercept = mean_diff, color = "red", linewidth = 0.8) +
    geom_hline(yintercept = upper_loa, color = "red", linetype = "dashed", linewidth = 0.6) +
    geom_hline(yintercept = lower_loa, color = "red", linetype = "dashed", linewidth = 0.6) +
    geom_hline(yintercept = 5, color = "darkgreen", linetype = "dotted", linewidth = 0.6) +
    geom_hline(yintercept = -5, color = "darkgreen", linetype = "dotted", linewidth = 0.6) +
    scale_color_manual(values = c("Fully Mapped" = "steelblue", "Partial" = "orange")) +
    labs(
        title = "Bland-Altman: Total HEI-2020 Score (Stratified by Mapping Status)",
        x = "Mean of App and SAS Total Score",
        y = "Difference (App - SAS)",
        color = "Mapping Status",
        caption = paste0("Mean diff = ", round(mean_diff, 2),
                         ", 95% LoA = ", round(lower_loa, 2), " to ", round(upper_loa, 2))
    ) +
    theme_minimal(base_size = 12) +
    theme(plot.title = element_text(face = "bold", size = 13))

ggsave("BlandAltman_TotalScore_Stratified.png", p2, width = 10, height = 6, dpi = 300)
cat("Saved: BlandAltman_TotalScore_Stratified.png\n")
# Plot 3: Fully mapped only
ba_full <- ba_data %>% filter(status == "Fully Mapped")
mean_diff_full <- mean(ba_full$diff)
sd_diff_full <- sd(ba_full$diff)

p3 <- ggplot(ba_full, aes(x = mean_score, y = diff)) +
    geom_point(alpha = 0.3, size = 0.8, color = "steelblue") +
    geom_hline(yintercept = mean_diff_full, color = "red", linewidth = 0.8) +
    geom_hline(yintercept = mean_diff_full + 1.96 * sd_diff_full, color = "red", linetype = "dashed") +
    geom_hline(yintercept = mean_diff_full - 1.96 * sd_diff_full, color = "red", linetype = "dashed") +
    labs(
        title = paste0("Bland-Altman: Total Score (Fully Mapped Only, n=", nrow(ba_full), ")"),
        x = "Mean of App and SAS Total Score",
        y = "Difference (App - SAS)",
        caption = paste0("Mean diff = ", round(mean_diff_full, 2),
                         ", 95% LoA = ", round(mean_diff_full - 1.96*sd_diff_full, 2),
                         " to ", round(mean_diff_full + 1.96*sd_diff_full, 2))
    ) +
    theme_minimal(base_size = 12) +
    theme(plot.title = element_text(face = "bold", size = 13))

ggsave("BlandAltman_TotalScore_FullyMapped.png", p3, width = 10, height = 6, dpi = 300)
cat("Saved: BlandAltman_TotalScore_FullyMapped.png\n")
# ============================================================
# STEP 7: Save ICC results
# ============================================================
write_csv(icc_results, "ICC_Component_Results.csv")
cat("\nSaved: ICC_Component_Results.csv\n")
 

# ============================================================
# STEP 8: Session info
# ============================================================
cat("\n========== SESSION INFO ==========\n")
sessionInfo()
