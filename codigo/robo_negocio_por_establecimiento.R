
# experimentos_fase4_cierres.R
# Efecto de los cierres residenciales sobre el delito registrado: dentro, perimetro, control blando,
# calles cerradas por vecinos; por tipo de delito (con violencia familiar como placebo); y si el cierre
# explica el residuo del poniente.
suppressMessages({library(data.table); library(sf); library(MASS); library(sandwich); library(httr); library(jsonlite)})
d06 <- Sys.getenv("CRIMEN_AMG_DIR", ".")
flog <- file.path(d06, "negocio_log.txt"); cat("", file = flog)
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


# --- Robo a negocio por establecimiento (exposicion = numero de negocios en el segmento) ---
dn <- d[denue_seg >= 1]
dn[, off_neg := log(denue_seg)]
expo <- d[, .(segmentos = .N, segs_con_negocio = sum(denue_seg >= 1), negocios = sum(denue_seg), robos_negocio = sum(y_negocio)), by = sit][order(sit)]
expo[, `:=`(robos_por_100_negocios = round(100 * robos_negocio / pmax(negocios, 1), 2), negocios_por_km = NA_real_)]
basen <- "y_negocio ~ offset(off_neg) + Integration_z + Choice_z + Connectivity_z + NSE22_z + DensHex_z + DenueHex_z + mun + sit"
mn <- glm.nb(as.formula(basen), data = dn)
V <- vcovCL(mn, cluster = dn$hex, type = "HC0"); co <- coef(summary(mn)); se <- sqrt(diag(V))[rownames(co)]
neg_por_est <- data.table(var = rownames(co), RR = exp(co[, 1]), lo = exp(co[, 1] - 1.96 * se), hi = exp(co[, 1] + 1.96 * se))[grepl("^sit", var)]
# --- Composicion del cierre en NSE D (Score_2022 == 2) por tipo y municipio ---
compD <- d[Score_2022 == 2 & sit %in% c("enclave", "calle_cerrada_vecinos"), .(segmentos = .N), by = .(sit, mun)][order(-segmentos)]
res_neg <- list(expo = expo, neg_por_est = neg_por_est, n_segs = nrow(dn), compD = compD)
saveRDS(res_neg, file.path(d06, "robo_negocio_por_establecimiento.rds"))

