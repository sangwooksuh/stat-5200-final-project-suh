# Run from the repository root: Rscript --vanilla code/render.R
# Add --reference to regenerate the earlier quadratic programming results.
args = commandArgs(trailingOnly = FALSE)
script_arg = args[grepl("^--file=", args)]
script_path = normalizePath(sub("^--file=", "", script_arg[1]))
root = dirname(dirname(script_path))

flags <- commandArgs(trailingOnly=TRUE)
if (length(setdiff(flags,"--reference"))) stop("Usage: Rscript code/render.R [--reference]")
options(rebuild_reference = "--reference" %in% flags)

needed <- c("rmarkdown","knitr","data.table","ggplot2","synthdid")
if (getOption("rebuild_reference")) needed <- c(needed,"quadprog")
missing <- needed[!vapply(needed,requireNamespace,logical(1),quietly=TRUE)]
if (length(missing)) stop("See README.md to install ",paste(missing,collapse=", "))

# RStudio ships Pandoc, but command-line R may not discover it on macOS.
if (!rmarkdown::pandoc_available()) {
  arch = if (grepl("aarch64|arm64", R.version$arch)) "aarch64" else "x86_64"
  pandoc_dir = file.path("/Applications/RStudio.app/Contents/Resources/app",
                        "quarto/bin/tools", arch)
  if (file.exists(file.path(pandoc_dir, "pandoc"))) {
    Sys.setenv(RSTUDIO_PANDOC = pandoc_dir)
    invisible(rmarkdown::find_pandoc(cache = FALSE))
  }
}
if (!rmarkdown::pandoc_available()) {
  stop("Pandoc is required. Install Pandoc or render through RStudio.")
}
out <- file.path(root,"output")
dir.create(out,showWarnings=FALSE)
rmarkdown::render(file.path(root,"code","final_project.Rmd"),
                  output_dir=out, envir=new.env(parent=globalenv()))
