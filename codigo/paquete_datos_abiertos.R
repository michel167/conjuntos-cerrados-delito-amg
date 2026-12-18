# paquete_datos_abiertos.R — arma la carpeta "07 Datos abiertos" para compartir la investigacion.
suppressMessages({library(sf); library(data.table)})
d06 <- Sys.getenv("CRIMEN_AMG_DIR", ".")
out <- file.path(d06, "07 Datos abiertos"); for (s in c("datos", "resultados", "codigo", "documentos", "documentos/figuras")) dir.create(file.path(out, s), recursive = TRUE, showWarnings = FALSE)
g <- readRDS(file.path(d06, "ss_geom.rds")); ss <- readRDS(file.path(d06, "ss_full.rds")); sc <- readRDS(file.path(d06, "segmentos_covariables_fase3.rds"))
inv <- readRDS(file.path(d06, "inventario_cierres_segmentos.rds")); sit <- readRDS(file.path(d06, "segmentos_situacion_cierre.rds")); ca <- readRDS(file.path(d06, "crime_asignado_segmento.rds"))
stopifnot(identical(ss$Depthmap_Ref, sc$Depthmap_Ref), identical(ss$Depthmap_Ref, inv$Depthmap_Ref), identical(ss$Depthmap_Ref, sit$Depthmap_Ref), identical(ss$Depthmap_Ref, g$Depthmap_Ref))
N <- nrow(ss); cnt <- function(idx) { v <- integer(N); t <- data.table(seg = idx)[, .N, by = seg]; v[t$seg] <- t$N; v }
cat7 <- fifelse(inv$enclave9, "fraccionamiento_cerrado", fifelse(inv$enclave9_chico, "coto_mediano", fifelse(inv$s_inegi9, "privada", "sin_cierre")))
S <- data.table(id_segmento = ss$Depthmap_Ref, longitud_m = round(ss$seg_length_m, 1),
  conectividad = ss$Connectivity, integracion_r50 = ss$T1024_Integration_R50_step, eleccion_r50 = ss$T1024_Choice_R50_step, integracion_r3 = ss$T1024_Integration_R3_step, eleccion_r3 = ss$T1024_Choice_R3_step,
  hexagono = sc$hex, nse_2022 = round(sc$Score_2022, 3), densidad_hex = round(sc$dens_hex, 2), negocios_segmento = sc$denue_seg, negocios_hexagono = sc$denue_hex,
  cierre = cat7, cierre_origen = fifelse(inv$retirado_sin_vivienda, "retirado: camino rural", fifelse(!is.na(inv$retirado_auditoria_riesgo), paste0("retirado: ", inv$retirado_auditoria_riesgo, " (auditoria dirigida)"), fifelse(inv$retirado_no_residencial, "retirado: no residencial o abierto (auditoria)", sub("inventario previo (casetas, censo)", "casetas y plumas o Censo 2020", inv$origen7, fixed = TRUE)))), cierre_id_conjunto = inv$enclave9_id, cierre_km_grupo = inv$enclave9_km, situacion_modelo = as.character(sit$situacion), dist_fracc_cerrado_m = round(sit$d_enclave), vialidad_principal = inv$publica,
  delitos_todos = sc$n_all, delitos_sin_punto_generico = sc$n_lt10,
  homicidio = cnt(ca[n_pt < 10 & delito == "Homicidio doloso"]$seg), robo_persona = cnt(ca[n_pt < 10 & delito == "Robo a persona"]$seg), robo_vehiculo = cnt(ca[n_pt < 10 & delito == "Robo a vehiculos particulares"]$seg),
  robo_casa = cnt(ca[n_pt < 10 & delito == "Robo casa habitacion"]$seg), robo_negocio = cnt(ca[n_pt < 10 & delito == "Robo a negocio"]$seg), violencia_familiar = cnt(ca[n_pt < 10 & delito == "Violencia familiar"]$seg), lesiones_dolosas = cnt(ca[n_pt < 10 & delito == "Lesiones dolosas"]$seg),
  robo_int_vehiculo = cnt(ca[n_pt < 10 & delito == "Robo a int de vehiculos"]$seg), robo_autopartes = cnt(ca[n_pt < 10 & delito == "Robo de autopartes"]$seg), robo_motocicleta = cnt(ca[n_pt < 10 & delito == "Robo de motocicleta"]$seg),
  abuso_sexual_infantil = cnt(ca[n_pt < 10 & delito == "Abuso sexual infantil"]$seg), violacion = cnt(ca[n_pt < 10 & delito == "Violacion"]$seg), feminicidio = cnt(ca[n_pt < 10 & delito == "Feminicidio"]$seg))
fwrite(S, file.path(out, "datos", "segmentos_amg.csv.gz"))
fwrite(ca[, .(fecha, delito, lon = x, lat = y, colonia, municipio, registros_en_el_punto = n_pt, id_segmento = ss$Depthmap_Ref[seg], dist_segmento_m = round(dist_m, 1))], file.path(out, "datos", "delitos_registros_asignados.csv.gz"))
st_write(st_sf(id_segmento = S$id_segmento, cierre = S$cierre, situacion_modelo = S$situacion_modelo, geometry = st_geometry(g)), file.path(out, "datos", "red_segmentos_amg.gpkg"), layer = "segmentos", delete_dsn = TRUE, quiet = TRUE)
# delitos por hexagono y tipo (incluye tipos sensibles solo a esta escala)
hx <- st_transform(readRDS(file.path(d06, "hex_amg_insumo.rds")), 32613); hx$hexagono <- seq_len(nrow(hx))
H <- data.table(hexagono = sc$hex[ca$seg], delito = ca$delito, generico = ca$n_pt >= 10)[!is.na(hexagono) & generico == FALSE, .N, by = .(hexagono, delito)]
fwrite(dcast(H, hexagono ~ delito, value.var = "N", fill = 0), file.path(out, "datos", "delitos_por_hexagono.csv"))
st_write(hx[, "hexagono"], file.path(out, "datos", "hexagonos_amg.gpkg"), delete_dsn = TRUE, quiet = TRUE)
# colonias, tendencia, correcciones manuales
hc <- readRDS(file.path(d06, "homicidio_por_colonia.rds"))$R
fwrite(hc[order(-hom), .(municipio, colonia, poblacion_aprox = round(pob), manzanas, nse_medio = round(nse, 2), homicidios = hom, delitos_registrados = delitos, tasa_homicidio_100mil_anual = round(tasa, 1), lat = round(lat, 5), lon = round(lon, 5))], file.path(out, "datos", "homicidio_por_colonia.csv"), bom = TRUE)
fwrite(readRDS(file.path(d06, "tendencia_2020_2025.rds")), file.path(out, "datos", "tendencia_2020_2025.csv"), bom = TRUE)
file.copy(file.path(d06, "06 Auditoria final", c("cotos_manuales.gpkg", "estado_correcciones.csv")), file.path(out, "datos", c("poligonos_manuales.gpkg", "estado_correcciones.csv")), overwrite = TRUE)
file.copy(file.path(d06, "06 Auditoria final", "retirados_brechas_v8.gpkg"), file.path(out, "datos", "retirados_brechas.gpkg"), overwrite = TRUE)
file.copy(file.path(d06, "08 Auditoria categorias", c("retirados_no_residenciales_v9.gpkg", "retirados_auditoria_riesgo_v9b.gpkg", "auditoria_categorias_auditado MRR.csv", "auditoria_riesgo_error_AuditadoMRR.csv")), file.path(out, "datos", c("retirados_no_residenciales.gpkg", "retirados_auditoria_dirigida.gpkg", "auditoria_categorias_auditado MRR.csv", "auditoria_riesgo_error_AuditadoMRR.csv")), overwrite = TRUE)
fwrite(readRDS(file.path(d06, "08 Auditoria categorias", "sensibilidad_auditoria_riesgo.rds"))[, esc := fifelse(esc == "A_v9", "A_sin_auditoria_dirigida", esc)], file.path(out, "resultados", "sensibilidad_peor_caso_auditoria.csv"), bom = TRUE)
file.copy(file.path(d06, "09 Auditoria tipos de cierre", c("auditoria_tipos_cierre.gpkg", "estilo_segmentos_tipo_cierre.qml", "estilo_conjuntos_tipo_cierre.qml", "consulta_overpass_osm.txt")), file.path(out, "datos"), overwrite = TRUE)
if (file.exists(file.path(d06, "sensibilidad_umbral_tamano.rds"))) { X2 <- readRDS(file.path(d06, "sensibilidad_umbral_tamano.rds")); fwrite(X2$coefs, file.path(out, "resultados", "sensibilidad_umbral_tamano.csv"), bom = TRUE) }
X3 <- readRDS(file.path(d06, "densidad_cierres.rds")); fwrite(X3$coefs, file.path(out, "resultados", "sensibilidad_densidad.csv"), bom = TRUE); fwrite(X3$desc, file.path(out, "resultados", "densidad_por_categoria.csv"), bom = TRUE)
# resultados
rd <- function(n) readRDS(file.path(d06, paste0(n, ".rds"))); w <- function(x, n) fwrite(x, file.path(out, "resultados", n), bom = TRUE)
a <- rd("experimentos_fase4_cierres"); h <- rd("experimentos_fase4_homicidio"); p <- rd("privatizacion_seguridad_homicidio"); m <- rd("homicidio_microregiones"); mo <- rd("morfologia_una_entrada"); rn <- rd("robo_negocio_por_establecimiento")
w(rbind(a$coefs, h$coefs), "coeficientes_modelos_por_delito.csv"); w(a$desc, "descriptivos_por_situacion.csv"); w(p$coefs, "coeficientes_homicidio_nse_cierre.csv"); w(p$tasas, "homicidio_cerrado_abierto_por_nse_sin_escalar.csv")
w(m$por_sit, "tasa_homicidio_por_situacion.csv"); w(mo$coefs, "coeficientes_una_entrada_sin_cierre.csv"); w(mo$desc, "descriptivos_una_entrada_sin_cierre.csv"); w(rn$neg_por_est, "robo_negocio_por_establecimiento.csv")
w(rd("heterogeneidad_resultados"), "heterogeneidad_por_estrato.csv"); w(rd("robo_casa_por_tamano")$coefs, "diferencia_por_tamano_conjunto.csv")
writeLines(sprintf("anios_periodo=%.3f\nfactor_escala_homicidio=%.4f", m$anios, m$factor_esc), file.path(out, "resultados", "parametros.txt"))
# codigo y documentos
cod <- c("inventario_cierres_v7.R", "inventario_cierres_v8.R", "inventario_cierres_v9.R", "inventario_cierres_v9b.R", "lista_riesgo_error.R", "sensibilidad_auditoria_riesgo.R", "sensibilidad_umbral_tamano.R", "capa_auditoria_tipos_cierre.R", "densidad_cierres.R", "negocio_borde.R", "tablas_paper.R", "robo_casa_por_tamano.R", "heterogeneidad_resultados.R", "figuras_v2.R", "experimentos_fase4_cierres.R", "experimentos_fase4_homicidio.R", "robo_negocio_por_establecimiento.R", "privatizacion_seguridad_homicidio.R", "homicidio_microregiones.R", "morfologia_una_entrada.R", "figuras_substack.R", "paquete_datos_abiertos.R")
file.copy(file.path(d06, cod), file.path(out, "codigo"), overwrite = TRUE)
ff <- list.files(out, recursive = TRUE); saveRDS(data.table(archivo = ff, MB = round(file.size(file.path(out, ff)) / 1e6, 2)), file.path(d06, "paquete_abierto_listado.rds"))

