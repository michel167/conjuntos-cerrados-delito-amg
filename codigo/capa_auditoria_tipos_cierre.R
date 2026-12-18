# capa_auditoria_tipos_cierre.R — capa para auditar en QGIS el TIPO de cierre de cada conjunto (pluma, porton, solo etiqueta, etc.)
# y las calles restringidas de OSM que NO entraron al inventario (posibles omisiones). Salida: 09 Auditoria tipos de cierre/
suppressMessages({library(sf); library(data.table)})
d06 <- Sys.getenv("CRIMEN_AMG_DIR", "."); out <- file.path(d06, "09 Auditoria tipos de cierre"); dir.create(out, showWarnings = FALSE)
g <- readRDS(file.path(d06, "ss_geom.rds")); inv <- readRDS(file.path(d06, "inventario_cierres_segmentos.rds")); ss <- readRDS(file.path(d06, "ss_full.rds"))
op <- st_transform(st_read(file.path(d06, "osm_calles_privadas.gpkg"), quiet = TRUE), 32613); bar <- st_transform(st_read(file.path(d06, "osm_barreras.gpkg"), quiet = TRUE), 32613)
clases_usadas <- c("residential", "living_street", "unclassified", "tertiary", "road")   # clases de OSM que entraron al inventario (inventario_cierres_v2.R)
cerr <- inv$enclave9 | inv$enclave9_chico | inv$s_inegi9
ret <- fifelse(!is.na(inv$retirado_auditoria_riesgo), paste("retirado: auditoria dirigida,", inv$retirado_auditoria_riesgo),
       fifelse(inv$retirado_no_residencial %in% TRUE, "retirado: no residencial (regla DENUE o auditoria por muestra)",
       fifelse(inv$retirado_sin_vivienda %in% TRUE, "retirado: brecha o camino rural", NA_character_)))
S <- which(cerr | !is.na(ret)); gS <- st_geometry(g)[S]
# 1. etiqueta OSM mas cercana (<= 10 m)
nn <- st_nearest_feature(st_centroid(gS), op); dd <- as.numeric(st_distance(st_centroid(gS), st_geometry(op)[nn], by_element = TRUE)); ok <- dd <= 10
T <- data.table(seg = S, id_segmento = inv$Depthmap_Ref[S], id_conjunto = inv$enclave9_id[S], km_conjunto = inv$enclave9_km[S], longitud_m = round(ss$seg_length_m[S], 1),
  estado = fifelse(cerr[S], "cerrado (inventario vigente)", ret[S]), origen = inv$origen7[S],
  osm_highway = fifelse(ok, op$highway[nn], NA_character_), osm_access = fifelse(ok, op$access[nn], NA_character_), osm_id = fifelse(ok, as.character(op$id[nn]), NA_character_))
T[, categoria := fifelse(estado != "cerrado (inventario vigente)", "-", fifelse(km_conjunto < 0.3, "privada (<0.3 km)", fifelse(km_conjunto < 1.5, "coto mediano (0.3-1.5 km)", "fraccionamiento (>=1.5 km)")))]
# 2. barreras OSM -> conjunto cerrado mas cercano (<= 25 m)
ic <- which(cerr); nb <- st_nearest_feature(bar, st_geometry(g)[ic]); db <- as.numeric(st_distance(bar, st_geometry(g)[ic][nb], by_element = TRUE))
B <- data.table(barrier = bar$barrier, access = bar$access, id_conjunto = fifelse(db <= 25, inv$enclave9_id[ic][nb], NA_integer_), dist_m = round(db, 1))
nb_g <- B[!is.na(id_conjunto), .(n_pluma = sum(barrier == "lift_gate"), n_porton = sum(barrier %in% c("gate", "swing_gate"))), by = id_conjunto]
T <- merge(T, nb_g, by = "id_conjunto", all.x = TRUE); T[is.na(n_pluma), n_pluma := 0L]; T[is.na(n_porton), n_porton := 0L]
T[, etiqueta_grupo := any(!is.na(osm_access) & osm_access %in% c("private", "no", "residents", "permit", "destination")), by = id_conjunto]
T[, manual_grupo := any(grepl("^manual", origen)), by = id_conjunto]
T[, tipo_cierre := fifelse(estado != "cerrado (inventario vigente)", "R retirado",
  fifelse(n_pluma > 0 & n_porton > 0, "1 pluma y porton (barrera en OSM)", fifelse(n_pluma > 0, "2 pluma (barrera en OSM)", fifelse(n_porton > 0, "3 porton o reja (barrera en OSM)",
  fifelse(etiqueta_grupo, "4 solo etiqueta de acceso en OSM, sin barrera mapeada", fifelse(manual_grupo, "5 poligono manual verificado", "6 solo inventario previo (Censo, casetas), sin etiqueta ni barrera OSM"))))))]
T[, osm_clase_usada := osm_highway %in% clases_usadas]
T[, `:=`(tipo_real = "", correcto = "", nota = "")]
setorder(T, seg); geomT <- st_geometry(g)[T$seg]; T[, seg := NULL]
st_write(st_sf(T, geometry = geomT), file.path(out, "auditoria_tipos_cierre.gpkg"), layer = "segmentos", delete_dsn = TRUE, quiet = TRUE)
# 3. un punto por conjunto (para auditar conjunto por conjunto)
cc <- st_coordinates(st_centroid(geomT)); T[, `:=`(x = cc[,1], y = cc[,2])]
Cj <- T[estado == "cerrado (inventario vigente)", .(categoria = categoria[1], km = round(km_conjunto[1], 2), tramos = .N, tipo_cierre = tipo_cierre[1], n_pluma = n_pluma[1], n_porton = n_porton[1],
  pct_osm_privado = round(100 * mean(osm_access %in% "private")), origen_principal = names(sort(table(origen), decreasing = TRUE))[1], x = x[which.min((x - mean(x))^2 + (y - mean(y))^2)], y = y[which.min((x - mean(x))^2 + (y - mean(y))^2)]), by = id_conjunto]
pc <- st_as_sf(Cj, coords = c("x", "y"), crs = 32613); ll <- st_coordinates(st_transform(pc, 4326))
pc$mapa <- sprintf("https://www.google.com/maps?q=%.6f,%.6f", ll[,2], ll[,1]); pc$street_view <- sprintf("https://www.google.com/maps/@?api=1&map_action=pano&viewpoint=%.6f,%.6f", ll[,2], ll[,1])
pc$tipo_real <- ""; pc$correcto <- ""; pc$nota <- ""
st_write(pc, file.path(out, "auditoria_tipos_cierre.gpkg"), layer = "conjuntos", append = FALSE, quiet = TRUE)
# 4. barreras OSM
st_write(st_sf(B, geometry = st_geometry(bar)), file.path(out, "auditoria_tipos_cierre.gpkg"), layer = "barreras_osm", append = FALSE, quiet = TRUE)
# 5. calles restringidas de OSM que no coinciden con ningun tramo cerrado (posibles omisiones)
no <- st_nearest_feature(st_centroid(st_geometry(op)), st_geometry(g)[ic]); dno <- as.numeric(st_distance(st_centroid(st_geometry(op)), st_geometry(g)[ic][no], by_element = TRUE))
O <- op[dno > 15, c("id", "highway", "access", "name")]; O$dist_a_cerrado_m <- round(dno[dno > 15]); O$clase_usada <- O$highway %in% clases_usadas
O$por_que_no_entro <- ifelse(!O$clase_usada, paste0("clase OSM no usada (", O$highway, ")"), ifelse(!(O$access %in% c("private")), paste0("acceso '", O$access, "'"), "clase y acceso validos: revisar (red vial, vialidad principal o retirada)"))
O$tipo_real <- ""; O$correcto <- ""; O$nota <- ""
st_write(O, file.path(out, "auditoria_tipos_cierre.gpkg"), layer = "osm_restringidas_no_incluidas", append = FALSE, quiet = TRUE)
saveRDS(list(tipos_conjunto = Cj[, .N, by = .(categoria, tipo_cierre)][order(categoria, tipo_cierre)], km_tipo = T[, .(km = round(sum(longitud_m)/1000)), by = tipo_cierre][order(tipo_cierre)],
  barreras = B[, .(n = .N, asignadas = sum(!is.na(id_conjunto))), by = barrier], omisiones = as.data.table(st_drop_geometry(O))[, .(n = .N), by = por_que_no_entro][order(-n)]),
  file.path(out, "resumen_tipos_cierre.rds"))

