library(caret)
library(dplyr)
library(ggplot2)
library(glmnet)
library(pROC)
library(randomForest)
library(readr)
library(scales)

source("R/prepare_data.R")

dir.create("assets/figures", recursive = TRUE, showWarnings = FALSE)
dir.create("outputs/tables", recursive = TRUE, showWarnings = FALSE)

set.seed(123)
adult <- prepare_adult_income_data()

train_idx <- sample(seq_len(nrow(adult)), size = floor(0.8 * nrow(adult)))
train_data <- adult[train_idx, ]
test_data <- adult[-train_idx, ]
matrix_data <- make_model_matrix(train_data, test_data)

income_mix <- adult |>
  count(income_flag, name = "people") |>
  mutate(
    income_segment = if_else(income_flag == 1, ">50K", "<=50K"),
    share = people / sum(people)
  )

p_income <- ggplot(income_mix, aes(income_segment, share, fill = income_segment)) +
  geom_col(width = 0.55, show.legend = FALSE) +
  geom_text(aes(label = percent(share, accuracy = 0.1)), vjust = -0.4) +
  scale_y_continuous(labels = percent, limits = c(0, 0.85)) +
  scale_fill_manual(values = c("<=50K" = "#456990", ">50K" = "#F45B69")) +
  labs(
    title = "Income Opportunity Baseline",
    subtitle = "Share of adults by income segment",
    x = NULL,
    y = "Share of population"
  ) +
  theme_minimal(base_size = 12)
ggsave("assets/figures/income_baseline.png", p_income, width = 7, height = 4.5, dpi = 160)

occupation_mix <- adult |>
  group_by(occupation) |>
  summarise(
    population = n(),
    high_income_rate = mean(income_flag),
    .groups = "drop"
  ) |>
  filter(population >= 200) |>
  arrange(desc(high_income_rate)) |>
  slice_head(n = 12)

p_occupation <- ggplot(
  occupation_mix,
  aes(reorder(occupation, high_income_rate), high_income_rate)
) +
  geom_col(fill = "#49A078") +
  coord_flip() +
  scale_y_continuous(labels = percent) +
  labs(
    title = "Opportunity Concentration by Occupation",
    subtitle = "High-income rate among occupation groups with at least 200 records",
    x = NULL,
    y = "High-income rate"
  ) +
  theme_minimal(base_size = 12)
ggsave("assets/figures/occupation_opportunity.png", p_occupation, width = 8, height = 5, dpi = 160)

logit_model <- glm(income_flag ~ ., data = train_data, family = binomial)
logit_probs <- predict(logit_model, newdata = test_data, type = "response")

lasso_cv <- cv.glmnet(
  matrix_data$x_train,
  matrix_data$y_train,
  alpha = 1,
  family = "binomial",
  standardize = FALSE
)
lasso_model <- glmnet(
  matrix_data$x_train,
  matrix_data$y_train,
  alpha = 1,
  family = "binomial",
  lambda = lasso_cv$lambda.1se,
  standardize = FALSE
)
lasso_probs <- as.numeric(predict(lasso_model, newx = matrix_data$x_test, type = "response"))

rf_model <- randomForest(
  as.factor(income_flag) ~ .,
  data = train_data,
  ntree = 300,
  mtry = floor(sqrt(ncol(train_data) - 1)),
  importance = TRUE
)
rf_probs <- predict(rf_model, newdata = test_data, type = "prob")[, 2]

model_summary <- tibble(
  model = c("Logistic Regression", "LASSO Logistic Regression", "Random Forest"),
  roc_auc = c(
    as.numeric(auc(roc(matrix_data$y_test, logit_probs, quiet = TRUE))),
    as.numeric(auc(roc(matrix_data$y_test, lasso_probs, quiet = TRUE))),
    as.numeric(auc(roc(matrix_data$y_test, rf_probs, quiet = TRUE)))
  ),
  accuracy = c(
    mean(if_else(logit_probs >= 0.5, 1, 0) == matrix_data$y_test),
    mean(if_else(lasso_probs >= 0.5, 1, 0) == matrix_data$y_test),
    mean(if_else(rf_probs >= 0.5, 1, 0) == matrix_data$y_test)
  )
) |>
  arrange(desc(roc_auc))

write_csv(model_summary, "outputs/tables/model_summary.csv")

importance_df <- importance(rf_model) |>
  as.data.frame() |>
  tibble::rownames_to_column("feature") |>
  arrange(desc(MeanDecreaseGini)) |>
  slice_head(n = 12)

write_csv(importance_df, "outputs/tables/feature_importance.csv")

p_importance <- ggplot(
  importance_df,
  aes(reorder(feature, MeanDecreaseGini), MeanDecreaseGini)
) +
  geom_col(fill = "#F9A03F") +
  coord_flip() +
  labs(
    title = "Top Predictive Signals",
    subtitle = "Random forest feature importance",
    x = NULL,
    y = "Mean decrease in Gini"
  ) +
  theme_minimal(base_size = 12)
ggsave("assets/figures/feature_importance.png", p_importance, width = 8, height = 5, dpi = 160)

print(model_summary)
