# 01_preparar.R -- controles de los datos crudos y panel HS6-anio con aranceles
source("R/_comun.R")
impo <- readRDS(RAW["impo"]); expo <- readRDS(RAW["expo"]); conc <- readRDS(RAW["conc"])
tarA <- readRDS(RAW["tarA"]); tarB <- readRDS(RAW["tarB"])

# --- Controles: si algo no cierra, se detiene ---
stopifnot(!anyDuplicated(conc$coNcm), all(impo$coNcm %in% conc$coNcm), all(expo$coNcm %in% conc$coNcm),
          !anyDuplicated(impo[c("anio", "coNcm")]), !anyDuplicated(expo[c("anio", "coNcm")]),
          !anyDuplicated(tarA[c("anio", "hs6")]), !anyDuplicated(tarB[c("anio", "hs6")]),
          all(ANIOS %in% impo$anio), all(ANIOS %in% expo$anio),
          setequal(unique(tarA$anio), ANIOS), setequal(unique(tarB$anio), ANIOS),
          all(tarA$tariff_type == "MFN"), all(tarB$tariff_type == "MFN"))

hs6 <- function(x) x |> left_join(select(conc, coNcm, hs6), by = "coNcm") |>
  group_by(anio, hs6) |> summarise(v = sum(metricFOB)) |> ungroup()
m <- hs6(impo); x <- hs6(expo)

# --- Correccion automotriz -------------------------------------------------
# TRAINS alterna para Argentina entre 35% y 20% en TODO el bloque de vehiculos, en los mismos
# anios. El ACE 14 fija 35% para vehiculos extrazona. En los anios sospechosos se usa el valor
# que la propia Argentina reporta en el anio limpio mas cercano (no el de Brasil).
VEH <- function(h) h == "870120" | substr(h, 1, 4) %in% c("8702", "8703", "8704", "8705", "8706", "8707", "8716")
autos <- tarA |> filter(hs6 %in% c("870322", "870323")) |> group_by(anio) |> summarise(t = mean(simple_avg))
SOSP <- autos$anio[autos$t < 30]; LIMPIO <- autos$anio[autos$t >= 30]
limpio <- tarA |> filter(VEH(hs6), anio %in% LIMPIO) |> select(hs6, anio_l = anio, t_l = simple_avg)
rep <- tarA |> filter(VEH(hs6), anio %in% SOSP) |> select(anio, hs6) |>
  inner_join(limpio, by = "hs6", relationship = "many-to-many") |>
  group_by(anio, hs6) |> slice_min(abs(anio_l - anio), n = 1, with_ties = FALSE) |> ungroup()
tarA_c <- tarA |> left_join(select(rep, anio, hs6, t_l), by = c("anio", "hs6")) |>
  mutate(t = coalesce(t_l, simple_avg))

# --- Cruce. Codigos sin arancel ese anio (cambio de enmienda del SA): valor del anio mas
# cercano con ese codigo; si no existe, promedio de la partida (4 digitos).
pegar <- function(tr, tar) {
  tar <- tar |> filter(!is.na(t)) |> select(anio, hs6, t)
  a <- tr |> left_join(tar, by = c("anio", "hs6")) |> mutate(origen = if_else(is.na(t), NA, "directo"))
  f <- a |> filter(is.na(t)) |> select(anio, hs6)
  cerca <- f |> inner_join(rename(tar, a2 = anio, t2 = t), by = "hs6", relationship = "many-to-many") |>
    group_by(anio, hs6) |> slice_min(abs(a2 - anio), n = 1, with_ties = FALSE) |> ungroup() |> select(anio, hs6, t2)
  p4 <- tar |> group_by(anio, p = substr(hs6, 1, 4)) |> summarise(t4 = mean(t)) |> ungroup()
  a |> left_join(cerca, by = c("anio", "hs6")) |> mutate(p = substr(hs6, 1, 4), a_t = pmin(anio, 2023L)) |>
    left_join(p4, by = c("a_t" = "anio", "p")) |>
    mutate(origen = case_when(!is.na(t) ~ "directo", !is.na(t2) ~ "anio cercano", !is.na(t4) ~ "partida", TRUE ~ "sin dato"),
           t = coalesce(t, t2, t4)) |> select(anio, hs6, v, t, origen)
}
tA0 <- tarA |> mutate(t = simple_avg); tB <- tarB |> mutate(t = simple_avg)
panel <- list(m = pegar(m, tarA_c), x = pegar(x, tB),
              m_trains = pegar(m, tA0), m_tarB = pegar(m, tB), x_tarA = pegar(x, tarA_c),
              SOSP = SOSP, LIMPIO = LIMPIO, autos = autos,
              autosB = tarB |> filter(hs6 %in% c("870322", "870323")) |> group_by(anio) |> summarise(t = mean(simple_avg)))
# 2024: comercio disponible, arancel no; el cruce usa 2023 y se reporta aparte
sd <- bind_rows(panel$m, panel$x) |> group_by(origen) |> summarise(musd = sum(v) / 1e6)
print(sd); stopifnot(sum(sd$musd[sd$origen == "sin dato"]) / sum(sd$musd) < 0.001)
panel[c("m", "x", "m_trains", "m_tarB", "x_tarA")] <- lapply(panel[c("m", "x", "m_trains", "m_tarB", "x_tarA")], \(d) mutate(d, t = coalesce(t, 0)))
saveRDS(panel, "data/processed/panel_hs6.rds")
write.csv(bind_rows(mutate(panel$m, flujo = "ARG importa de BRA"), mutate(panel$x, flujo = "ARG exporta a BRA")) |>
            rename(fob_usd = v, arancel_pct = t), "data/processed/panel_hs6.csv", row.names = FALSE)
cob <- bind_rows(mutate(panel$m, f = "m"), mutate(panel$x, f = "x")) |> filter(anio %in% ANIOS) |>
  group_by(f, anio) |> summarise(directo = sum(v[origen == "directo"]) / sum(v)) |> ungroup()
write.csv(pivot_wider(cob, names_from = f, values_from = directo), "output/tablas/cobertura.csv", row.names = FALSE)
message("Anios sospechosos (autos ARG): ", paste(SOSP, collapse = ", "))
