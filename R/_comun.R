# _comun.R -- rutas, paquetes y funciones compartidas
suppressPackageStartupMessages({library(dplyr); library(tidyr); library(ggplot2)})
options(dplyr.summarise.inform = FALSE)
RAW <- c(impo = "data/raw/arg_importa_de_bra_ncm.rds", expo = "data/raw/arg_exporta_a_bra_ncm.rds",
         conc = "data/raw/concordancia_ncm_hs6.rds",
         tarA = "data/raw/trains_arg_mfn_api.rds",     tarB = "data/raw/trains_bra_mfn_api.rds")
ANIOS <- 2001:2023; RECIENTE <- 2020:2023

# Agregados anuales. m, x: comercio (USD) con columna t = arancel en %.
#   T_A = suma(t_A * m): renta que Argentina cede sobre lo que le compra a Brasil
#   T_B = suma(t_B * x): renta que Brasil cede sobre lo que le compra a Argentina
#   neto = T_A - T_B   (positivo = transferencia neta de Argentina a Brasil)
agregar <- function(m, x) {
  a <- m |> group_by(anio) |> summarise(M = sum(v), T_A = sum(v * t / 100))
  b <- x |> group_by(anio) |> summarise(X = sum(v), T_B = sum(v * t / 100))
  inner_join(a, b, by = "anio") |>
    mutate(tau_A = T_A / M, tau_B = T_B / X, D = M - X, neto = T_A - T_B,
           asimetria = X * (tau_A - tau_B), deficit = tau_A * D)
}
