# ¿Quién le transfiere a quién en el Mercosur?

Medición de las rentas arancelarias que Argentina y Brasil se ceden mutuamente por el comercio preferencial, 2001-2023, producto por producto (HS6).

**Resultado.** Si los exportadores capturan todo el margen arancelario, Argentina cede en promedio USD 2.291 millones por año y recibe USD 1.954 millones: un saldo de USD 337 millones hacia Brasil, que cambia de signo según el año (USD -92 millones en 2020-2023). Es un ejercicio contable, no una estimación causal.

Informe: [`informe/informe.pdf`](informe/informe.pdf) · Errores corregidos: [`AUDITORIA.md`](AUDITORIA.md)

![Rentas brutas y saldo neto](output/figuras/f1_brutas_neto.png)

## Reproducir

    Rscript run_all.R

Desde la raíz del repositorio. Requiere R >= 4.2 con `dplyr`, `tidyr` y `ggplot2`; `latexmk` para el PDF (si falta, se omite). Tarda alrededor de un minuto. No necesita internet: los datos crudos están incluidos. Versiones usadas en `output/sessionInfo.txt`.

## Estructura

| Ruta | Contenido |
|---|---|
| `R/00_descarga.R` | Descarga desde las API. Solo corre si faltan los crudos o con `--forzar` (requiere `httr2`, `purrr`) |
| `R/01_preparar.R` | Controles, corrección automotriz, cruce comercio-arancel |
| `R/02_replica.R` | Réplica de la versión preliminar y puente a la corregida |
| `R/03_estimar.R` | Estimación, robustez, traslado a precios |
| `R/04_figuras.R`, `R/05_exportar.R` | Figuras, y números y tablas que lee el informe |
| `data/raw`, `data/processed` | Datos crudos (descargados el 31-07-2026) y panel HS6 |
| `output`, `informe` | Resultados y documento |

## Datos

- **Comercio:** [Comex Stat](https://api-comexstat.mdic.gov.br/docs) (MDIC, Brasil), NCM 8 dígitos, USD FOB.
- **Aranceles:** UNCTAD-TRAINS vía [WITS](https://wits.worldbank.org), NMF, HS6. Llega a 2023. Los `.rds` guardan la respuesta de la API ya tabulada, no el JSON original.
- `salidas_originales.csv`: tabla de la versión preliminar, usada como control.

`R/00_descarga.R` es una versión reordenada del código con que se bajaron los datos y no se volvió a ejecutar contra las API.

## Autor

Thomas J. Acuña Becerra, FCE-UNC. Se utilizó asistencia de IA (Claude, de Anthropic) para programar, auditar, buscar bibliografía y redactar.
