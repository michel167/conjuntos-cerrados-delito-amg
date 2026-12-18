# inventario_cierres_v8.R — (7 oct 2026) retira de las calles cerradas las brechas y caminos lineales fuera de zona habitada.
#  Se retira una calle cerrada si esta a mas de 100 m de una manzana con poblacion (Censo 2020) Y pertenece a un tramo lineal.
#  Excepcion: lo verificado por el usuario en Street View o agregado a mano se conserva (puede ser desarrollo posterior al censo).
suppressMessages({library(sf); library(data.table); library(igraph)})
d06 <- Sys.getenv("CRIMEN_AMG_DIR", ".")
g <- readRDS(file.path(d06, "ss_geom.rds")); inv <- readRDS(file.path(d06, "inventario_cierres_segmentos.rds")); ss <- readRDS(file.path(d06, "ss_full.rds")); N <- nrow(inv)
nse <- st_transform(st_set_crs(st_set_crs(readRDS(file.path(d06, "nse_raw.rds")), NA), 6372), 32613); mzp <- st_make_valid(nse[!is.na(nse$POBTOT) & nse$POBTOT > 0, "POBTOT"])
cerr7 <- inv$enclave7 | inv$enclave7_chico | inv$s_inegi7; ic <- which(cerr7); cen <- st_centroid(st_geometry(g)[ic])
nn <- st_nearest_feature(cen, mzp); dm <- numeric(N); dm[ic] <- as.numeric(st_distance(cen, st_geometry(mzp)[nn], by_element = TRUE))
UMBRAL_M <- 100; protegido <- grepl("^manual agregar|verificado en Street View \\(si\\)", inv$origen7)
xy <- as.data.table(st_coordinates(st_geometry(g))); ends <- xy[, .(x0 = X[1], y0 = Y[1], x1 = X[.N], y1 = Y[.N]), by = L1]; k0 <- paste(round(ends$x0), round(ends$y0)); k1 <- paste(round(ends$x1), round(ends$y1))
# Solo se retiran los tramos lejanos que ademas son lineales (brechas): menos de 2 cruces por kilometro en su conjunto conectado.
lej <- which(cerr7 & dm > UMBRAL_M & !protegido); Gl <- graph_from_data_frame(data.table(a = k0[lej], b = k1[lej]), directed = FALSE); cl <- components(Gl); ml <- cl$membership[match(k0[lej], V(Gl)$name)]
kmc <- tapply(ss$seg_length_m[lej], ml, sum) / 1000; crz <- tapply(degree(Gl) >= 3, cl$membership, sum); lineal <- (crz[names(kmc)] / kmc) < 2
fuera <- rep(FALSE, N); fuera[lej] <- lineal[as.character(ml)]; cerr <- cerr7 & !fuera
i2 <- which(cerr); G <- graph_from_data_frame(data.table(a = k0[i2], b = k1[i2]), directed = FALSE); cm <- components(G); mb <- cm$membership[match(k0[i2], V(G)$name)]; nseg <- table(mb)
tam <- integer(N); tam[i2] <- as.integer(nseg[as.character(mb)]); id <- rep(NA_integer_, N); id[i2] <- as.integer(mb)
inv[, `:=`(enclave8 = cerr & tam >= 50L, enclave8_chico = cerr & tam >= 10L & tam < 50L, s_inegi8 = cerr & tam < 10L, enclave8_id = id, enclave8_tam = tam, dist_manzana_habitada_m = round(dm), retirado_sin_vivienda = fuera)]
saveRDS(inv, file.path(d06, "inventario_cierres_segmentos.rds"))
st_write(st_sf(inv[cerr, .(Depthmap_Ref, enclave8, enclave8_chico, enclave8_id, s_inegi8, origen7)], geometry = st_geometry(g)[cerr]), file.path(d06, "cierres_v8_segmentos.gpkg"), delete_dsn = TRUE, quiet = TRUE)
st_write(st_sf(inv[fuera, .(Depthmap_Ref, origen7, dist_manzana_habitada_m, tam7 = enclave7_tam)], geometry = st_geometry(g)[fuera]), file.path(d06, "06 Auditoria final", "retirados_brechas_v8.gpkg"), delete_dsn = TRUE, quiet = TRUE)
c7 <- fifelse(inv$enclave7, "coto", fifelse(inv$enclave7_chico, "coto_pequeno", fifelse(inv$s_inegi7, "calle_cerrada", "sin_cierre"))); c8 <- fifelse(inv$enclave8, "coto", fifelse(inv$enclave8_chico, "coto_pequeno", fifelse(inv$s_inegi8, "calle_cerrada", "sin_cierre")))
saveRDS(list(trans = table(v7 = c7, v8 = c8), km7 = tapply(ss$seg_length_m, c7, sum) / 1000, km8 = tapply(ss$seg_length_m, c8, sum) / 1000, retirados = sum(fuera), km_ret = sum(ss$seg_length_m[fuera]) / 1000,
  por_origen = table(sub(":.*", "", inv$origen7[fuera])), protegidos_lejos = sum(cerr7 & dm > UMBRAL_M & protegido), dist = quantile(dm[fuera], c(.1, .5, .9)), por_tam = table(cut(inv$enclave7_tam[fuera], c(0, 9, 49, 199, Inf)))), file.path(d06, "inventario_v8_resumen.rds"))

