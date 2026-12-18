# robo_casa_por_tamano.R — robo a casa habitacion segun el tamano del conjunto cerrado.
suppressMessages({library(sf); library(data.table); library(MASS); library(sandwich)})
d06 <- Sys.getenv("CRIMEN_AMG_DIR", ".")
lf <- file.path(d06, "casa_tam_log.txt"); cat("", file = lf); lg <- function(...) cat(format(Sys.time(), "%H:%M:%S"), ..., "\n", file = lf, append = TRUE)
g <- readRDS(file.path(d06, "ss_geom.rds")); ss <- readRDS(file.path(d06, "ss_full.rds")); sc <- readRDS(file.path(d06, "segmentos_covariables_fase3.rds"))
inv <- readRDS(file.path(d06, "inventario_cierres_segmentos.rds")); sit <- readRDS(file.path(d06, "segmentos_situacion_cierre.rds")); ca <- readRDS(file.path(d06, "crime_asignado_segmento.rds"))
N <- nrow(ss); z <- function(v) as.numeric(scale(v)); cnt <- function(idx) { v <- integer(N); t <- data.table(seg = idx)[, .N, by = seg]; v[t$seg] <- t$N; v }
cerr <- inv$enclave9 | inv$enclave9_chico | inv$s_inegi9
tam <- fifelse(!cerr, "0 sin cierre", fifelse(inv$enclave9_km < 0.1, "1 privada de menos de 100 m", fifelse(inv$enclave9_km < 0.3, "2 privada de 100 a 300 m", fifelse(inv$enclave9_km < 1.5, "3 coto de 0.3 a 1.5 km", fifelse(inv$enclave9_km < 6, "4 fraccionamiento de 1.5 a 6 km", "5 fraccionamiento de 6 km o mas")))))
situ <- as.character(sit$situacion); cat7 <- fifelse(cerr, tam, fifelse(situ %in% c("enclave", "enclave_chico", "calle_cerrada_vecinos"), "abierto", situ))   # control_blando, avenida y perimetros se conservan
nse <- st_transform(st_set_crs(st_set_crs(readRDS(file.path(d06, "nse_raw.rds")), NA), 6372), 32613); mz_p <- st_point_on_surface(st_geometry(st_make_valid(nse)))
seg_c <- st_centroid(st_geometry(g)); mun <- substr(nse$CVEGEO, 3, 5)[st_nearest_feature(seg_c, mz_p)]
tipos <- c(casa = "Robo casa habitacion", vehiculo = "Robo a vehiculos particulares", persona = "Robo a persona", vfam = "Violencia familiar")
d <- data.table(Int = ss$T1024_Integration_R50_step, Cho = ss$T1024_Choice_R50_step, Con = ss$Connectivity, L = ss$seg_length_m, mun = mun, cat7 = cat7, sc[, .(hex, zona, Score_2022, dens_hex, denue_seg, denue_hex)])
for (k in names(tipos)) set(d, j = paste0("y_", k), value = cnt(ca[n_pt < 10 & delito == tipos[k]]$seg))
d <- d[!is.na(Int) & !is.na(hex) & !is.na(Score_2022)]
d[, `:=`(Integration_z = z(Int), Choice_z = z(Cho), Connectivity_z = z(Con), NSE22_z = z(Score_2022), DensHex_z = z(log1p(dens_hex)), DenueSeg_z = z(log1p(denue_seg)), DenueHex_z = z(log1p(denue_hex)), off = log(L / 100), mun = factor(mun), zona = factor(zona, levels = c("resto", "poniente", "poniente_sinpob")))]
d[, cat7 := relevel(factor(cat7), ref = "abierto")]
desc <- d[, .(segmentos = .N, km = round(sum(L) / 1000), nse = round(mean(Score_2022), 2), casa = sum(y_casa), casa_km = round(sum(y_casa) / (sum(L) / 1000), 2)), by = cat7][order(cat7)]
base <- "offset(off) + Integration_z + Choice_z + Connectivity_z + NSE22_z + DensHex_z + DenueSeg_z + DenueHex_z + mun + cat7"; out <- list()
for (k in names(tipos)) { lg("ajustando", k); m <- glm.nb(as.formula(paste0("y_", k, " ~ ", base)), data = d); V <- vcovCL(m, cluster = d$hex, type = "HC0"); co <- coef(summary(m)); se <- sqrt(diag(V))[rownames(co)]
  out[[k]] <- data.table(delito = k, var = rownames(co), RR = exp(co[, 1]), lo = exp(co[, 1] - 1.96 * se), hi = exp(co[, 1] + 1.96 * se))[grepl("^cat7|NSE22", var)]; rm(m, V); gc() }
# interaccion casa x NSE dentro de cerrados (cerrado si/no por estrato): modelos estratificados por tercil de NSE
d[, nse_g := cut(Score_2022, c(0, 3.5, 5.5, 8), labels = c("D y D+", "C- y C", "C+ y A/B"))]; d[, tam3 := factor(fifelse(grepl("^[12]", cat7), "privada (<10)", fifelse(grepl("^3", cat7), "coto (10-49)", fifelse(grepl("^[45]", cat7), "fraccionamiento (50+)", as.character(cat7)))))]; d[, tam3 := relevel(tam3, ref = "abierto")]
est <- list(); for (gq in levels(d$nse_g)) { lg("estrato", gq); dd <- d[nse_g == gq]; m <- tryCatch(glm.nb(y_casa ~ offset(off) + Integration_z + Choice_z + Connectivity_z + NSE22_z + DensHex_z + DenueSeg_z + DenueHex_z + mun + tam3, data = dd), error = function(e) NULL)
  if (!is.null(m)) { V <- vcovCL(m, cluster = dd$hex, type = "HC0"); co <- coef(summary(m)); se <- sqrt(diag(V))[rownames(co)]
    est[[gq]] <- data.table(estrato = gq, var = rownames(co), RR = exp(co[, 1]), lo = exp(co[, 1] - 1.96 * se), hi = exp(co[, 1] + 1.96 * se))[grepl("privada|coto|fraccionamiento", var)]; est[[gq]] <- merge(est[[gq]], dd[, .(segs = .N, casa = sum(y_casa)), by = .(var = paste0("tam3", tam3))], by = "var", all.x = TRUE) } }
# tasas por habitante: manzanas -> segmento mas cercano; robos a casa -> manzana mas cercana (<= 300 m)
seg_mz <- st_nearest_feature(mz_p, g); tamN <- factor(tam)
mz <- data.table(pob = as.numeric(nse$POBTOT), tam = tam[seg_mz], nse = nse$Score_2022); mz[, nse_g := cut(nse, c(0, 3.5, 5.5, 8), labels = c("D y D+", "C- y C", "C+ y A/B"))]
anios <- as.numeric(difftime(max(ca$fecha), min(ca$fecha), units = "days")) / 365.25
rc <- ca[delito == "Robo casa habitacion"]; rp <- st_transform(st_as_sf(rc, coords = c("x", "y"), crs = 4326), 32613); mh <- st_nearest_feature(rp, mz_p); dh <- as.numeric(st_distance(rp, mz_p[mh], by_element = TRUE))
rc[, `:=`(tam = mz$tam[mh], nse_g = mz$nse_g[mh], d = dh)]; rc <- rc[d <= 300]; fe <- nrow(rc) / nrow(rc[n_pt < 10])
tg <- function(by) { p <- mz[!is.na(pob), .(pob = sum(pob)), by = by]; h <- rc[n_pt < 10, .(robos = .N), by = by]; x <- merge(p, h, by = by, all.x = TRUE); x[is.na(robos), robos := 0L]
  x[, `:=`(tasa = 1e4 * robos * fe / (pob * anios), lo = 1e4 * (qchisq(.025, 2 * robos) / 2) * fe / (pob * anios), hi = 1e4 * (qchisq(.975, 2 * (robos + 1)) / 2) * fe / (pob * anios))]; x[] }
saveRDS(list(desc = desc, coefs = rbindlist(out), estratos = rbindlist(est), tasa_tam = tg("tam"), tasa_tam_nse = tg(c("nse_g", "tam")), factor = fe, anios = anios), file.path(d06, "robo_casa_por_tamano.rds")); lg("FIN")

