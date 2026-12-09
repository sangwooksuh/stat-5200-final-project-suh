# Rebuild the paper from the exported estimates without refitting the models.
arg <- grep("^--file=", commandArgs(FALSE), value=TRUE)
code <- dirname(normalizePath(sub("^--file=", "", arg[1])))
if (!rmarkdown::pandoc_available()) {
  arch <- if (grepl("aarch64|arm64", R.version$arch)) "aarch64" else "x86_64"
  path <- file.path("/Applications/RStudio.app/Contents/Resources/app/quarto/bin/tools",arch)
  if (file.exists(file.path(path,"pandoc"))) {
    Sys.setenv(RSTUDIO_PANDOC=path)
    invisible(rmarkdown::find_pandoc(cache=FALSE))
  }
}
dest <- file.path(dirname(code),"output")
dir.create(dest,showWarnings=FALSE)
rmarkdown::render(file.path(code,"paper_sketch.Rmd"),output_dir=dest,
                  envir=new.env(parent=globalenv()))
