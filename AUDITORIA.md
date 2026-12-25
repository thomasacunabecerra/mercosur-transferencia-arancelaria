# Auditoría de la versión preliminar (julio de 2026)

La versión preliminar se reprodujo exactamente desde los datos crudos (`R/02_replica.R` compara las 46 celdas y se detiene si alguna difiere). Cifras en millones de USD por año, promedio 2020-2023 con sector automotor, salvo indicación.

| Problema | Lo correcto | Efecto |
|---|---|---|
| Arancel promedio simple por capítulo: una línea sin comercio pesa igual que los autos | Arancel por producto (HS6), ponderado por comercio | De -76 a -541 |
| Descomposición con base M en la asimetría y déficit valuado con el arancel argentino: no suma el saldo neto. Los superávits se contaban como cero | Base X con esa valuación, y déficit con su signo | De -541 a -411 |
| Arancel automotor argentino de TRAINS tomado sin revisar: alterna entre 35% y ~20% en bloque | 35% (ACE 14, art. 3): valor argentino del año no afectado más cercano | De -411 a -92. Cae la conclusión de que Brasil protege más a sus autos |
| "El desajuste de nomenclador invierte el signo" | El cruce HS6 cubre 99,2% del valor en promedio | Hipótesis descartada |
| Autos excluidos después de ver el signo y presentados como resultado principal | Se reportan ambos; el principal los incluye | Sin autos: 413 (antes 489) |
| Saldo automotor atribuido al ciclo económico, al cepo y a la apertura | Nunca se contrastó con datos de actividad | Conjetura: se retira |
| "10% de importaciones" tratado como piso o validación | Es una cifra ilustrativa del autor de la pregunta | Solo referencia |

Se mantiene: sin el capítulo 87, el arancel medio de lo que Argentina compra supera al de lo que vende en los 23 años.
