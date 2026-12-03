# Exercise the collector with real .crate tarballs in an isolated Cargo cache.
source("scripts/generate-notices.R")
check_collector <- function() {
  workspace <- tempfile()
  dir.create(workspace)
  previous <- setwd(workspace)
  on.exit({
    setwd(previous)
    unlink(workspace, recursive = TRUE)
  })
  collector <- environment()
  environment(notice_files) <- collector
  cargo_home <- workspace
  id <- "notice-fixture-1.0.0"
  cache <- file.path("registry", "cache", "test-registry")
  dir.create(cache, recursive = TRUE)
  dir.create(id)
  writeLines(
    c("[package]", 'name = "notice-fixture"', 'version = "1.0.0"'),
    file.path(id, "Cargo.toml")
  )
  writeLines("Upstream authors", file.path(id, "AUTHORS"))
  dir.create(file.path(id, "nested"))
  writeLines("Nested attribution", file.path(id, "nested", "NOTICE"))
  writeLines(
    c("/* attributed code */", "int fixture;"),
    file.path(id, "code.h")
  )
  archive <- file.path(cache, paste0(id, ".crate"))
  utils::tar(archive, id, compression = "gzip", tar = "internal")
  p <- list(name = "notice-fixture", version = "1.0.0", checksum = sha(archive))
  error <- tryCatch(notice_files(p), error = conditionMessage)
  stopifnot(identical(error, paste0("Missing upstream license; review ", id)))
  writeLines("Reviewed terms", file.path(id, "LICENCE"))
  utils::tar(archive, id, compression = "gzip", tar = "internal")
  error <- tryCatch(notice_files(p), error = conditionMessage)
  stopifnot(identical(
    error,
    paste0("Missing checksummed crates.io archive: ", id)
  ))
  p$checksum <- sha(archive)
  p$license <- "MIT"
  source_notices <- setNames(list(list("code.h" = 1L)), id)
  components <- setNames(list(notice_files(p)), id)
  output <- render(setNames(list(p), id), components, "fixture")
  for (term in c(
    "notice-fixture 1.0.0  |  MIT",
    "Reviewed terms",
    "Nested attribution",
    "Upstream authors",
    "/* attributed code */"
  )) {
    stopifnot(grepl(term, output, fixed = TRUE))
  }
  stopifnot(!grepl("int fixture;", output, fixed = TRUE))
  names(source_notices) <- "notice-fixture-0.9.0"
  error <- tryCatch(notice_files(p), error = conditionMessage)
  stopifnot(identical(error, paste0("Review source attribution for ", id)))
  write_checked("check.txt", charToRaw("before"), FALSE)
  error <- tryCatch(
    write_checked("check.txt", charToRaw("after"), TRUE),
    error = conditionMessage
  )
  stopifnot(identical(error, "Stale or missing notices: check.txt"))
}
check_collector()
