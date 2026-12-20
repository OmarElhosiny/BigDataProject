train_test_split <- function(df) {
  set.seed(42)
  n <- nrow(df)
  train_idx <- sample(1:n, size = floor(0.8 * n))

  list(train = df[train_idx, ],
       test = df[-train_idx, ])
}
