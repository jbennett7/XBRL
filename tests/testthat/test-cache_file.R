url <- "http://example.com/a.xsd"
cached_name <- "http___example.com_a.xsd"
writes <- function(text) function(url, dest, quiet) { writeLines(text, dest); 0L }

test_that("cache_file downloads into the cache under the URL-based name", {
    dir <- withr::local_tempdir()
    local_mocked_bindings(fetch_url = writes("<x/>"))
    path <- cache_file(url, dir)
    expect_identical(path, file.path(dir, cached_name))
    expect_identical(readLines(path), "<x/>")
})

test_that("cache_file reuses a non-empty cached file without downloading", {
    dir <- withr::local_tempdir()
    writeLines("<cached/>", file.path(dir, cached_name))
    local_mocked_bindings(fetch_url = function(...) stop("should not download"))
    expect_identical(readLines(cache_file(url, dir)), "<cached/>")
})

test_that("cache_file downloads again over an empty cached file", {
    dir <- withr::local_tempdir()
    file.create(file.path(dir, cached_name))               # 0 bytes
    local_mocked_bindings(fetch_url = writes("<x/>"))
    expect_identical(readLines(cache_file(url, dir)), "<x/>")
})

test_that("cache_file errors on an empty download and caches nothing", {
    dir <- withr::local_tempdir()
    local_mocked_bindings(fetch_url = function(url, dest, quiet) { file.create(dest); 0L })
    expect_error(cache_file(url, dir), "empty file")
    expect_identical(list.files(dir), character())
})

test_that("cache_file errors on a failed download and caches nothing", {
    dir <- withr::local_tempdir()
    local_mocked_bindings(fetch_url = function(url, dest, quiet) {
        writeLines("<partial", dest); stop("connection reset") })
    expect_error(cache_file(url, dir), "Failed to download")
    expect_identical(list.files(dir), character())
})
