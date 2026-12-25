# Reproduce todo: Rscript run_all.R   (desde la raiz del repositorio)
for (d in c("data/processed", "output/figuras", "output/tablas")) dir.create(d, recursive = TRUE, showWarnings = FALSE)
for (s in sort(list.files("R", "^[0-9].*\\.R$", full.names = TRUE))) {
  message("\n== ", s); if (system2(file.path(R.home("bin"), "Rscript"), c("--encoding=UTF-8", s)) != 0) stop("Fallo ", s) }
if (nzchar(Sys.which("latexmk"))) {
  old <- setwd("informe"); st <- system2("latexmk", c("-pdf", "-interaction=nonstopmode", "-halt-on-error", "-quiet", "informe.tex")); setwd(old)
  if (st != 0) stop("Fallo LaTeX") } else message("latexmk no esta instalado: se omite el PDF.")
message("\nListo: informe/informe.pdf")
