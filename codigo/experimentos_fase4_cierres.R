
# experimentos_fase4_cierres.R
# Efecto de los cierres residenciales sobre el delito registrado: dentro, perimetro, control blando,
# calles cerradas por vecinos; por tipo de delito (con violencia familiar como placebo); y si el cierre
# explica el residuo del poniente.
suppressMessages({library(data.table); library(sf); library(MASS); library(sandwich); library(httr); library(jsonlite)})
d06 <- Sys.getenv("CRIMEN_AMG_DIR", ".")
flog <- file.path(d06, "fase4_log.txt"); cat("", file = flog)
lg <- function(...) cat(format(Sys.time(), "%H:%M:%S"), ..., "\n", file = flog, append = TRUE)
t0 <- Sys.time()
g   <- readRDS(file.path(d06, "ss_geom.rds"))
ss  <- readRDS(file.path(d06, "ss_full.rds"))
sc  <- readRDS(file.path(d06, "segmentos_covariables_fase3.rds"))
inv <- readRDS(file.path(d06, "inventario_cierres_segmentos.rds"))
ca  <- readRDS(file.path(d06, "crime_asignado_segmento.rds"))
stopifnot(identical(g$Depthmap_Ref, ss$Depthmap_Ref), identical(ss$Depthmap_Ref, sc$Depthmap_Ref), identical(ss$Depthmap_Ref, inv$Depthmap_Ref))
N <- nrow(g); z <- function(v) as.numeric(scale(v))
cnt <- function(idx) { v <- integer(N); t <- data.table(seg = idx)[, .N, by = seg]; v[t$seg] <- t$N; v }
seg_c <- st_centroid(st_geometry(g))

# Municipio (manzana mas cercana; capa NSE con CRS corregido a EPSG:6372)
nse <- st_transform(st_set_crs(st_set_crs(readRDS(file.path(d06, "nse_raw.rds")), NA), 6372), 32613)
nse_c <- st_point_on_surface(st_geometry(st_make_valid(nse)))
mun <- substr(nse$CVEGEO, 3, 5)[st_nearest_feature(seg_c, nse_c)]

# (Version anterior: Bugambilias como "control blando". Corregido: es calle abierta.)
# r <- GET("https://nominatim.openstreetmap.org/search", query = list(q = "Bugambilias, Zapopan, Jalisco, Mexico", format = "json", polygon_geojson = 1, limit = 3),
#          add_headers(`User-Agent` = "MRR-geodata-research/1.0"))
# js <- Filter(function(e) e$geojson$type %in% c("Polygon", "MultiPolygon"), fromJSON(content(r, "text", encoding = "UTF-8"), simplifyVector = FALSE))
# geo_bug <- st_transform(st_read(toJSON(js[[1]]$geojson, auto_unbox = TRUE), quiet = TRUE), 32613)
blando <- rep(FALSE, N)   # Ciudad Bugambilias es calle abierta (sin barrera): se clasifica como cualquier calle sin cierre

# Distancia al enclave cerrado mas cercano (para segmentos fuera de enclave)
enc <- which(inv$enclave9); ne <- which(!inv$enclave9)
d_enc <- numeric(N)
nn <- st_nearest_feature(seg_c[ne], seg_c[enc])
d_enc[ne] <- as.numeric(st_distance(seg_c[ne], seg_c[enc][nn], by_element = TRUE))
lg("distancias a enclave listas")

# Situacion (precedencia: enclave > blando > calle cerrada por vecinos > avenida colindante > perimetro local > abierto)
sit <- fifelse(inv$enclave9, "enclave",
       fifelse(inv$enclave9_chico, "enclave_chico",
       fifelse(blando, "control_blando",
       fifelse(inv$s_inegi9, "calle_cerrada_vecinos",
       fifelse(inv$publica & d_enc <= 150, "avenida_colindante",
       fifelse(d_enc <= 100, "perimetro_0_100",
       fifelse(d_enc <= 300, "perimetro_100_300", "abierto")))))))

# Conteos por tipo de delito (sin coordenadas apiladas >= 10)
tipos <- c(casa = "Robo casa habitacion", vehiculo = "Robo a vehiculos particulares", persona = "Robo a persona",
           negocio = "Robo a negocio", vfam = "Violencia familiar")
yt <- sapply(tipos, function(t) cnt(ca[n_pt < 10 & delito == t]$seg))

d <- data.table(T1024_Integration_R50_step = ss$T1024_Integration_R50_step, T1024_Choice_R50_step = ss$T1024_Choice_R50_step,
                Connectivity = ss$Connectivity, seg_length_m = ss$seg_length_m, mun = mun, sit = sit, d_enc = d_enc, publica = inv$publica,
                sc[, .(hex, zona, Score_2022, dens_hex, denue_seg, denue_hex, n_all, n_lt10, n_lt3)])
for (k in names(tipos)) set(d, j = paste0("y_", k), value = yt[, k])
d <- d[!is.na(T1024_Integration_R50_step) & !is.na(hex) & !is.na(Score_2022)]
d[, `:=`(Integration_z = z(T1024_Integration_R50_step), Choice_z = z(T1024_Choice_R50_step), Connectivity_z = z(Connectivity),
         NSE22_z = z(Score_2022), DensHex_z = z(log1p(dens_hex)), DenueSeg_z = z(log1p(denue_seg)), DenueHex_z = z(log1p(denue_hex)),
         off = log(seg_length_m / 100), mun = factor(mun),
         zona = factor(zona, levels = c("resto", "poniente", "poniente_sinpob")),
         sit = factor(sit, levels = c("abierto", "perimetro_100_300", "perimetro_0_100", "avenida_colindante", "calle_cerrada_vecinos", "enclave", "enclave_chico")))]
lg("muestra:", nrow(d))

desc <- d[, .(segs = .N, km = round(sum(seg_length_m) / 1000), delitos_lt10 = sum(n_lt10), tasa_km = round(sum(n_lt10) / (sum(seg_length_m) / 1000), 1),
              casa_km = round(sum(y_casa) / (sum(seg_length_m) / 1000), 2), vfam_km = round(sum(y_vfam) / (sum(seg_length_m) / 1000), 2),
              nse22 = round(mean(Score_2022), 2), pct_poniente = round(100 * mean(zona == "poniente"), 1)), by = sit][order(sit)]

base <- "offset(off) + Integration_z + Choice_z + Connectivity_z + NSE22_z + DensHex_z + DenueSeg_z + DenueHex_z + mun"
runs <- list(
  F0_lt10 = list(y = "n_lt10", f = base),
  F1_lt10 = list(y = "n_lt10", f = paste(base, "+ sit")),
  F1_all  = list(y = "n_all",  f = paste(base, "+ sit")),
  F1_lt3  = list(y = "n_lt3",  f = paste(base, "+ sit")),
  T_casa  = list(y = "y_casa", f = paste(base, "+ sit")),
  T_vehiculo = list(y = "y_vehiculo", f = paste(base, "+ sit")),
  T_persona  = list(y = "y_persona",  f = paste(base, "+ sit")),
  T_negocio  = list(y = "y_negocio",  f = paste(base, "+ sit")),
  T_vfam     = list(y = "y_vfam",     f = paste(base, "+ sit")))
runs$AV_lt10 <- list(y = "n_lt10", f = "offset(off) + Integration_z + Choice_z + Connectivity_z + NSE22_z + DensHex_z + DenueSeg_z + DenueHex_z + mun + I(sit == \"avenida_colindante\")", sub = TRUE)
out <- list(); fits <- list()
for (r in names(runs)) {
  lg("ajustando", r)
  dd <- if (isTRUE(runs[[r]]$sub)) d[publica == TRUE] else d
  m <- tryCatch(glm.nb(as.formula(paste(runs[[r]]$y, "~", runs[[r]]$f)), data = dd), error = function(e) { lg("ERROR", r, conditionMessage(e)); NULL })
  if (is.null(m)) next
  V <- tryCatch(vcovCL(m, cluster = dd$hex, type = "HC0"), error = function(e) NULL)
  co <- coef(summary(m)); se <- if (!is.null(V)) sqrt(diag(V))[rownames(co)] else co[, 2]
  out[[r]] <- data.table(run = r, y = runs[[r]]$y, var = rownames(co), RR = exp(co[, 1]), lo = exp(co[, 1] - 1.96 * se), hi = exp(co[, 1] + 1.96 * se))
  fits[[r]] <- data.table(run = r, y = runs[[r]]$y, n = nrow(dd), total = sum(dd[[runs[[r]]$y]]), theta = m$theta, aic = AIC(m))
  rm(m, V); gc()
}
res_fase4 <- list(desc = desc, coefs = rbindlist(out), fits = rbindlist(fits), n = nrow(d),
                  minutos = as.numeric(difftime(Sys.time(), t0, units = "mins")))
saveRDS(res_fase4, file.path(d06, "experimentos_fase4_cierres.rds"))
fwrite(res_fase4$coefs, file.path(d06, "experimentos_fase4_cierres_coefs.csv"))
saveRDS(data.table(Depthmap_Ref = g$Depthmap_Ref, situacion = sit, d_enclave = d_enc, blando = blando), file.path(d06, "segmentos_situacion_cierre.rds"))
lg("FIN", round(res_fase4$minutos, 1), "min")

