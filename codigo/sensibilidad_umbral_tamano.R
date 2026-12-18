# sensibilidad_umbral_tamano.R — los resultados por tamano de conjunto, con distintas formas de medir el tamano (MAUP).
# A) km de calle cerrada (umbrales del estudio 0.3 / 1.5 km); B) numero de tramos del conjunto (10 / 50, como en la version anterior);
# C) km con umbrales mas bajos (0.2 / 1.0); D) km con umbrales mas altos (0.5 / 3.0). Mismo modelo que robo_casa_por_tamano.R.
d06 <- Sys.getenv("CRIMEN_AMG_DIR", ".")
lf <- file.path(d06, "sens_umbral_log.txt"); cat("", file = lf); lg <- function(...) cat(format(Sys.time(), "%H:%M:%S"), ..., "\n", file = lf, append = TRUE)
suppressMessages({library(sf); library(data.table); library(MASS); library(sandwich)})
g <- readRDS(file.path(d06, "ss_geom.rds")); ss <- readRDS(file.path(d06, "ss_full.rds")); sc <- readRDS(file.path(d06, "segmentos_covariables_fase3.rds"))
inv <- readRDS(file.path(d06, "inventario_cierres_segmentos.rds")); sit <- readRDS(file.path(d06, "segmentos_situacion_cierre.rds")); ca <- readRDS(file.path(d06, "crime_asignado_segmento.rds"))
N <- nrow(ss); z <- function(v) as.numeric(scale(v)); cnt <- function(idx) { v <- integer(N); t <- data.table(seg = idx)[, .N, by = seg]; v[t$seg] <- t$N; v }
cerr <- inv$enclave9 | inv$enclave9_chico | inv$s_inegi9
tramos <- integer(N); tt <- data.table(id = inv$enclave9_id[cerr])[, .N, by = id]; tramos[cerr] <- tt$N[match(inv$enclave9_id[cerr], tt$id)]
km <- inv$enclave9_km
situ <- as.character(sit$situacion); base_cat <- fifelse(situ %in% c("enclave", "enclave_chico", "calle_cerrada_vecinos"), "abierto", situ)
corte <- function(v, a, b) fifelse(!cerr, base_cat, fifelse(v < a, "1 chico", fifelse(v < b, "2 mediano", "3 grande")))
esp <- list("A km 0.3 / 1.5 (estudio)" = corte(km, 0.3, 1.5), "B tramos 10 / 50" = corte(tramos, 10, 50), "C km 0.2 / 1.0" = corte(km, 0.2, 1.0), "D km 0.5 / 3.0" = corte(km, 0.5, 3.0))
nse <- st_transform(st_set_crs(st_set_crs(readRDS(file.path(d06, "nse_raw.rds")), NA), 6372), 32613); mz_p <- st_point_on_surface(st_geometry(st_make_valid(nse)))
mun <- substr(nse$CVEGEO, 3, 5)[st_nearest_feature(st_centroid(st_geometry(g)), mz_p)]
tipos <- c(casa = "Robo casa habitacion", persona = "Robo a persona", vfam = "Violencia familiar")
d <- data.table(Int = ss$T1024_Integration_R50_step, Cho = ss$T1024_Choice_R50_step, Con = ss$Connectivity, L = ss$seg_length_m, mun = mun, sc[, .(hex, zona, Score_2022, dens_hex, denue_seg, denue_hex)], as.data.table(esp))
for (k in names(tipos)) set(d, j = paste0("y_", k), value = cnt(ca[n_pt < 10 & delito == tipos[k]]$seg))
d <- d[!is.na(Int) & !is.na(hex) & !is.na(Score_2022)]
d[, `:=`(Integration_z = z(Int), Choice_z = z(Cho), Connectivity_z = z(Con), NSE22_z = z(Score_2022), DensHex_z = z(log1p(dens_hex)), DenueSeg_z = z(log1p(denue_seg)), DenueHex_z = z(log1p(denue_hex)), off = log(L / 100), mun = factor(mun), zona = factor(zona, levels = c("resto", "poniente", "poniente_sinpob")))]
out <- list(); desc <- list()
for (e in names(esp)) { d[, cat := relevel(factor(get(e)), ref = "abierto")]
  desc[[e]] <- d[grepl("^[123] ", cat), .(km = round(sum(L) / 1000)), by = .(tamano = as.character(cat))][, especificacion := e]
  for (y in paste0("y_", names(tipos))) { lg(e, y)
    m <- glm.nb(as.formula(paste(y, "~ offset(off) + Integration_z + Choice_z + Connectivity_z + NSE22_z + DensHex_z + DenueSeg_z + DenueHex_z + mun + cat")), data = d)
    V <- vcovCL(m, cluster = d$hex, type = "HC0"); co <- coef(summary(m)); se <- sqrt(diag(V))[rownames(co)]
    out[[length(out) + 1]] <- data.table(especificacion = e, delito = sub("y_", "", y), tamano = sub("^cat", "", rownames(co)), RR = exp(co[, 1]), lo = exp(co[, 1] - 1.96 * se), hi = exp(co[, 1] + 1.96 * se))[grepl("^[123] ", tamano)]
    rm(m, V); gc() }
  saveRDS(list(coefs = rbindlist(out), desc = rbindlist(desc)), file.path(d06, "sensibilidad_umbral_tamano.rds")) }
lg("FIN")

