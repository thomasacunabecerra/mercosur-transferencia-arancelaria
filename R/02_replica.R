# 02_replica.R -- replica de la version original (jul-2026) y puente hacia la corregida
source("R/_comun.R")
impo <- readRDS(RAW["impo"]); expo <- readRDS(RAW["expo"]); conc <- readRDS(RAW["conc"])
tarA <- readRDS(RAW["tarA"]); tarB <- readRDS(RAW["tarB"]); p <- readRDS("data/processed/panel_hs6.rds")
cap <- function(tr, tar) tr |> left_join(conc, by = "coNcm") |> group_by(anio, cap = chapterCode) |>
  summarise(v = sum(metricFOB)) |> ungroup() |>
  inner_join(tar |> group_by(anio, cap = substr(hs6, 1, 2)) |> summarise(t = mean(simple_avg)) |> ungroup(), by = c("anio", "cap"))
mc <- cap(impo, tarA); xc <- cap(expo, tarB)
original <- function(d) d |> mutate(neto = M * (tau_A - tau_B) + pmax(D, 0) * tau_A)   # formula publicada
s87 <- \(d) if ("cap" %in% names(d)) filter(d, cap != "87") else filter(d, substr(hs6, 1, 2) != "87")
ori <- list(con = original(agregar(mc, xc)), sin = original(agregar(s87(mc), s87(xc))))

# Control: la replica debe coincidir con las salidas guardadas en la conversacion
prev <- read.csv("data/raw/salidas_originales.csv")
stopifnot(all(round(ori$con$neto / 1e6) == prev$con_auto), all(round(ori$sin$neto / 1e6) == prev$sin_auto))
message("Replica exacta de la tabla original: 23 anios x 2 escenarios.")

pasos <- function(f) list(
  "Versión original (capítulo, fórmula mixta)"      = original(agregar(f(mc), f(xc))),
  "Arancel por producto (HS6)"                       = original(agregar(f(p$m_trains), f(p$x))),
  "Identidad contable, con saldo de cualquier signo" = agregar(f(p$m_trains), f(p$x)),
  "Arancel automotor argentino corregido"            = agregar(f(p$m), f(p$x)))
res <- \(l) sapply(l, \(d) c(mean(d$neto[d$anio %in% ANIOS]), mean(d$neto[d$anio %in% RECIENTE])) / 1e6)
A <- res(pasos(identity)); S <- res(pasos(s87))
puente <- data.frame(paso = colnames(A), con_0123 = A[1, ], con_2023 = A[2, ], sin_0123 = S[1, ], sin_2023 = S[2, ], row.names = NULL)
print(puente); write.csv(puente, "output/tablas/puente.csv", row.names = FALSE)
saveRDS(ori, "data/processed/original.rds")
