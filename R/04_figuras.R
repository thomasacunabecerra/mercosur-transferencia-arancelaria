# 04_figuras.R -- figuras del informe
source("R/_comun.R"); r <- readRDS("data/processed/resultados.rds"); p <- readRDS("data/processed/panel_hs6.rds")
AZ <- "#2a78d6"; NA_ <- "#eb6834"; TX <- "#52514e"
num <- \(x) format(x, big.mark = ".", decimal.mark = ",", trim = TRUE, scientific = FALSE)
tema <- theme_minimal(base_size = 10) + theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(),
  panel.grid.major = element_line(colour = "#e1e0d9", linewidth = .3), axis.text = element_text(colour = TX),
  axis.title = element_text(colour = TX), legend.position = "top", legend.justification = "left",
  strip.text = element_text(hjust = 0, face = "bold", size = 9.5), plot.margin = margin(4, 8, 4, 4))
guardar <- \(g, n, h) { ggsave(paste0("output/figuras/", n, ".pdf"), g, width = 6.4, height = h, device = cairo_pdf)
                         ggsave(paste0("output/figuras/", n, ".png"), g, width = 6.4, height = h, dpi = 200, bg = "white") }
ejex <- scale_x_continuous(breaks = seq(2001, 2023, 2)); b <- r$base
P <- c("Rentas brutas que cede cada país", "Saldo neto (positivo: de Argentina a Brasil)")
l <- b |> select(anio, T_A, T_B) |> pivot_longer(-anio) |> mutate(pan = factor(P[1], P), value = value / 1e6,
  name = recode(name, T_A = "Argentina a Brasil", T_B = "Brasil a Argentina"))
n <- b |> transmute(anio, value = neto / 1e6, pan = factor(P[2], P))
guardar(ggplot() + geom_col(data = n, aes(anio, value), fill = "#7a7974", width = .7) +
  geom_line(data = l, aes(anio, value, colour = name), linewidth = .8) + geom_hline(yintercept = 0, linewidth = .3) +
  geom_point(data = l, aes(anio, value, colour = name, shape = name), size = 1.7) +
  facet_wrap(~pan, ncol = 1, scales = "free_y") + scale_colour_manual(values = c(AZ, NA_)) + ejex +
  scale_y_continuous(labels = num) + labs(x = NULL, y = "Millones de USD", colour = NULL, shape = NULL) + tema, "f1_brutas_neto", 4.3)
a <- bind_rows(mutate(p$autos, s = "Argentina"), mutate(p$autosB, s = "Brasil"))
guardar(ggplot(a, aes(anio, t, colour = s, shape = s)) + geom_line(linewidth = .8) + geom_point(size = 2) + ejex +
  scale_colour_manual(values = c(AZ, NA_)) + scale_y_continuous(limits = c(0, 40), labels = \(x) paste0(x, "%")) +
  labs(x = NULL, y = "Arancel NMF informado", colour = NULL, shape = NULL) + tema, "f2_autos_trains", 2.3)
d <- b |> select(anio, asimetria, deficit) |> pivot_longer(-anio) |>
  mutate(name = recode(name, asimetria = "Diferencia de aranceles", deficit = "Déficit bilateral"))
guardar(ggplot(d, aes(anio, value / 1e6)) + geom_col(aes(fill = name), width = .7, colour = "white", linewidth = .3) +
  geom_hline(yintercept = 0, linewidth = .3) + geom_point(data = b, aes(anio, neto / 1e6, shape = "Saldo neto"), size = 1.8) +
  scale_fill_manual(values = c("Diferencia de aranceles" = AZ, "Déficit bilateral" = NA_)) + ejex + scale_y_continuous(labels = num) +
  labs(x = NULL, y = "Millones de USD", fill = NULL, shape = NULL) + tema, "f3_descomposicion", 2.8)
q <- r$rob |> mutate(esp = factor(gsub("t/(1+t)", "\u03c4/(1+\u03c4)", esp, fixed = TRUE), rev(gsub("t/(1+t)", "\u03c4/(1+\u03c4)", r$rob$esp, fixed = TRUE)))) |>
  pivot_longer(c(prom_0123, prom_2023)) |> mutate(name = recode(name, prom_0123 = "Promedio 2001-2023", prom_2023 = "Promedio 2020-2023"))
guardar(ggplot(q, aes(value, esp)) + geom_vline(xintercept = 0, linewidth = .3) + geom_line(aes(group = esp), colour = "#c3c2b7", linewidth = .8) +
  geom_point(aes(colour = name, shape = name), size = 2.6) + scale_colour_manual(values = c(AZ, NA_)) + scale_x_continuous(labels = num) +
  labs(x = "Saldo neto, millones de USD por año", y = NULL, colour = NULL, shape = NULL) + tema +
  theme(panel.grid.major.x = element_line(colour = "#e1e0d9", linewidth = .3), panel.grid.major.y = element_blank()), "f4_robustez", 3)
