#' Download a URL into the cache, or reuse a cached copy
#'
#' A cached file is reused only if it is non-empty; an empty one (left by an
#' earlier failed download) is downloaded again. Downloads go to a `.part` file
#' that is renamed only when complete, so the cache never holds an empty or
#' partial file under the real name.
#'
#' @noRd
#' @param url an http, https, or ftp URL
#' @param cache.dir the cache directory
#' @param verbose print progress messages
#' @return the path of the cached file
cache_file <- function(url, cache.dir, verbose = FALSE) {
    cached <- file.path(cache.dir, gsub("[^A-Za-z0-9._-]", "_", url))
    if (file.exists(cached) && file.size(cached) > 0) {
        if (verbose) cat("using file from cache dir...\n")
        return(cached)
    }
    if (verbose) cat("Downloading ", url, " to cache dir...", sep = "")
    part <- paste0(cached, ".part")
    on.exit(unlink(part), add = TRUE)
    status <- try(fetch_url(url, part, quiet = !verbose), silent = TRUE)
    if (inherits(status, "try-error") || status != 0)
        stop("Failed to download ", url, call. = FALSE)
    if (!file.exists(part) || file.size(part) == 0)
        stop("Downloaded an empty file from ", url, call. = FALSE)
    if (!file.rename(part, cached))
        stop("Could not save ", url, " to the cache", call. = FALSE)
    cached
}

#' download.file(), wrapped so tests can mock it
#'
#' @noRd
fetch_url <- function(url, dest, quiet) download.file(url, dest, quiet = quiet)
