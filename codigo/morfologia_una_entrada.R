
# experimentos_fase4_homicidio.R
# Efecto de los cierres residenciales sobre el delito registrado: dentro, perimetro, control blando,
# calles cerradas por vecinos; por tipo de delito (con violencia familiar como placebo); y si el cierre
# explica el residuo del poniente.
suppressMessages({library(data.table); library(sf); library(MASS); library(sandwich); library(httr); library(jsonlite)})
d06 <- Sys.getenv("CRIMEN_AMG_DIR", ".")
flog <- file.path(d06, "forma_log.txt")
cat("", file = flog)
fo <- readRDS(file.path(d06, "deteccion_por_forma.rds")); cdd <- readRDS(file.path(d06, "candidatos_coto.rds"))
aud <- data.table::fread(file.path(d06, "05 Revision candidatos coto", "candidatos_coto_K1-K150.csv"), encoding = "UTF-8")
lg <- function(...) cat(format(Sys.time(), "%H:%M:%S"), ..., "\n", file = flog, append = TRUE)
t0 <- Sys.time()
g   <- readRDS(file.path(d06, "ss_geom.rds"))
ss  <- readRDS(file.path(d06, "ss_full.rds"))
sc  <- readRDS(file.path(d06, "segmentos_covariables_fase3.rds"))
inv <- readRDS(file.path(d06, "inventario_cierres_segmentos.rds"))
confirmados <- unique(na.omit(inv$enclave6_id[inv$confirmado_auditoria])) - 100000L
aud_no <- !is.na(cdd$seg$cand_grp) & cdd$seg$cand_grp %in% setdiff(aud$grupo, confirmados) & fo$forma_cand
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
           negocio = "Robo a negocio", vfam = "Violencia familiar", hom = "Homicidio doloso")
yt <- sapply(tipos, function(t) cnt(ca[n_pt < 10 & delito == t]$seg))

d <- data.table(T1024_Integration_R50_step = ss$T1024_Integration_R50_step, T1024_Choice_R50_step = ss$T1024_Choice_R50_step,
                Connectivity = ss$Connectivity, seg_length_m = ss$seg_length_m, mun = mun, sit = sit, d_enc = d_enc, forma = fo$forma_cand, aud_no = aud_no, publica = inv$publica,
                sc[, .(hex, zona, Score_2022, dens_hex, denue_seg, denue_hex, n_all, n_lt10, n_lt3)])
for (k in names(tipos)) set(d, j = paste0("y_", k), value = yt[, k])
d <- d[!is.na(T1024_Integration_R50_step) & !is.na(hex) & !is.na(Score_2022)]
d[, `:=`(Integration_z = z(T1024_Integration_R50_step), Choice_z = z(T1024_Choice_R50_step), Connectivity_z = z(Connectivity),
         NSE22_z = z(Score_2022), DensHex_z = z(log1p(dens_hex)), DenueSeg_z = z(log1p(denue_seg)), DenueHex_z = z(log1p(denue_hex)),
         off = log(seg_length_m / 100), mun = factor(mun),
         zona = factor(zona, levels = c("resto", "poniente", "poniente_sinpob")),
         sit = factor(sit, levels = c("abierto", "perimetro_100_300", "perimetro_0_100", "avenida_colindante", "calle_cerrada_vecinos", "enclave", "enclave_chico")))]
lg("muestra:", nrow(d))


# --- Morfologia de una sola entrada SIN cierre: beneficio por geometria? ---
# forma = conjunto residencial que cuelga de la malla por una sola entrada (deteccion_por_forma.R), sin barrera identificada.
# aud_no = subconjunto verificado en Street View como NO cerrado (auditoria de candidatos, 5 oct 2026).
ab <- d$sit %in% c("abierto", "perimetro_100_300", "perimetro_0_100")
d[, sit2 := as.character(sit)]
d[ab & forma, sit2 := "una_entrada_sin_cierre"]
d[ab & aud_no, sit2 := "una_entrada_verificada_abierta"]
d[, sit2 := factor(sit2, levels = c("abierto", "perimetro_100_300", "perimetro_0_100", "avenida_colindante", "una_entrada_sin_cierre", "una_entrada_verificada_abierta",
                                    "calle_cerrada_vecinos", "enclave", "enclave_chico"))]
base <- "offset(off) + Integration_z + Choice_z + Connectivity_z + NSE22_z + DensHex_z + DenueSeg_z + DenueHex_z + mun + sit2"
ys <- c(total = "n_lt10", persona = "y_persona", vehiculo = "y_vehiculo", casa = "y_casa", vfam = "y_vfam", homicidio = "y_hom")
out <- list()
for (nm in names(ys)) { lg("ajustando", nm)
  m <- glm.nb(as.formula(paste(ys[nm], "~", base)), data = d)
  V <- vcovCL(m, cluster = d$hex, type = "HC0"); co <- coef(summary(m)); se <- sqrt(diag(V))[rownames(co)]
  out[[nm]] <- data.table(delito = nm, var = rownames(co), RR = exp(co[, 1]), lo = exp(co[, 1] - 1.96 * se), hi = exp(co[, 1] + 1.96 * se))[grepl("^sit2", var)]
  rm(m, V); gc() }
desc <- d[, .(segmentos = .N, km = round(sum(seg_length_m) / 1000), nse = round(mean(Score_2022), 2), conectividad = round(mean(Connectivity), 2),
              integracion = round(mean(T1024_Integration_R50_step)), negocios_km = round(sum(denue_seg) / (sum(seg_length_m) / 1000), 1),
              delitos_km = round(sum(n_lt10) / (sum(seg_length_m) / 1000), 1), pct_poniente = round(100 * mean(zona == "poniente"))), by = sit2][order(sit2)]
saveRDS(list(coefs = rbindlist(out), desc = desc), file.path(d06, "morfologia_una_entrada.rds"))
lg("FIN")

