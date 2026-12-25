# 03_estimar.R -- estimacion principal, robustez y sensibilidad
source("R/_comun.R"); p <- readRDS("data/processed/panel_hs6.rds"); ori <- readRDS("data/processed/original.rds")
fil <- \(d) filter(d, anio %in% ANIOS)
s87 <- \(d) filter(d, substr(hs6, 1, 2) != "87"); ssoja <- \(d) filter(d, substr(hs6, 1, 4) != "1201")
base <- fil(agregar(p$m, p$x)); sin87 <- fil(agregar(s87(p$m), s87(p$x)))
stopifnot(all(abs(base$neto - base$asimetria - base$deficit) < 1))        # la identidad cierra
ren <- \(d) mutate(d, t = 100 * (t / 100) / (1 + t / 100))   # si el FOB ya incluye el margen
trunc <- base |> mutate(neto = asimetria + pmax(deficit, 0))
esp <- list("Estimación principal" = base,
  "Arancel argentino sin corregir (TRAINS)" = agregar(p$m_trains, p$x),
  "Lista de Brasil para ambos países" = agregar(p$m_tarB, p$x),
  "Lista de Argentina para ambos países" = agregar(p$m, p$x_tarA),
  "Renta con precio ya encarecido, t/(1+t)" = agregar(ren(p$m), ren(p$x)),
  "Superávits contados como cero" = trunc,
  "Sin soja (1201)" = agregar(ssoja(p$m), ssoja(p$x)),
  "Sin capítulo 87" = sin87,
  "Sin capítulo 87 ni soja" = agregar(ssoja(s87(p$m)), ssoja(s87(p$x))))
rob <- bind_rows(lapply(names(esp), \(n) { d <- fil(esp[[n]]); r <- d$anio %in% RECIENTE
  data.frame(esp = n, prom_0123 = mean(d$neto) / 1e6, prom_2023 = mean(d$neto[r]) / 1e6,
             positivos = sum(d$neto > 0), pct_M = 100 * sum(d$neto) / sum(d$M)) }))
print(rob)
# Sensibilidad al traspaso: neto(fA, fB) = fA*T_A - fB*T_B
f <- expand.grid(fA = c(.25, .5, .75, 1), fB = c(.25, .5, .75, 1)) |> rowwise() |>
  mutate(neto = mean(fA * base$T_A - fB * base$T_B) / 1e6) |> ungroup()
# Contribucion por capitulo, 2001-2023
capi <- full_join(fil(p$m) |> group_by(cap = substr(hs6, 1, 2)) |> summarise(m = sum(v) / 23e6, TA = sum(v * t / 100) / 23e6),
                  fil(p$x) |> group_by(cap = substr(hs6, 1, 2)) |> summarise(x = sum(v) / 23e6, TB = sum(v * t / 100) / 23e6), by = "cap") |>
  mutate(across(-cap, \(z) coalesce(z, 0)), neto = TA - TB) |> arrange(desc(abs(neto)))
print(head(capi, 12)); stopifnot(abs(sum(capi$neto) - mean(base$neto) / 1e6) < .01)
a24 <- agregar(p$m, p$x) |> filter(anio == 2024)
write.csv(base, "output/tablas/serie_principal.csv", row.names = FALSE)
write.csv(sin87, "output/tablas/serie_sin87.csv", row.names = FALSE)
write.csv(rob, "output/tablas/robustez.csv", row.names = FALSE)
write.csv(f, "output/tablas/traspaso.csv", row.names = FALSE); write.csv(capi, "output/tablas/capitulos.csv", row.names = FALSE)
saveRDS(list(base = base, sin87 = sin87, rob = rob, f = f, capi = capi, a24 = a24, comunB = fil(esp[[3]]), trains = fil(esp[[2]])), "data/processed/resultados.rds")
print(as.data.frame(base |> transmute(anio, tA = round(100 * tau_A, 1), tB = round(100 * tau_B, 1), TA = round(T_A / 1e6), TB = round(T_B / 1e6), asim = round(asimetria / 1e6), def = round(deficit / 1e6), neto = round(neto / 1e6))))
print(a24$neto / 1e6)
cat("sin87 tauA>tauB:", sum(sin87$tau_A > sin87$tau_B), " base:", sum(base$tau_A > base$tau_B), " comun:", sum(fil(esp[[3]])$tau_A > fil(esp[[3]])$tau_B), "\n")
