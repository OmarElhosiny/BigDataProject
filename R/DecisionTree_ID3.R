# ============================================================
# Binary Grade Classification using ID3-style Decision Tree
# Dataset: Gaming_Academic_Performance
#
# This script implements ID3 from scratch using:
#   - Entropy
#   - Information Gain
#   - Multiway splits for categorical predictors
#   - Binary threshold splits for numerical predictors
#
# IMPORTANT:
# Uses the shared train_test_split(df) function for the reproducible
# 80/20 split. The ID3 target remains binary: Fail (<60), Pass (>=60).
# Apply the split to the full RDS data before selecting model columns.
# ============================================================

# Automatically switch to project root if working directory is inside R/.
if (basename(getwd()) == "R") {
  setwd("..")
}


# -----------------------------
# 1. Load the cleaned dataset
# -----------------------------

data_path <- "Output/Omar_preprocessing/Gaming_Academic_Performance_cleaned.rds"

if (!file.exists(data_path)) {
  stop(
    "Cannot find ", data_path,
    ". Run this script from the BigDataProject folder, ",
    "or update data_path to the correct location."
  )
}

data <- readRDS(data_path)

cat("Dataset dimensions:", nrow(data), "rows x", ncol(data), "columns\n")


# ---------------------------------------------------
# 2. Define the target and prepare predictor variables
# ---------------------------------------------------

# Binary target: Fail if grades < 60; Pass if grades >= 60.
# Keep this target definition consistent with the original ID3 implementation.
data$grade_level <- factor(
  ifelse(data$grades < 60, "Fail", "Pass"),
  levels = c("Fail", "Pass")
)

# Exclude identifiers, original numeric target, and QA metadata from predictors.
excluded_columns <- c(
  "student_id", "grades", "invalid_addiction_score",
  "grade_above_100", "grade_level"
)
predictor_columns <- setdiff(names(data), excluded_columns)

# Convert character predictors to factors for categorical ID3 splits.
for (column in predictor_columns) {
  if (is.character(data[[column]])) {
    data[[column]] <- factor(data[[column]])
  }
}

if (anyNA(data[, c(predictor_columns, "grade_level"), drop = FALSE])) {
  missing_by_column <- colSums(is.na(data[, c(predictor_columns, "grade_level"), drop = FALSE]))
  print(missing_by_column[missing_by_column > 0])
  stop("Missing values were found in predictors or grade_level. Resolve them before fitting ID3.")
}

cat("Target distribution:\n")
print(table(data$grade_level))
cat("\nPredictors used:\n")
print(predictor_columns)

if ("addiction_score" %in% predictor_columns) {
  negative_count <- sum(data$addiction_score < 0, na.rm = TRUE)
  if (negative_count > 0) {
    warning(negative_count, " negative addiction_score values remain; verify the score definition.")
  }
}

# -----------------------------
# 3. Entropy calculation
# -----------------------------

entropy <- function(class_labels) {
  class_counts <- table(class_labels)
  probabilities <- as.numeric(class_counts) / sum(class_counts)
  probabilities <- probabilities[probabilities > 0]

  -sum(probabilities * log2(probabilities))
}


# ---------------------------------------------
# 4. Information gain for a categorical split
# ---------------------------------------------

categorical_information_gain <- function(data, feature, target) {
  parent_entropy <- entropy(data[[target]])
  groups <- split(data, data[[feature]], drop = TRUE)

  weighted_child_entropy <- sum(vapply(
    groups,
    function(group) {
      (nrow(group) / nrow(data)) * entropy(group[[target]])
    },
    numeric(1)
  ))

  parent_entropy - weighted_child_entropy
}


# ------------------------------------------------
# 5. Find the best threshold for a numeric feature
# ------------------------------------------------

numeric_information_gain <- function(data, feature, target,
                                     min_samples_leaf = 10) {
  x <- data[[feature]]
  y <- data[[target]]

  sorted_values <- sort(unique(x))
  if (length(sorted_values) < 2) {
    return(list(gain = -Inf, threshold = NA_real_))
  }

  # Candidate thresholds are midpoints between adjacent unique values.
  thresholds <- (sorted_values[-1] + sorted_values[-length(sorted_values)]) / 2

  best_gain <- -Inf
  best_threshold <- NA_real_
  parent_entropy <- entropy(y)

  for (threshold in thresholds) {
    left_index <- x <= threshold
    right_index <- x > threshold

    n_left <- sum(left_index)
    n_right <- sum(right_index)

    if (n_left < min_samples_leaf || n_right < min_samples_leaf) {
      next
    }

    child_entropy <-
      (n_left / nrow(data)) * entropy(y[left_index]) +
      (n_right / nrow(data)) * entropy(y[right_index])

    gain <- parent_entropy - child_entropy

    if (gain > best_gain) {
      best_gain <- gain
      best_threshold <- threshold
    }
  }

  list(gain = best_gain, threshold = best_threshold)
}


# -------------------------------------------------------
# 6. Find the best feature and split at the current node
# -------------------------------------------------------

find_best_split <- function(data, features, target,
                            min_samples_leaf = 10) {
  best_split <- list(
    feature = NULL,
    type = NULL,
    gain = -Inf,
    threshold = NA_real_
  )

  for (feature in features) {
    x <- data[[feature]]

    if (is.numeric(x) || is.integer(x)) {
      candidate <- numeric_information_gain(
        data, feature, target, min_samples_leaf
      )

      if (candidate$gain > best_split$gain) {
        best_split <- list(
          feature = feature,
          type = "numeric",
          gain = candidate$gain,
          threshold = candidate$threshold
        )
      }

    } else {
      # Categorical features create one branch per observed category.
      if (length(unique(x)) < 2) {
        next
      }

      gain <- categorical_information_gain(data, feature, target)

      if (gain > best_split$gain) {
        best_split <- list(
          feature = feature,
          type = "categorical",
          gain = gain,
          threshold = NA_real_
        )
      }
    }
  }

  best_split
}


# -------------------------------------
# 7. Recursive ID3 tree construction
# -------------------------------------

majority_class <- function(class_labels) {
  counts <- table(class_labels)
  names(counts)[which.max(counts)]
}

make_leaf <- function(class_labels) {
  list(
    is_leaf = TRUE,
    prediction = majority_class(class_labels),
    samples = length(class_labels),
    class_counts = table(class_labels)
  )
}

build_id3_tree <- function(data, target, features,
                           max_depth = 8,
                           min_samples_split = 20,
                           min_samples_leaf = 10,
                           min_gain = 1e-6,
                           current_depth = 0) {

  labels <- data[[target]]

  # Stop if all observations at this node belong to one class.
  if (length(unique(labels)) == 1) {
    return(make_leaf(labels))
  }

  # Stop conditions to limit tree complexity.
  if (current_depth >= max_depth ||
      nrow(data) < min_samples_split ||
      length(features) == 0) {
    return(make_leaf(labels))
  }

  best_split <- find_best_split(
    data, features, target, min_samples_leaf
  )

  if (is.null(best_split$feature) ||
      !is.finite(best_split$gain) ||
      best_split$gain <= min_gain) {
    return(make_leaf(labels))
  }

  node <- list(
    is_leaf = FALSE,
    prediction = majority_class(labels),
    samples = nrow(data),
    class_counts = table(labels),
    feature = best_split$feature,
    split_type = best_split$type,
    information_gain = best_split$gain,
    threshold = best_split$threshold,
    children = list()
  )

  feature <- best_split$feature

  if (best_split$type == "numeric") {
    threshold <- best_split$threshold

    left_data <- data[data[[feature]] <= threshold, , drop = FALSE]
    right_data <- data[data[[feature]] > threshold, , drop = FALSE]

    # Numeric variables may be used again deeper in the tree,
    # with a different threshold in the smaller subset.
    child_features <- features

    node$children[["<="]] <- build_id3_tree(
      left_data, target, child_features,
      max_depth, min_samples_split, min_samples_leaf,
      min_gain, current_depth + 1
    )

    node$children[[">"]] <- build_id3_tree(
      right_data, target, child_features,
      max_depth, min_samples_split, min_samples_leaf,
      min_gain, current_depth + 1
    )

  } else {
    # A categorical feature is removed after it is used on this path.
    child_features <- setdiff(features, feature)
    categories <- unique(as.character(data[[feature]]))

    for (category in categories) {
      child_data <- data[
        as.character(data[[feature]]) == category,
        ,
        drop = FALSE
      ]

      node$children[[category]] <- build_id3_tree(
        child_data, target, child_features,
        max_depth, min_samples_split, min_samples_leaf,
        min_gain, current_depth + 1
      )
    }
  }

  node
}


# -------------------------------------
# 8. Predict using the constructed tree
# -------------------------------------

predict_one_id3 <- function(tree, observation) {
  if (tree$is_leaf) {
    return(tree$prediction)
  }

  feature <- tree$feature
  value <- observation[[feature]]

  if (tree$split_type == "numeric") {
    branch <- if (value <= tree$threshold) "<=" else ">"
  } else {
    branch <- as.character(value)
  }

  # If a category was not observed during training, use
  # the majority class at the current node.
  if (is.null(tree$children[[branch]])) {
    return(tree$prediction)
  }

  predict_one_id3(tree$children[[branch]], observation)
}

predict_id3 <- function(tree, new_data) {
  predictions <- vapply(
    seq_len(nrow(new_data)),
    function(i) {
      predict_one_id3(tree, new_data[i, , drop = FALSE])
    },
    character(1)
  )

  factor(predictions, levels = names(tree$class_counts))
}


# -------------------------------------
# 9. Print the tree in readable form
# -------------------------------------

print_id3_tree <- function(tree, indent = "") {
  if (tree$is_leaf) {
    cat(
      indent, "Predict: ", tree$prediction,
      " (n = ", tree$samples, ")\n",
      sep = ""
    )
    return(invisible(NULL))
  }

  cat(
    indent, "[", tree$feature, "]",
    " | Information gain = ",
    round(tree$information_gain, 5), "\n",
    sep = ""
  )

  if (tree$split_type == "numeric") {
    cat(indent, "  <= ", round(tree$threshold, 4), ":\n", sep = "")
    print_id3_tree(tree$children[["<="]], paste0(indent, "    "))

    cat(indent, "  > ", round(tree$threshold, 4), ":\n", sep = "")
    print_id3_tree(tree$children[[">"]], paste0(indent, "    "))

  } else {
    for (category in names(tree$children)) {
      cat(indent, "  = ", category, ":\n", sep = "")
      print_id3_tree(
        tree$children[[category]],
        paste0(indent, "    ")
      )
    }
  }

  invisible(NULL)
}


# ============================================================
# 10. Shared reproducible train/test split and model evaluation
# ============================================================

# Use the shared split function
split_function_candidates <- c("train_test_split.R", file.path("R", "train_test_split.R"))
split_function_path <- split_function_candidates[file.exists(split_function_candidates)][1]

if (is.na(split_function_path)) {
  stop(
    "Cannot find train_test_split.R. Place it in the project root or the R/ directory."
  )
}

source(split_function_path)

if (!exists("train_test_split", mode = "function")) {
  stop("train_test_split.R was sourced, but it does not define train_test_split(df).")
}

# Split the full data frame before selecting predictors/target
split_data <- train_test_split(data)
train_data <- split_data$train[, c(predictor_columns, "grade_level"), drop = FALSE]
test_data <- split_data$test[, c(predictor_columns, "grade_level"), drop = FALSE]

cat("\nTraining rows:", nrow(train_data), "| Test rows:", nrow(test_data), "\n")
cat("Training class proportions:\n")
print(prop.table(table(train_data$grade_level)))
cat("Test class proportions:\n")
print(prop.table(table(test_data$grade_level)))

id3_tree <- build_id3_tree(
  data = train_data,
  target = "grade_level",
  features = predictor_columns,
  max_depth = 8,
  min_samples_split = 20,
  min_samples_leaf = 10,
  min_gain = 1e-6
)

cat("\nID3 decision tree trained on training data:\n")
print_id3_tree(id3_tree)

test_predictions <- predict_id3(
  id3_tree,
  test_data[, predictor_columns, drop = FALSE]
)
class_levels <- levels(data$grade_level)
actual <- factor(test_data$grade_level, levels = class_levels)
predicted <- factor(test_predictions, levels = class_levels)
confusion_matrix <- table(Actual = actual, Predicted = predicted)

cat("\nTest-set confusion matrix (rows = actual, columns = predicted):\n")
print(confusion_matrix)

calculate_class_metrics <- function(confusion, positive_class) {
  tp <- confusion[positive_class, positive_class]
  fp <- sum(confusion[, positive_class]) - tp
  fn <- sum(confusion[positive_class, ]) - tp
  precision <- if ((tp + fp) == 0) NA_real_ else tp / (tp + fp)
  recall <- if ((tp + fn) == 0) NA_real_ else tp / (tp + fn)
  f1 <- if (is.na(precision) || is.na(recall) || precision + recall == 0) {
    NA_real_
  } else {
    2 * precision * recall / (precision + recall)
  }
  data.frame(Class = positive_class, Precision = precision, Recall = recall, F1 = f1)
}

accuracy <- sum(diag(confusion_matrix)) / sum(confusion_matrix)
class_metrics <- do.call(rbind, lapply(class_levels, function(cl) {
  calculate_class_metrics(confusion_matrix, cl)
}))
macro_metrics <- data.frame(
  Macro_Precision = mean(class_metrics$Precision, na.rm = TRUE),
  Macro_Recall = mean(class_metrics$Recall, na.rm = TRUE),
  Macro_F1 = mean(class_metrics$F1, na.rm = TRUE)
)

cat("\nTest-set accuracy:", round(accuracy, 4), "\n")
cat("\nPer-class precision, recall and F1 (one-vs-rest):\n")
print(class_metrics, row.names = FALSE)
cat("\nMacro-averaged metrics:\n")
print(macro_metrics, row.names = FALSE)

# Save outputs under the owner's dedicated folder from the team template.
tree_output_dir <- file.path("Output", "Ahmed_Classification")
dir.create(tree_output_dir, recursive = TRUE, showWarnings = FALSE)
write.csv(as.data.frame.matrix(confusion_matrix),
          file.path(tree_output_dir, "id3_confusion_matrix.csv"), row.names = TRUE)
write.csv(class_metrics, file.path(tree_output_dir, "id3_class_metrics.csv"), row.names = FALSE)
write.csv(macro_metrics, file.path(tree_output_dir, "id3_macro_metrics.csv"), row.names = FALSE)
write.csv(data.frame(Actual = actual, Predicted = predicted),
          file.path(tree_output_dir, "id3_test_predictions.csv"), row.names = FALSE)
write.csv(data.frame(Accuracy = accuracy),
          file.path(tree_output_dir, "id3_overall_metrics.csv"), row.names = FALSE)
cat("\nID3 outputs saved in:", tree_output_dir, "\n")

# ============================================================
# 11. Visualize and save a readable summary of the ID3 tree
# ============================================================

# The complete trained tree can contain hundreds of terminal nodes.
# Plotting all of them on one page makes labels overlap. The visualization
# therefore shows only the first few levels, while preserving the full
# trained tree and its predictions for evaluation.

make_plot_tree <- function(tree, current_depth = 0, max_plot_depth = 3) {
  if (tree$is_leaf || current_depth >= max_plot_depth) {
    return(list(
      is_leaf = TRUE,
      prediction = tree$prediction,
      samples = tree$samples,
      was_collapsed = !tree$is_leaf
    ))
  }

  plot_node <- tree
  plot_node$children <- lapply(
    tree$children,
    make_plot_tree,
    current_depth = current_depth + 1,
    max_plot_depth = max_plot_depth
  )
  plot_node
}

plot_id3_tree <- function(tree, file = NULL, max_plot_depth = 3,
                          width = 2400, height = 1500, cex = 0.9) {
  plot_tree <- make_plot_tree(tree, max_plot_depth = max_plot_depth)
  node_map <- new.env(parent = emptyenv())
  leaf_counter <- 0L

  # Store each node's position. Leaves are evenly spaced; parent nodes
  # are centered over their children.
  assign_positions <- function(node, path = "root", depth = 0) {
    if (node$is_leaf) {
      leaf_counter <<- leaf_counter + 1L
      node_map[[path]] <- list(node = node, x = leaf_counter, y = -depth)
      return(leaf_counter)
    }

    child_x <- numeric(length(node$children))
    branches <- names(node$children)
    for (i in seq_along(node$children)) {
      child_path <- paste(path, branches[i], sep = "/")
      child_x[i] <- assign_positions(node$children[[i]], child_path, depth + 1)
    }

    center <- mean(child_x)
    node_map[[path]] <- list(node = node, x = center, y = -depth)
    center
  }

  assign_positions(plot_tree)
  paths <- ls(node_map)
  nodes <- lapply(paths, function(path) node_map[[path]])
  max_x <- max(vapply(nodes, `[[`, numeric(1), "x"))
  max_depth <- max(vapply(nodes, function(item) -item$y, numeric(1)))

  draw_plot <- function() {
    old_par <- par(no.readonly = TRUE)
    on.exit(par(old_par))
    par(mar = c(2, 1, 4, 1), xpd = NA)

    plot(
      NA,
      xlim = c(0.4, max(1.6, max_x + 0.6)),
      ylim = c(-max_depth - 0.65, 0.65),
      xaxt = "n", yaxt = "n", xlab = "", ylab = "", bty = "n",
      main = paste0("ID3 Decision Tree — First ", max_plot_depth, " Levels"),
      cex.main = 1.4
    )

    draw_edges <- function(node, path = "root") {
      if (node$is_leaf) return(invisible(NULL))
      parent <- node_map[[path]]
      branches <- names(node$children)

      for (branch in branches) {
        child_path <- paste(path, branch, sep = "/")
        child <- node_map[[child_path]]
        segments(parent$x, parent$y - 0.13, child$x, child$y + 0.13,
                 col = "gray45", lwd = 1.2)

        branch_label <- if (node$split_type == "numeric") {
          if (branch == "<=") paste0("<= ", signif(node$threshold, 4))
          else paste0("> ", signif(node$threshold, 4))
        } else {
          branch
        }

        mid_x <- (parent$x + child$x) / 2
        mid_y <- (parent$y + child$y) / 2
        text(mid_x, mid_y + 0.13, labels = branch_label,
             cex = cex * 0.72, col = "gray25")
        draw_edges(node$children[[branch]], child_path)
      }
      invisible(NULL)
    }

    draw_edges(plot_tree)

    for (path in paths) {
      item <- node_map[[path]]
      node <- item$node

      if (node$is_leaf) {
        label <- if (isTRUE(node$was_collapsed)) {
          paste0("Majority: ", node$prediction, "\n(n=", node$samples, ")\nsubtree hidden")
        } else {
          paste0("Predict: ", node$prediction, "\n(n=", node$samples, ")")
        }
        rect(item$x - 0.42, item$y - 0.22, item$x + 0.42, item$y + 0.22,
             col = "lightgreen", border = "darkgreen", lwd = 1.2)
      } else {
        label <- if (node$split_type == "numeric") {
          paste0(node$feature, "\nthreshold: ", signif(node$threshold, 4))
        } else {
          paste0(node$feature, "\ncategorical split")
        }
        rect(item$x - 0.48, item$y - 0.22, item$x + 0.48, item$y + 0.22,
             col = "lightblue", border = "steelblue4", lwd = 1.2)
      }

      text(item$x, item$y, labels = label, cex = cex, font = 2)
    }
  }

  if (is.null(file)) {
    draw_plot()
  } else {
    png(file, width = width, height = height, res = 180)
    draw_plot()
    dev.off()
    cat("Readable decision-tree visualization saved to:", file, "\n")
  }

  invisible(NULL)
}

# Save a readable top-level view. The full tree remains unchanged in id3_tree.
tree_output_dir <- file.path("Output", "Ahmed_Classification")
dir.create(tree_output_dir, recursive = TRUE, showWarnings = FALSE)
tree_plot_path <- file.path(tree_output_dir, "id3_decision_tree.png")

plot_id3_tree(
  id3_tree,
  file = tree_plot_path,
  max_plot_depth = 3
)

# Display the same readable view in the RStudio Plots pane.
plot_id3_tree(id3_tree, max_plot_depth = 3)

