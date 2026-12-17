#!/bin/env Rscript
setwd("/home/richel/GitHubs/bastani_et_al_2025_data")
# Analyses data from https://github.com/obastani/GenAICanHarmLearning

get_raw_data <- function(
    repo_folder = "~/GitHubs/bastani_et_al_2025_data",
    data_relative_path = "main_regressions/final_data.csv"
) {

  data_full_path <- paste0(repo_folder, "/", data_relative_path)
  readr::read_csv(data_full_path, show_col_types = FALSE)
}
testthat::expect_no_error(get_raw_data())

#' Assume the multiple coding for the treatment arms
#' match my expectation
check_data <- function() {
  t <- get_raw_data()
  are_vanilla <- t$`Treatment arm` == "vanilla"
  are_augmented <- t$`Treatment arm` == "augmented"
  are_control <- t$`Treatment arm` == "control"
  are_gtp_base <- t$GPTBase == 1
  are_gtp_tutor <- t$GPTTutor == 1
  are_no_ai <- t$GPTBase == 0 & t$GPTTutor == 0
  testthat::expect_equal(are_vanilla, are_gtp_base)
  testthat::expect_equal(are_augmented, are_gtp_tutor)
  testthat::expect_equal(are_control, are_no_ai)
}
testthat::expect_no_error(check_data())

get_grades_wide <- function(exclude_honors = TRUE) {
  grades_wide <- get_raw_data() |> dplyr::select(`Treatment arm`, gpa_prev, Part2Tot, Part3Tot, Honors)
  names(grades_wide) <- c("treatment", "grade_1", "grade_2", "grade_3", "honors")

  if (exclude_honors) grades_wide <- grades_wide |> dplyr::filter(honors == 0)

  grades_wide |> dplyr::select(treatment, grade_1, grade_2, grade_3)
}
testthat::expect_no_error(get_grades_wide())
testthat::expect_no_error(get_grades_wide(exclude_honors = FALSE))
testthat::expect_no_error(get_grades_wide(exclude_honors = TRUE))

get_grades_tidy <- function(exclude_honors = TRUE) {
  grades_wide <- get_grades_wide(exclude_honors = exclude_honors)
  grades <- grades_wide |> tidyr::pivot_longer(!treatment)
  names(grades) <- c("treatment", "test", "grade")
  grades$test <- as.numeric(stringr::str_match(grades$test, "[[:digit:]]")[, 1])
  grades
}
testthat::expect_no_error(get_grades_tidy())
testthat::expect_no_error(get_grades_tidy(exclude_honors = TRUE))
testthat::expect_no_error(get_grades_tidy(exclude_honors = FALSE))

test_labels <- c(
  "1" = "Pre-grades",
  "2" = "Practice grades",
  "3" = "Exam grades"
)

ggplot2::ggplot(
  get_grades_tidy(),
  ggplot2::aes(x = treatment, y = grade)
) + ggplot2::geom_violin(adjust = 1.0) +
  ggplot2::geom_boxplot(width = 0.1) +
  ggplot2::facet_grid(. ~ test, labeller = ggplot2::as_labeller(test_labels)) +
  ggplot2::scale_y_continuous(limits = c(0, 1.2)) +
  ggplot2::stat_summary(
    ggplot2::aes(
      label = round(ggplot2::after_stat(y), 3),
    ),
    fun = mean,
    geom = "label",
    vjust = -2
  )
ggplot2::ggsave("bastani_et_al_2025_grades.svg")

ggplot2::ggplot(
  get_grades_tidy(exclude_honors = FALSE),
  ggplot2::aes(x = treatment, y = grade)
) + ggplot2::geom_violin(adjust = 1.0) +
  ggplot2::geom_boxplot(width = 0.1) +
  ggplot2::facet_grid(. ~ test, labeller = ggplot2::as_labeller(test_labels)) +
  ggplot2::scale_y_continuous(limits = c(0, 1.2)) +
  ggplot2::stat_summary(
    ggplot2::aes(label = round(ggplot2::after_stat(y), 3)),
    fun = mean,
    geom = "label",
    vjust = -2
  ) + ggplot2::labs(
    caption = "Honors included"
  )

ggplot2::ggsave("bastani_et_al_2025_grades_honors_included.svg", width = 7)

summarized_grades <- get_grades_tidy() |>
  dplyr::group_by(treatment, test) |>
  dplyr::summarise(mean_grade = mean(grade))

readr::write_lines(knitr::kable(summarized_grades, digits = 3), "bastani_et_al_2025_grades_honors.txt")

summarized_grades <- get_grades_tidy(exclude_honors = FALSE) |>
  dplyr::group_by(treatment, test) |>
  dplyr::summarise(mean_grade = mean(grade))

readr::write_lines(knitr::kable(summarized_grades, digits = 3), "bastani_et_al_2025_grades_honors_included.txt")
