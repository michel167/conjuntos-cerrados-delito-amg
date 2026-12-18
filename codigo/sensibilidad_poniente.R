# sensibilidad_poniente.R — que tanto dependen los resultados "poniente / resto" de como se traza el poniente.
# El poniente del estudio es un rectangulo trazado a mano (lon -103.58 a -103.38, lat 20.62 a 20.78), con poblacion en la manzana del segmento.
# Aqui se repiten los cortes poniente / resto de heterogeneidad_resultados.R con definiciones alternativas.
d06 <- Sys.getenv("CRIMEN_AMG_DIR", ".")
lf <- file.path(d06, "sens_poniente_log.txt"); cat("", file = lf); lg <- function(...) cat(format(Sys.time(), "%H:%M:%S"), ..., "\n", file = lf, append = TRUE)
suppressMessages({library(sf); library(data.table); library(MASS); library(sandwich)})
g <- readRDS(file.path(d06, "ss_geom.rds")); ss <- readRDS(file.path(d06, "ss_full.rds")); sc <- readRDS(file.path(d06, "segmentos_covariables_fase3.rds"))
inv <- readRDS(file.path(d06, "inventario_cierres_segmentos.rds")); sit <- readRDS(file.path(d06, "segmentos_situacion_cierre.rds")); ca <- readRDS(file.path(d06, "crime_asignado_segmento.rds"))
N <- nrow(ss); z <- function(v) as.numeric(scale(v)); cnt <- function(idx) { v <- integer(N); t <- data.table(seg = idx)[, .N, by = seg]; v[t$seg] <- t$N; v }
cerr <- inv$enclave9 | inv$enclave9_chico | inv$s_inegi9
tam3 <- fifelse(!cerr, "0", fifelse(inv$enclave9_km < 0.3, "privada", fifelse(inv$enclave9_km < 1.5, "coto", "fracc")))
situ <- as.character(sit$situacion); cat0 <- fifelse(cerr, tam3, fifelse(situ %in% c("enclave", "enclave_chico", "calle_cerrada_vecinos"), "abierto", situ))
nse <- st_transform(st_set_crs(st_set_crs(readRDS(file.path(d06, "nse_raw.rds")), NA), 6372), 32613); mz_p <- st_point_on_surface(st_geometry(st_make_valid(nse)))
seg_c <- st_centroid(st_geometry(g)); mun <- substr(nse$CVEGEO, 3, 5)[st_nearest_feature(seg_c, mz_p)]; ll <- st_coordinates(st_transform(seg_c, 4326))
tipos <- c(casa = "Robo casa habitacion", persona = "Robo a persona", vfam = "Violencia familiar")
d <- data.table(Int = ss$T1024_Integration_R50_step, Cho = ss$T1024_Choice_R50_step, Con = ss$Connectivity, L = ss$seg_length_m, mun = mun, tam3 = cat0, lon = ll[,1], lat = ll[,2], pob = ss$POBTOT_manzana,
  sc[, .(hex, Score_2022, dens_hex, denue_seg, denue_hex)])
for (k in names(tipos)) set(d, j = paste0("y_", k), value = cnt(ca[n_pt < 10 & delito == tipos[k]]$seg))
d <- d[!is.na(Int) & !is.na(hex) & !is.na(Score_2022)]
d[, `:=`(Integration_z = z(Int), Choice_z = z(Cho), Connectivity_z = z(Con), NSE22_z = z(Score_2022), DensHex_z = z(log1p(dens_hex)), DenueSeg_z = z(log1p(denue_seg)), DenueHex_z = z(log1p(denue_hex)), off = log(L / 100), mun = factor(mun))]
d[, tam3 := relevel(factor(tam3), ref = "abierto")]
caja <- function(x0, x1, y0, y1) d$lon >= x0 & d$lon <= x1 & d$lat >= y0 & d$lat <= y1
alts <- list(
  "Original: lon -103.58 a -103.38, lat 20.62 a 20.78" = caja(-103.58, -103.38, 20.62, 20.78),
  "Reducida: borde oriente en -103.41, lat 20.64 a 20.76" = caja(-103.58, -103.41, 20.64, 20.76),
  "Ampliada: borde oriente en -103.35, lat 20.58 a 20.80" = caja(-103.60, -103.35, 20.58, 20.80),
  "Municipio de Zapopan completo" = d$mun == "120",
  "Zapopan al poniente de -103.38" = d$mun == "120" & d$lon <= -103.38)
fit <- function(dd, y) { dd <- copy(dd); dd[, mun := droplevels(mun)]; f <- paste(y, "~ offset(off) + Integration_z + Choice_z + Connectivity_z + NSE22_z + DensHex_z + DenueSeg_z + DenueHex_z", if (nlevels(dd$mun) > 1) "+ mun" else "", "+ tam3"); m <- tryCatch(glm.nb(as.formula(f), data = dd), error = function(e) NULL); if (is.null(m)) return(NULL)
  V <- vcovCL(m, cluster = dd$hex, type = "HC0"); co <- coef(summary(m)); se <- sqrt(diag(V))[rownames(co)]
  data.table(var = sub("tam3", "", rownames(co)), RR = exp(co[, 1]), lo = exp(co[, 1] - 1.96 * se), hi = exp(co[, 1] + 1.96 * se))[var %in% c("privada", "coto", "fracc")] }
out <- list(); desc <- list()
for (a in names(alts)) { w <- alts[[a]]
  zz <- list(poniente = d[w & pob > 0], resto = d[!w])
  desc[[a]] <- data.table(definicion = a, zona = c("poniente", "resto"), segmentos = c(nrow(zz$poniente), nrow(zz$resto)), km_cerrados = c(zz$poniente[tam3 %in% c("privada","coto","fracc"), sum(L)], zz$resto[tam3 %in% c("privada","coto","fracc"), sum(L)]) / 1000,
    nse_medio = c(mean(zz$poniente$Score_2022), mean(zz$resto$Score_2022)))
  for (zn in names(zz)) for (y in paste0("y_", names(tipos))) { lg(a, zn, y); r <- fit(zz[[zn]], y); if (!is.null(r)) out[[length(out) + 1]] <- r[, `:=`(definicion = a, zona = zn, delito = sub("y_", "", y))] }
  saveRDS(list(coefs = rbindlist(out), desc = rbindlist(desc)), file.path(d06, "sensibilidad_poniente.rds")) }
lg("FIN")

