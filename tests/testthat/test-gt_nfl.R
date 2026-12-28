test_that("gt_pct_bar works", {
  set.seed(20)
  df <- data.frame(
    letters = sample(LETTERS, 10, TRUE),
    value = sample(100:500, 10, FALSE),
    pctl = rev(c(0, 1, 5, 10, 20, 45, 50, 75, 98, 100))
  )

  tbl <- gt::gt(df, id = "test1") |>
    nflplotR::gt_pct_bar(
      "value",
      "pctl",
      hide_col_pct = FALSE,
      value_padding_left = ifelse(df$pctl < 25, "110%", "10px"),
      fill_border.radius = "3px",
      background_border.radius = "5px"
    ) |>
    gt::cols_width(value ~ gt::px(200)) |>
    gt::cols_align("left", "value")

  expect_snapshot(tbl)

  tbl <- gt::gt(df, id = "test2") |>
    nflplotR::gt_pct_bar(
      "value",
      "pctl",
      hide_col_pct = FALSE,
      value_position = "above",
      # with value_position = "above", we need an absolute value of bar heights!
      background_fill.height = "5px",
      background_fill.color = "LightGray"
    ) |>
    gt::cols_width(value ~ gt::px(100)) |>
    gt::cols_align("center", "value")

  expect_snapshot(tbl)
})

test_that("gt_pct_bar keeps bars in their rows if the row order changes", {
  # tooltip percentages in display order, names are the printed values
  displayed_bars <- function(tbl) {
    html <- gt::as_raw_html(tbl, inline_css = FALSE)
    pattern <- "title = ([0-9.]+)%[^>]*><span[^>]*>([0-9]+)</span>"
    bars <- regmatches(html, gregexpr(pattern, html))[[1]]
    stats::setNames(
      as.numeric(sub(pattern, "\\1", bars)),
      sub(pattern, "\\2", bars)
    )
  }
  # `i` and `row_numbers` make sure that columns don't mask internal variables
  df <- data.frame(
    team = c("KC", "BUF", "KC"),
    val = 1:3,
    pct = c(10, 20, 90),
    i = 1,
    row_numbers = 1
  )
  grouped <- gt::gt(df, groupname_col = "team")

  tbl <- gt_pct_bar(grouped, "val", "pct")
  expect_equal(displayed_bars(tbl), c("1" = 10, "3" = 90, "2" = 20))

  # reordering after the bars were added
  expect_equal(
    displayed_bars(gt::row_group_order(tbl, c("BUF", "KC"))),
    c("2" = 20, "1" = 10, "3" = 90)
  )
  expect_equal(
    gt::gt(df) |>
      gt_pct_bar("val", "pct") |>
      gt::tab_row_group("last row", rows = 3) |>
      displayed_bars(),
    c("3" = 90, "1" = 10, "2" = 20)
  )

  # subset of rows
  expect_equal(
    displayed_bars(gt_pct_bar(grouped, "val", "pct", rows = val > 1)),
    c("3" = 90, "2" = 20)
  )

  # style properties with one value per row
  html <- grouped |>
    gt_pct_bar("val", "pct", value_padding_left = c("1px", "2px", "3px")) |>
    gt::as_raw_html(inline_css = FALSE)
  paddings <- regmatches(html, gregexpr("padding-left: ?[123]px", html))[[1]]
  expect_equal(gsub("[^0-9]", "", paddings), c("1", "3", "2"))
})
