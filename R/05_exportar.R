# 05_exportar.R -- numeros y tablas que lee el informe (nada se copia a mano)
source("R/_comun.R"); r <- readRDS("data/processed/resultados.rds"); o <- readRDS("data/processed/original.rds")
p <- readRDS("data/processed/panel_hs6.rds")
pu <- read.csv("output/tablas/puente.csv"); b <- r$base; s <- r$sin87; rob <- r$rob; cob <- read.csv("output/tablas/cobertura.csv")
n0 <- \(x) gsub("-", "$-$", formatC(x + 0, format = "f", digits = 0, big.mark = ".", decimal.mark = ","), fixed = TRUE)
n1 <- \(x) gsub("-", "$-$", formatC(x + 0, format = "f", digits = 1, big.mark = ".", decimal.mark = ","), fixed = TRUE)
mm <- \(x) mean(x) / 1e6; R <- b$anio %in% RECIENTE; y <- \(d, a, v) d[[v]][d$anio == a]
R1 <- \(e, c) rob[[c]][rob$esp == e]
S <- p$SOSP; ran <- paste(tapply(S, cumsum(c(1, diff(S) != 1)), \(z) if (length(z) > 1) paste0(z[1], "--", z[length(z)]) else z[1]), collapse = ", ")
M <- list(
  netoProm = n0(mm(b$neto)), netoRec = n0(mm(b$neto[R])), netoRecAbs = n0(abs(mm(b$neto[R]))), brutaA = n0(mm(b$T_A)), brutaB = n0(mm(b$T_B)),
  brutaARec = n0(mm(b$T_A[R])), brutaBRec = n0(mm(b$T_B[R])),
  netoPct = n1(100 * sum(b$neto) / sum(b$M)), devuelve = n0(100 * sum(b$T_B) / sum(b$T_A)), positivos = sum(b$neto > 0),
  netoMax = n0(max(b$neto) / 1e6), anioMax = b$anio[which.max(b$neto)], netoMin = n0(min(b$neto) / 1e6), anioMin = b$anio[which.min(b$neto)],
  concentra = n0(100 * sum(b$neto[b$anio %in% 2016:2018]) / sum(b$neto)),
  asimProm = n0(mm(b$asimetria)), defProm = n0(mm(b$deficit)), aniosAsim = sum(b$tau_A > b$tau_B),
  ultAsim = sum(b$tau_A > b$tau_B & b$anio <= 2008), aniosComun = sum(r$comunB$tau_A > r$comunB$tau_B),
  tauA = n1(100 * sum(b$T_A) / sum(b$M)), tauB = n1(100 * sum(b$T_B) / sum(b$X)), tauArec = n1(100 * sum(b$T_A[R]) / sum(b$M[R])), tauBrec = n1(100 * sum(b$T_B[R]) / sum(b$X[R])),
  sinProm = n0(mm(s$neto)), sinRec = n0(mm(s$neto[R])), sinPos = sum(s$neto > 0), sinAsim = sum(s$tau_A > s$tau_B), sinNeg = paste(s$anio[s$neto <= 0], collapse = ", "),
  autoProm = n0(mm(b$neto) - mm(s$neto)), autoRec = n0(mm(b$neto[R]) - mm(s$neto[R])),
  diezProm = n0(.1 * mm(b$M)), diezRec = n0(.1 * mm(b$M[R])),
  oriCon = n0(mm(o$con$neto[o$con$anio %in% RECIENTE])), oriSin = n0(mm(o$sin$neto[o$sin$anio %in% RECIENTE])),
  oriConP = n0(mm(o$con$neto)), oriDiecisiete = n0(y(o$con, 2017, "neto") / 1e6),
  sospechosos = ran, nSosp = length(S), fueraTrains = n0(R1("Arancel argentino sin corregir (TRAINS)", "prom_0123")), fueraTrainsRec = n0(R1("Arancel argentino sin corregir (TRAINS)", "prom_2023")),
  rentaProm = n0(R1("Renta con precio ya encarecido, t/(1+t)", "prom_0123")), rentaRec = n0(R1("Renta con precio ya encarecido, t/(1+t)", "prom_2023")),
  umbral = n0(100 * sum(b$T_B) / sum(b$T_A)), cobA = n1(100 * min(cob$m)), anioCobA = cob$anio[which.min(cob$m)], cobB = n1(100 * min(cob$x)), anioCobB = cob$anio[which.min(cob$x)],
  cobMedia = n1(100 * mean(c(cob$m, cob$x))),
  autoRecAbs = n0(abs(mm(b$neto[R]) - mm(s$neto[R]))), excep = paste(b$anio[b$tau_A > b$tau_B & b$anio > 2008], collapse = " y "),
  xAutoIni = n0(100 * (1 - sum(s$X[s$anio <= 2004]) / sum(b$X[b$anio <= 2004]))), xAutoRec = n0(100 * (1 - sum(s$X[R]) / sum(b$X[R]))),
  sinTauA = n1(100 * sum(s$T_A) / sum(s$M)), sinTauB = n1(100 * sum(s$T_B) / sum(s$X)),
  phiB = n0(100 * (mm(b$T_A) - 1500) / mm(b$T_B)), phiBrec = n0(100 * (mm(b$T_A[R]) - 1500) / mm(b$T_B[R])),
  provis = n0(r$a24$neto / 1e6))
stopifnot("macro vacia" = all(lengths(M) == 1))
writeLines(c("% Generado por R/05_exportar.R. No editar.", sprintf("\\newcommand{\\%s}{%s}", names(M), unlist(M))), "output/numeros.tex")
w <- \(x, f) writeLines(x, paste0("output/tablas/", f, ".tex")); fila <- \(...) paste0(paste(..., sep = " & "), " \\\\")
w(fila(pu$paso, n0(pu$con_0123), n0(pu$con_2023), n0(pu$sin_0123), n0(pu$sin_2023)), "puente")
q <- b |> mutate(per = cut(anio, c(2000, 2004, 2008, 2012, 2016, 2019, 2023), labels = c("2001--2004", "2005--2008", "2009--2012", "2013--2016", "2017--2019", "2020--2023"))) |>
  bind_rows(mutate(b, per = "\\midrule 2001--2023")) |> mutate(per = factor(per, unique(per))) |> group_by(per) |>
  summarise(across(c(M, X, T_A, T_B, asimetria, deficit, neto), mm), tA = 100 * T_A / M, tB = 100 * T_B / X)
w(fila(q$per, n0(q$M), n0(q$X), n1(q$tA), n1(q$tB), n0(q$T_A), n0(q$T_B), n0(q$asimetria), n0(q$deficit), n0(q$neto)), "periodos")
nom <- c("84" = "Máquinas y equipos mecánicos", "10" = "Cereales", "85" = "Equipos eléctricos", "72" = "Hierro y acero", "04" = "Lácteos", "64" = "Calzado", "11" = "Molinería",
         "48" = "Papel y cartón", "40" = "Caucho", "87" = "Vehículos y autopartes", "20" = "Conservas vegetales", "39" = "Plásticos")
k <- bind_rows(filter(r$capi, cap == "87"), r$capi |> filter(cap != "87") |> head(8)); stopifnot(all(k$cap %in% names(nom)))
w(fila(k$cap, nom[k$cap], n0(k$m), n0(k$x), n0(k$TA), n0(k$TB), n0(k$neto)), "capitulos")
f <- r$f |> arrange(fA, fB) |> mutate(c = n0(neto)) |> select(-neto) |> pivot_wider(names_from = fB, values_from = c)
w(fila(paste0(100 * f$fA, "\\%"), f$`0.25`, f$`0.5`, f$`0.75`, f$`1`), "traspaso")
# latexmk puede compilar en un directorio aislado: el informe lee una copia local
unlink("informe/generado", recursive = TRUE); dir.create("informe/generado")
invisible(file.copy(c("output/numeros.tex", list.files("output/tablas", "tex$", full.names = TRUE), list.files("output/figuras", "pdf$", full.names = TRUE)), "informe/generado"))
si <- capture.output(sessionInfo())
writeLines(si[!grepl("BLAS|LAPACK", si)], "output/sessionInfo.txt")   # sin rutas locales
# Las cifras del README deben coincidir con las calculadas
rd <- paste(readLines("README.md", encoding = "UTF-8"), collapse = " "); lim <- \(x) gsub("$-$", "-", x, fixed = TRUE)
stopifnot("README desactualizado" = all(sapply(c(M$brutaA, M$brutaB, M$netoProm, M$netoRec), \(z) grepl(paste("USD", lim(z)), rd, fixed = TRUE))))
