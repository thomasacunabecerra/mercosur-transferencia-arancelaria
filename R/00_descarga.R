# 00_descarga.R -- Descarga de datos crudos (OPCIONAL: data/raw ya los incluye)
# Fuentes: Comex Stat (MDIC, Brasil) y UNCTAD-TRAINS via WITS (Banco Mundial).
# Solo se ejecuta si falta algun archivo o si se corre: Rscript R/00_descarga.R --forzar
# Ojo: una nueva descarga puede traer datos revisados y mover los resultados.
source("R/_comun.R")
forzar <- "--forzar" %in% commandArgs(trailingOnly = TRUE)
if (all(file.exists(RAW)) && !forzar) {
  message("Datos crudos presentes: no se descarga nada.")
} else {
  if (!requireNamespace("httr2", quietly = TRUE)) stop("Instalar httr2 para descargar.")
  library(httr2); library(purrr)
  COMEX <- "https://api-comexstat.mdic.gov.br"
  comex <- function(anio, flujo) {
    message("Comex Stat ", flujo, " ", anio)
    request(paste0(COMEX, "/general")) |>
      req_body_json(list(flow = flujo, monthDetail = FALSE,
        period  = list(from = paste0(anio, "-01"), to = paste0(anio, "-12")),
        filters = list(list(filter = "country", values = list("063"))),  # 063 = Argentina
        details = list("country", "ncm"), metrics = list("metricFOB", "metricKG"))) |>
      req_throttle(rate = 1 / 6, realm = "comex") |>
      req_retry(max_tries = 6, backoff = \(i) 10 * i, is_transient = \(r) resp_status(r) == 429) |>
      req_perform() |> resp_body_json() |> pluck("data", "list") |> bind_rows() |>
      mutate(anio = as.integer(year), across(c(metricFOB, metricKG), as.numeric), flujo = flujo)
  }
  # Sin tryCatch a proposito: si un anio falla, el script se detiene en vez de dejar un hueco.
  saveRDS(map(2001:2024, comex, flujo = "export") |> list_rbind(), RAW["impo"])
  saveRDS(map(2001:2024, comex, flujo = "import") |> list_rbind(), RAW["expo"])
  request(paste0(COMEX, "/tables/ncm")) |> req_url_query(add = "sh", perPage = 20000) |>
    req_perform() |> resp_body_json() |> pluck("data", "list") |> bind_rows() |>
    select(coNcm, hs6 = subHeadingCode, chapterCode, noNCM) |> saveRDS(RAW["conc"])
  trains <- function(cod, etiqueta) map(2001:2023, \(anio) {
    message("TRAINS ", etiqueta, " ", anio)
    r <- request(sprintf(paste0("https://wits.worldbank.org/API/V1/SDMX/V21/datasource/TRN/",
      "reporter/%s/partner/000/product/all/year/%d/datatype/reported?format=JSON"), cod, anio)) |>
      req_timeout(180) |> req_throttle(rate = 1 / 5, realm = "wits") |>
      req_retry(max_tries = 5, retry_on_failure = TRUE) |> req_perform() |> resp_body_json()
    dims <- r$structure$dimensions$series; at <- r$structure$attributes$observation
    prod <- map_chr(dims[[which(map_chr(dims, "id") == "PRODUCTCODE")]]$values, "id")
    ser <- r$dataSets[[1]]$series
    pos <- as.integer(map_chr(strsplit(names(ser), ":"), 3)) + 1L  # posicion segun la clave
    val <- function(o, k) { i <- o[[k + 1]]; if (is.null(i)) NA_character_ else at[[k]]$values[[i + 1]]$id }
    map2(ser, pos, \(s, i) { o <- s$observations[[1]]
      tibble(hs6 = prod[i], anio = anio, simple_avg = as.numeric(o[[1]]), tariff_type = val(o, 3),
             total_lineas = as.integer(val(o, 7)), min_rate = as.numeric(val(o, 5)),
             max_rate = as.numeric(val(o, 6)), reporter = etiqueta) }) |> list_rbind()
  }) |> list_rbind()
  saveRDS(trains("032", "Argentina"), RAW["tarA"])
  saveRDS(trains("076", "Brasil"),    RAW["tarB"])
}
