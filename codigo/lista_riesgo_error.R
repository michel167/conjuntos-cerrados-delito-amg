# lista_riesgo_error.R — puntaje de senales de error por conjunto cerrado (inventario v9), validacion contra la auditoria por muestra
# y lista de conjuntos de mayor riesgo para la auditoria dirigida (auditoria_riesgo_error.csv / .gpkg).
d06 <- Sys.getenv("CRIMEN_AMG_DIR", "."); out <- file.path(d06, "08 Auditoria categorias")
suppressMessages({library(sf); library(data.table)})
g <- readRDS(file.path(d06, "ss_geom.rds")); inv <- readRDS(file.path(d06, "inventario_cierres_segmentos.rds")); ss <- readRDS(file.path(d06, "ss_full.rds")); R <- readRDS(file.path(d06, "senales_no_residencial.rds"))
a <- readRDS(file.path(out, "auditoria_con_contexto.rds"))
c9 <- if ("enclave9_v9" %in% names(inv)) list(inv$enclave9_v9, inv$enclave9_chico_v9, inv$s_inegi9_v9) else list(inv$enclave9, inv$enclave9_chico, inv$s_inegi9)   # usa v9 previo a la auditoria dirigida
nse <- st_transform(st_set_crs(st_set_crs(readRDS(file.path(d06, "nse_raw.rds")), NA), 6372), 32613); xyz <- st_coordinates(st_point_on_surface(st_geometry(st_make_valid(nse)))); POB <- as.numeric(nse$POBTOT); POB[is.na(POB)] <- 0
cen0 <- st_coordinates(st_transform(st_sfc(st_point(c(-103.3475, 20.6767)), crs = 4326), 32613))
pob1 <- function(X, Y) vapply(seq_along(X), function(i) sum(POB[(xyz[,1]-X[i])^2 + (xyz[,2]-Y[i])^2 <= 1e6]), numeric(1))
sc <- function(pob, km, n_ind, n_nores, dc, p1, posm) 2*(pob==0) + 1*(pob/km<50) + 2*(n_ind>=1) + 1*(n_nores>=1 & pob==0) + 1*(dc>15) + 1*(p1<6000) + 1*(posm==1)
# validacion a nivel de conjunto v8 contra la auditoria por muestra (120 casos)
i8 <- which(!is.na(inv$enclave8_id)); c8 <- st_coordinates(st_centroid(st_geometry(g)[i8]))
S8 <- data.table(v8 = inv$enclave8_id[i8], x = c8[,1], y = c8[,2], osm = grepl("^OSM", inv$origen7[i8]), g9 = inv$enclave9_id[i8])
G8 <- merge(S8[, .(x = mean(x), y = mean(y), p_osm = mean(osm), g9 = g9[!is.na(g9)][1]), by = v8], R[, .(v8 = id, km, pob, n_nores, n_ind)], by = "v8")
G8[, dc := sqrt((x-cen0[1])^2 + (y-cen0[2])^2)/1000]; G8[, p1 := pob1(x, y)]; G8[, riesgo := sc(pob, km, n_ind, n_nores, dc, p1, p_osm)]
ap <- st_coordinates(st_transform(st_as_sf(a, coords = c("lon","lat"), crs = 4326), 32613))
nn <- st_nearest_feature(st_as_sf(data.frame(ap), coords = c("X","Y"), crs = 32613), st_geometry(g)[i8])
a[, v8 := inv$enclave8_id[i8][nn]]; a[, g9 := inv$enclave9_id[i8][nn]]; a <- merge(a, G8[, .(v8, riesgo)], by = "v8", all.x = TRUE)
saveRDS(list(a = a, ev = a[, .(n = .N, error = sum(tipo != "residencial cerrado")), by = riesgo][order(riesgo)]), file.path(out, "validacion_riesgo.rds"))
# puntaje por conjunto v9
ic <- which(c9[[1]] | c9[[2]] | c9[[3]]); cxy <- st_coordinates(st_centroid(st_geometry(g)[ic]))
S <- data.table(g9 = inv$enclave9_id[ic], v8 = inv$enclave8_id[ic], L = ss$seg_length_m[ic], x = cxy[,1], y = cxy[,2], osm = grepl("^OSM", inv$origen7[ic]))
Gg <- S[, .(km = sum(L)/1000, x = mean(x), y = mean(y), p_osm = mean(osm), tramos = .N), by = g9]
agg <- merge(unique(S[!is.na(v8), .(g9, v8)]), R[, .(v8 = id, pob, n_nores, n_ind, n_grandes_nores)], by = "v8")[, .(pob = sum(pob), n_nores = sum(n_nores), n_ind = sum(n_ind), n_grandes = sum(n_grandes_nores)), by = g9]
Gg <- merge(Gg, agg, by = "g9", all.x = TRUE); for (v in c("pob","n_nores","n_ind","n_grandes")) set(Gg, which(is.na(Gg[[v]])), v, 0)
Gg[, dist_centro_km := sqrt((x-cen0[1])^2 + (y-cen0[2])^2)/1000]; Gg[, pob_1km := pob1(x, y)]; Gg[, riesgo := sc(pob, km, n_ind, n_nores, dist_centro_km, pob_1km, p_osm)]
ll <- st_coordinates(st_transform(st_as_sf(Gg[, .(x, y)], coords = c("x","y"), crs = 32613), 4326)); Gg[, `:=`(lat = round(ll[,2], 6), lon = round(ll[,1], 6))]
Gg[, categoria := fifelse(km < 0.3, "privada", fifelse(km < 1.5, "coto mediano", "fraccionamiento"))]; Gg[, auditado := g9 %in% a$g9]
saveRDS(Gg, file.path(out, "riesgo_por_conjunto_v9.rds"))
# lista para auditar: no auditados, riesgo >= 4, cotos medianos primero
L <- Gg[!auditado & riesgo >= 4 & categoria != "privada"][, prio := fifelse(categoria == "coto mediano", 1L, 2L)]; setorder(L, prio, -riesgo, -km)
L[, caso := sprintf("R%03d", .I)]; L[, lote := (.I - 1L) %/% 50L + 1L]
L[, senales := trimws(paste0(fifelse(pob == 0, "sin poblacion en manzanas colindantes; ", fifelse(pob/km < 50, "muy poca poblacion por km; ", "")), fifelse(n_ind >= 1, paste0(n_ind, " establecimientos industriales; "), ""),
  fifelse(n_nores >= 1 & n_ind == 0, paste0(n_nores, " establecimientos no residenciales; "), ""), fifelse(dist_centro_km > 15, "a mas de 15 km del centro; ", ""), fifelse(pob_1km < 6000, "entorno poco poblado (1 km); ", ""), fifelse(p_osm == 1, "solo proviene de OSM acceso privado", "")))]
L[, `:=`(mapa = sprintf("https://www.google.com/maps?q=%.6f,%.6f", lat, lon), street_view = sprintf("https://www.google.com/maps/@?api=1&map_action=pano&viewpoint=%.6f,%.6f", lat, lon), es_cerrado = "", tipo_real = "", control_acceso = "", nota = "")]
X <- L[, .(caso, lote, categoria, riesgo, km = round(km, 2), tramos, senales, dist_centro_km = round(dist_centro_km, 1), pob, pob_1km = round(pob_1km), n_nores, n_ind, lat, lon, mapa, street_view, es_cerrado, tipo_real, control_acceso, nota, g9)]
fwrite(X, file.path(out, "auditoria_riesgo_error.csv"), bom = TRUE)
geo <- st_sf(g9 = inv$enclave9_id[ic], geometry = st_geometry(g)[ic]); geo <- geo[geo$g9 %in% X$g9, ]; geo <- aggregate(geo, by = list(gg = geo$g9), FUN = function(x) x[1]); geo$g9 <- geo$gg; geo$gg <- NULL
st_write(merge(geo, X, by = "g9"), file.path(out, "auditoria_riesgo_error.gpkg"), delete_dsn = TRUE, quiet = TRUE)

