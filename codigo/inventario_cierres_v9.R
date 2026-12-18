# inventario_cierres_v9.R — (8 oct 2026) aplica la auditoria por categorias (08 Auditoria categorias):
#  1. Retira conjuntos no residenciales: los marcados en la auditoria (no cerrados o no residenciales) y los que no tienen poblacion censal
#     a 60 m y tienen 2 o mas establecimientos industriales, de mayoreo o bodega, o 1 o mas no residenciales de 51+ empleados (DENUE).
#  2. Une conjuntos cerrados "hermanos": los que se conectan a la misma calle local abierta de 200 m o menos (privadas contiguas).
#  3. Clasifica por kilometros de calle cerrada del grupo, no por numero de tramos.
suppressMessages({library(sf); library(data.table); library(igraph)})
d06 <- Sys.getenv("CRIMEN_AMG_DIR", ".")
g <- readRDS(file.path(d06, "ss_geom.rds")); inv <- readRDS(file.path(d06, "inventario_cierres_segmentos.rds")); ss <- readRDS(file.path(d06, "ss_full.rds")); N <- nrow(inv); ids <- readRDS(file.path(d06, "v9_ids.rds"))
cerr8 <- inv$enclave8 | inv$enclave8_chico | inv$s_inegi8
quita <- cerr8 & inv$enclave8_id %in% c(ids$quita_aud, ids$quita_regla); cerr <- cerr8 & !quita
xy <- as.data.table(st_coordinates(st_geometry(g))); ends <- xy[, .(x0 = X[1], y0 = Y[1], x1 = X[.N], y1 = Y[.N]), by = L1]; k0 <- paste(round(ends$x0), round(ends$y0)); k1 <- paste(round(ends$x1), round(ends$y1))
ic <- which(cerr); G <- graph_from_data_frame(data.table(a = k0[ic], b = k1[ic]), directed = FALSE); cm <- components(G); comp <- integer(N); comp[ic] <- cm$membership[match(k0[ic], V(G)$name)]
nodo_comp <- unique(rbind(data.table(k = k0[ic], c = comp[ic]), data.table(k = k1[ic], c = comp[ic])))
ab <- which(!cerr & !inv$publica & ss$seg_length_m <= 200)
pr <- rbind(data.table(s = ab, k = k0[ab]), data.table(s = ab, k = k1[ab]))[nodo_comp, on = "k", nomatch = 0][, .(c = unique(c)), by = s][, if (.N >= 2) .(a = c[-.N], b = c[-1]), by = s]
H <- graph_from_data_frame(rbind(data.table(a = unique(comp[ic]), b = unique(comp[ic])), pr[, .(a, b)]), directed = FALSE); grp <- components(H)$membership
gid <- integer(N); gid[ic] <- as.integer(grp[as.character(comp[ic])])
kmg <- tapply(ss$seg_length_m[ic], gid[ic], sum) / 1000; km_seg <- numeric(N); km_seg[ic] <- kmg[as.character(gid[ic])]
inv[, `:=`(enclave9 = cerr & km_seg >= 1.5, enclave9_chico = cerr & km_seg >= 0.3 & km_seg < 1.5, s_inegi9 = cerr & km_seg < 0.3, enclave9_id = fifelse(cerr, gid, NA_integer_), enclave9_km = round(km_seg, 3), retirado_no_residencial = quita)]
saveRDS(inv, file.path(d06, "inventario_cierres_segmentos.rds"))
st_write(st_sf(inv[cerr, .(Depthmap_Ref, enclave9, enclave9_chico, enclave9_id, enclave9_km, s_inegi9, origen7)], geometry = st_geometry(g)[cerr]), file.path(d06, "cierres_v9_segmentos.gpkg"), delete_dsn = TRUE, quiet = TRUE)
st_write(st_sf(inv[quita, .(Depthmap_Ref, origen7, enclave8_id)], geometry = st_geometry(g)[quita]), file.path(d06, "08 Auditoria categorias", "retirados_no_residenciales_v9.gpkg"), delete_dsn = TRUE, quiet = TRUE)
c8 <- fifelse(inv$enclave8, "fracc", fifelse(inv$enclave8_chico, "coto", fifelse(inv$s_inegi8, "privada", "sin"))); c9 <- fifelse(inv$enclave9, "fracc", fifelse(inv$enclave9_chico, "coto", fifelse(inv$s_inegi9, "privada", "sin")))
saveRDS(list(trans = table(v8 = c8, v9 = c9), km8 = tapply(ss$seg_length_m, c8, sum) / 1000, km9 = tapply(ss$seg_length_m, c9, sum) / 1000, retirados = sum(quita), km_ret = sum(ss$seg_length_m[quita]) / 1000,
  grupos = length(kmg), comps = length(unique(comp[ic])), uniones = nrow(pr)), file.path(d06, "inventario_v9_resumen.rds"))

