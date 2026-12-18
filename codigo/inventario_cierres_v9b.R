# inventario_cierres_v9b.R — v9 menos los conjuntos marcados como error en la auditoria dirigida (auditoria_riesgo_error_AuditadoMRR.csv).
#  no residencial (industrial, agricola, institucional, salon, zoologico, baldio) o residencial sin cierre real -> deja de contarse como cerrado.
#  Se retiran grupos completos (enclave9_id), por lo que el tamano de los demas grupos no cambia.
suppressMessages({library(sf); library(data.table)})
d06 <- Sys.getenv("CRIMEN_AMG_DIR", "."); aud <- file.path(d06, "08 Auditoria categorias")
g <- readRDS(file.path(d06, "ss_geom.rds")); inv <- readRDS(file.path(d06, "inventario_cierres_segmentos.rds")); ss <- readRDS(file.path(d06, "ss_full.rds"))
au <- fread(file.path(aud, "auditoria_riesgo_error_AuditadoMRR.csv"), encoding = "UTF-8")[es_cerrado != "" | tipo_real != ""]
err <- au[!(es_cerrado == "si" & tipo_real == "residencial"), .(g9, motivo = fifelse(tipo_real != "residencial", paste("no residencial:", tipo_real), "residencial sin cierre real"))]
if (!"enclave9_v9" %in% names(inv)) inv[, `:=`(enclave9_v9 = enclave9, enclave9_chico_v9 = enclave9_chico, s_inegi9_v9 = s_inegi9)]   # conserva v9 original
q <- inv$enclave9_id %in% err$g9 & (inv$enclave9_v9 | inv$enclave9_chico_v9 | inv$s_inegi9_v9)
inv[, `:=`(enclave9 = enclave9_v9 & !q, enclave9_chico = enclave9_chico_v9 & !q, s_inegi9 = s_inegi9_v9 & !q, retirado_auditoria_riesgo = fifelse(q, err$motivo[match(enclave9_id, err$g9)], NA_character_))]
saveRDS(inv, file.path(d06, "inventario_cierres_segmentos.rds"))
cerr <- inv$enclave9 | inv$enclave9_chico | inv$s_inegi9
st_write(st_sf(inv[cerr, .(Depthmap_Ref, enclave9, enclave9_chico, enclave9_id, enclave9_km, s_inegi9, origen7)], geometry = st_geometry(g)[cerr]), file.path(d06, "cierres_v9_segmentos.gpkg"), delete_dsn = TRUE, quiet = TRUE)
st_write(st_sf(inv[q, .(Depthmap_Ref, enclave9_id, enclave9_km, motivo = retirado_auditoria_riesgo)], geometry = st_geometry(g)[q]), file.path(aud, "retirados_auditoria_riesgo_v9b.gpkg"), delete_dsn = TRUE, quiet = TRUE)
cat9 <- function(a, b, c) fifelse(a, "fracc", fifelse(b, "coto", fifelse(c, "privada", "sin")))
saveRDS(list(km9 = tapply(ss$seg_length_m, cat9(inv$enclave9_v9, inv$enclave9_chico_v9, inv$s_inegi9_v9), sum) / 1000, km9b = tapply(ss$seg_length_m, cat9(inv$enclave9, inv$enclave9_chico, inv$s_inegi9), sum) / 1000,
  grupos_retirados = err[, .N, by = motivo], tramos_retirados = sum(q), km_retirados = sum(ss$seg_length_m[q]) / 1000), file.path(d06, "inventario_v9b_resumen.rds"))
