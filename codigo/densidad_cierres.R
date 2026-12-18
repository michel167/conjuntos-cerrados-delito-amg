# densidad_cierres.R — ¿la menor criminalidad por km dentro de los cierres refleja solo menor densidad de poblacion?
# 1) Densidad local: poblacion censal 2020 en una reticula de 100 m (1 ha); cada segmento recibe la de su celda y las 8 vecinas (9 ha).
# 2) Modelos: (A) base + densidad local como control; (B) tasa por habitante: exposicion = poblacion local en lugar de longitud.
d06 <- Sys.getenv("CRIMEN_AMG_DIR", ".")
lf <- file.path(d06, "densidad_log.txt"); cat("", file = lf); lg <- function(...) cat(format(Sys.time(), "%H:%M:%S"), ..., "\n", file = lf, append = TRUE)
suppressMessages({library(sf); library(data.table); library(MASS); library(sandwich)})
g <- readRDS(file.path(d06, "ss_geom.rds")); ss <- readRDS(file.path(d06, "ss_full.rds")); sc <- readRDS(file.path(d06, "segmentos_covariables_fase3.rds"))
sit <- readRDS(file.path(d06, "segmentos_situacion_cierre.rds")); ca <- readRDS(file.path(d06, "crime_asignado_segmento.rds"))
N <- nrow(ss); z <- function(v) as.numeric(scale(v)); cnt <- function(idx) { v <- integer(N); t <- data.table(seg = idx)[, .N, by = seg]; v[t$seg] <- t$N; v }
nse <- st_transform(st_set_crs(st_set_crs(readRDS(file.path(d06, "nse_raw.rds")), NA), 6372), 32613); mzp <- st_point_on_surface(st_geometry(st_make_valid(nse))); xy <- st_coordinates(mzp)
pob <- as.numeric(nse$POBTOT); pob[is.na(pob)] <- 0; area_ha <- as.numeric(nse$area_m2) / 1e4
M <- data.table(cx = floor(xy[,1] / 100), cy = floor(xy[,2] / 100), pob)[, .(pob = sum(pob)), by = .(cx, cy)]
sxy <- st_coordinates(st_centroid(st_geometry(g))); S <- data.table(i = seq_len(N), cx = floor(sxy[,1] / 100), cy = floor(sxy[,2] / 100))
nb <- CJ(dx = -1:1, dy = -1:1); S9 <- S[, .(i, cx, cy, k = 1)][nb[, k := 1], on = "k", allow.cartesian = TRUE][, `:=`(cx = cx + dx, cy = cy + dy)]
S9 <- M[S9, on = .(cx, cy)][, .(pob9 = sum(pob, na.rm = TRUE)), by = i]; setorder(S9, i)
dens9 <- S9$pob9 / 9   # habitantes por hectarea en las 9 ha alrededor del segmento
mun <- substr(nse$CVEGEO, 3, 5)[st_nearest_feature(st_centroid(st_geometry(g)), mzp)]
# densidad neta por manzana segun la situacion del segmento mas cercano
mzs <- as.character(sit$situacion)[st_nearest_feature(mzp, g)]
dmz <- data.table(sit = mzs, pob, area_ha)[area_ha > 0 & pob > 0, .(manzanas = .N, pob = sum(pob), hab_ha_neta = sum(pob) / sum(area_ha)), by = sit]
lg("densidades listas")
tipos <- c(total = NA, hom = "Homicidio doloso", vehiculo = "Robo a vehiculos particulares", persona = "Robo a persona", casa = "Robo casa habitacion")
d <- data.table(Int = ss$T1024_Integration_R50_step, Cho = ss$T1024_Choice_R50_step, Con = ss$Connectivity, L = ss$seg_length_m, mun = mun, sit = as.character(sit$situacion), dens9 = dens9, pob9 = S9$pob9,
  sc[, .(hex, zona, Score_2022, dens_hex, denue_seg, denue_hex, y_total = n_lt10)])
for (k in names(tipos)[-1]) set(d, j = paste0("y_", k), value = cnt(ca[n_pt < 10 & delito == tipos[k]]$seg))
d <- d[!is.na(Int) & !is.na(hex) & !is.na(Score_2022)]
d[, `:=`(Integration_z = z(Int), Choice_z = z(Cho), Connectivity_z = z(Con), NSE22_z = z(Score_2022), DensHex_z = z(log1p(dens_hex)), DenueSeg_z = z(log1p(denue_seg)), DenueHex_z = z(log1p(denue_hex)),
  Dens9_z = z(log1p(dens9)), LogL_z = z(log(L)), off = log(L / 100), mun = factor(mun), zona = factor(zona, levels = c("resto", "poniente", "poniente_sinpob")))]
d[, sit := relevel(factor(sit), ref = "abierto")]
desc <- d[, .(segmentos = .N, km = round(sum(L) / 1000), hab_ha_9ha = round(weighted.mean(dens9, L), 1), sin_poblacion_pct = round(100 * mean(pob9 == 0), 1)), by = sit][order(sit)]
cov <- "Integration_z + Choice_z + Connectivity_z + NSE22_z + DensHex_z + DenueSeg_z + DenueHex_z + mun + sit"
fit <- function(f, dd, esp, y) { m <- glm.nb(as.formula(f), data = dd); V <- vcovCL(m, cluster = dd$hex, type = "HC0"); co <- coef(summary(m)); se <- sqrt(diag(V))[rownames(co)]
  data.table(especificacion = esp, delito = y, var = rownames(co), RR = exp(co[, 1]), lo = exp(co[, 1] - 1.96 * se), hi = exp(co[, 1] + 1.96 * se))[grepl("^sit|Dens9", var)] }
out <- list(); dp <- d[pob9 > 0]
for (y in paste0("y_", names(tipos))) {
  lg("base", y); out[[length(out) + 1]] <- fit(paste(y, "~ offset(off) +", cov), d, "A0 base (por km)", y)
  lg("densidad", y); out[[length(out) + 1]] <- fit(paste(y, "~ offset(off) + Dens9_z +", cov), d, "A1 base + densidad local", y)
  lg("por habitante", y); out[[length(out) + 1]] <- fit(paste(y, "~ offset(log(pob9)) + LogL_z +", cov), dp, "B por habitante (9 ha)", y)
  saveRDS(list(coefs = rbindlist(out), desc = desc, densidad_manzana = dmz), file.path(d06, "densidad_cierres.rds")) }
lg("FIN")

