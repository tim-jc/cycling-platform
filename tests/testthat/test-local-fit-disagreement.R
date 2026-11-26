root <- if (dir.exists("scripts/audits")) "." else "../.."
local_research <- new.env()
sys.source(file.path(root,"scripts/audits/local_fit_disagreement.R"),local_research)

testthat::test_that("finite conditional expectation holds exhaustively for balanced and imbalanced signs", {
  f <- local_research$structure_metrics
  for (p in c(2,3)) {
    counts <- combn(4,p,function(i) {
      v <- rep(-1,4); v[i] <- 1
      unname(f(v)["switches"])
    })
    testthat::expect_equal(mean(counts),2*p*(4-p)/4)
  }
  for (p in c(.5,.75)) {
    z <- expand.grid(a=c(-1,1),b=c(-1,1))
    probability <- ifelse(z$a==1,p,1-p)*ifelse(z$b==1,p,1-p)
    testthat::expect_equal(sum(probability[z$a!=z$b]),2*p*(1-p))
  }
})

testthat::test_that("zeros distinguish adjacency, compressed transitions and undefined rates", {
  f <- local_research$structure_metrics
  a <- f(c(1,0,-1,0,1))
  testthat::expect_equal(unname(a[c("switches","compressed_switches","state_changes")]),c(0,2,4))
  testthat::expect_true(is.na(a["frequency"]))
  testthat::expect_true(is.na(f(c(0,0))["cancellation"]))
  testthat::expect_true(is.na(local_research$lag_cor(c(0,0,0),1)))
})

testthat::test_that("persistence and alternation can share exactly the same marginals", {
  f <- local_research$structure_metrics
  v <- c(1,1,-1,-1); w <- c(1,-1,1,-1)
  keys <- c("signed","absolute","cancellation","largest_share")
  testthat::expect_identical(f(v)[keys],f(w)[keys])
  testthat::expect_equal(unname(c(f(v)["max_positive"], f(w)["max_positive"])),c(2,1))
  d <- c(.01,-.02,1081.36527400435,-.03)
  testthat::expect_gt(f(d)[["largest_share"]],.999)
  testthat::expect_identical(local_research$reference(d,c(1,1,2,1),3L),
                             local_research$reference(d,c(1,1,2,1),3L))
  testthat::expect_equal(sort(local_research$permute_values(d)),sort(d))
})

testthat::test_that("windows never propagate through missing support or partial boundary pairs", {
  x <- data.frame(sequence=c(1,1,NA,2,3),signed=c(0,1,NA,-1,2))
  testthat::expect_equal(unname(local_research$eligible_blocks(x)),list(1:2,4L,5L))
  testthat::expect_equal(local_research$window_blocks(c(1,2,3,2),3,TRUE),list(1:2,3L))
  testthat::expect_equal(local_research$window_blocks(c(1,4,1,2),3,TRUE),list())
  testthat::expect_equal(local_research$window_blocks(c(1,4,1),2),list(1:2))
})
