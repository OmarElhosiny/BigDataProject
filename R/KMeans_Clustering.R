# Automatically switch to project root if working directory is inside R/
if (basename(getwd()) == "R") {
  setwd("..")
}

library(ggplot2)
if (!requireNamespace("cluster", quietly = TRUE)) {
  stop("Package 'cluster' is required for silhouette validation. Install it with install.packages('cluster').")
}

out_dir <- "Output/Ahmed_Classification"
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

data_path <- "Output/Omar_preprocessing/Gaming_Academic_Performance_cleaned.rds"
if (!file.exists(data_path)) {
  stop("Cannot find ", data_path, ". Run from the project root or update data_path.")
}

df <- readRDS(data_path)

# Cluster on numerical student-habit/behavior features only.
# Exclude grades/grade_level and identifiers to avoid clustering on
# the outcome or arbitrary ID values.
preferred_features <- c(
  "gaming_hours", "study_hours", "sleep_hours",
  "attendance", "reaction_time_ms", "addiction_score"
)
cluster_features <- intersect(preferred_features, names(df))
missing_features <- setdiff(preferred_features, names(df))
if (length(missing_features) > 0) {
  warning("These preferred clustering features were not found and will be skipped: ",
          paste(missing_features, collapse = ", "))
}
if (length(cluster_features) < 2) {
  stop("At least two preferred numeric clustering features must be present.")
}

# Ensure selected features are numeric.
not_numeric <- cluster_features[!vapply(df[cluster_features], is.numeric, logical(1))]
if (length(not_numeric) > 0) {
  stop("These selected clustering features are not numeric: ",
       paste(not_numeric, collapse = ", "))
}

cluster_data <- df[, cluster_features, drop = FALSE]
complete_rows <- complete.cases(cluster_data)
if (any(!complete_rows)) {
  warning(sum(!complete_rows), " rows with missing clustering values were excluded.")
}
cluster_data <- cluster_data[complete_rows, , drop = FALSE]

# Remove zero-variance columns before scaling.
nonzero_variance <- vapply(cluster_data, function(x) sd(x) > 0, logical(1))
cluster_data <- cluster_data[, nonzero_variance, drop = FALSE]
cluster_features <- names(cluster_data)
if (ncol(cluster_data) < 2) {
  stop("Fewer than two non-constant numeric features remain for clustering.")
}

scaled_data <- scale(cluster_data)
if (any(!is.finite(scaled_data))) {
  stop("Non-finite values found after scaling. Inspect the selected features.")
}

cat("Rows included in K-Means:", nrow(scaled_data), "\n")
cat("Features used:\n")
print(cluster_features)

# Elbow method plus average silhouette validation.
# Silhouette is calculated on a reproducible sample to avoid a full
# pairwise distance matrix for the entire dataset.
max_k <- min(10, nrow(scaled_data) - 1)
if (max_k < 2) stop("Not enough complete rows to calculate clustering diagnostics.")

set.seed(42)
wss <- numeric(max_k)
for (k in seq_len(max_k)) {
  fit <- kmeans(scaled_data, centers = k, nstart = 25, iter.max = 100)
  wss[k] <- fit$tot.withinss
}
elbow_df <- data.frame(K = seq_len(max_k), Total_Within_SS = wss)
elbow_plot <- ggplot(elbow_df, aes(x = K, y = Total_Within_SS)) +
  geom_line() + geom_point(size = 2) +
  scale_x_continuous(breaks = seq_len(max_k)) +
  labs(title = "K-Means Elbow Method",
       subtitle = "Look for the point where reduction in within-cluster variation slows",
       x = "Number of clusters (K)", y = "Total within-cluster sum of squares") +
  theme_minimal()
ggsave(file.path(out_dir, "kmeans_elbow_plot.png"), elbow_plot,
       width = 8, height = 5, dpi = 300)
print(elbow_plot)
write.csv(elbow_df, file.path(out_dir, "kmeans_elbow_values.csv"), row.names = FALSE)

# Silhouette comparison on up to 1,500 sampled rows, using the same
# sample for every candidate K to make comparisons consistent.
set.seed(42)
silhouette_n <- min(1500, nrow(scaled_data))
silhouette_idx <- sort(sample(seq_len(nrow(scaled_data)), silhouette_n))
silhouette_data <- scaled_data[silhouette_idx, , drop = FALSE]
k_candidates <- 2:min(8, max_k)
silhouette_results <- lapply(k_candidates, function(k) {
  set.seed(42 + k)
  fit_sample <- kmeans(silhouette_data, centers = k,
                       nstart = 25, iter.max = 100)
  sil <- cluster::silhouette(fit_sample$cluster, dist(silhouette_data))
  data.frame(K = k, Average_Silhouette_Width = mean(sil[, "sil_width"]))
})
silhouette_df <- do.call(rbind, silhouette_results)
write.csv(silhouette_df,
          file.path(out_dir, "kmeans_silhouette_comparison.csv"), row.names = FALSE)

# Choose the K with the highest sampled average silhouette width.
selected_k <- silhouette_df$K[which.max(silhouette_df$Average_Silhouette_Width)]
silhouette_plot <- ggplot(silhouette_df,
                          aes(x = K, y = Average_Silhouette_Width)) +
  geom_line() + geom_point(size = 2) +
  scale_x_continuous(breaks = silhouette_df$K) +
  labs(title = "K-Means Silhouette Comparison",
       x = "Number of clusters (K)", y = "Average silhouette width") +
  theme_minimal()
ggsave(file.path(out_dir, "kmeans_silhouette_plot.png"), silhouette_plot,
       width = 8, height = 5, dpi = 300)
print(silhouette_plot)
cat("\nSelected K based on sampled average silhouette width:", selected_k, "\n")

set.seed(42)
final_kmeans <- kmeans(scaled_data, centers = selected_k,
                       nstart = 50, iter.max = 100)

# Keep original row numbers so cluster assignments can be traced back to df.
cluster_assignments <- data.frame(
  original_row = which(complete_rows),
  cluster = factor(final_kmeans$cluster),
  df[which(complete_rows), cluster_features, drop = FALSE],
  check.names = FALSE
)
write.csv(cluster_assignments,
          file.path(out_dir, "kmeans_cluster_assignments.csv"),
          row.names = FALSE)

# Cluster profiles are means in the original feature units, not scaled units.
cluster_profiles <- aggregate(
  cluster_data,
  by = list(cluster = factor(final_kmeans$cluster)),
  FUN = mean
)
write.csv(cluster_profiles,
          file.path(out_dir, "kmeans_cluster_profiles.csv"),
          row.names = FALSE)

cat("\nK-Means completed with K =", selected_k, "\n")
cat("Cluster sizes:\n")
print(final_kmeans$size)
cat("\nCluster profiles (feature means in original units):\n")
print(cluster_profiles)
cat("\nK-Means outputs saved in:", out_dir, "\n")


# PCA visualization of the final clusters (2D projection only).
pca_fit <- prcomp(scaled_data, center = FALSE, scale. = FALSE)
pca_df <- data.frame(
  PC1 = pca_fit$x[, 1],
  PC2 = if (ncol(pca_fit$x) >= 2) pca_fit$x[, 2] else rep(0, nrow(pca_fit$x)),
  cluster = factor(final_kmeans$cluster)
)
pca_plot <- ggplot(pca_df, aes(x = PC1, y = PC2, color = cluster)) +
  geom_point(alpha = 0.65, size = 1.3) +
  labs(title = paste0("K-Means Clusters (K = ", selected_k, ")"),
       subtitle = "First two principal components; visualization only",
       x = "Principal Component 1", y = "Principal Component 2",
       color = "Cluster") +
  theme_minimal()
ggsave(file.path(out_dir, "kmeans_pca_clusters.png"), pca_plot,
       width = 8, height = 6, dpi = 300)
print(pca_plot)
cat("PCA cluster visualization saved to:",
    file.path(out_dir, "kmeans_pca_clusters.png"), "\n")
