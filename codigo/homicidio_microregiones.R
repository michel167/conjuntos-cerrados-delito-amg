
# homicidio_microregiones.R
# Tasa de homicidio doloso por 100 mil habitantes por micro-region (situacion de cierre y zona).
# Poblacion: manzanas Censo 2020 (capa NSE, CRS corregido a EPSG:6372) asignadas a la situacion de su segmento mas cercano.
# Homicidios: registros sin coordenada apilada (< 10 por punto), escalados por la razon total/no apilados del AMG.
suppressMessages({library(sf); library(data.table)})
d06 <- Sys.getenv("CRIMEN_AMG_DIR", ".")
g   <- readRDS(file.path(d06, "ss_geom.rds")); sit <- readRDS(file.path(d06, "segmentos_situacion_cierre.rds"))
sc  <- readRDS(file.path(d06, "segmentos_covariables_fase3.rds")); ca <- readRDS(file.path(d06, "crime_asignado_segmento.rds"))
stopifnot(identical(g$Depthmap_Ref, sit$Depthmap_Ref))
nse <- st_transform(st_set_crs(st_set_crs(readRDS(file.path(d06, "nse_raw.rds")), NA), 6372), 32613)
mz_p <- st_point_on_surface(st_geometry(st_make_valid(nse)))
seg_mz <- st_nearest_feature(mz_p, g)
mz <- data.table(pob = nse$POBTOT, sit = sit$situacion[seg_mz], zona = sc$zona[seg_mz])
anios <- as.numeric(difftime(max(ca$fecha), min(ca$fecha), units = "days")) / 365.25
# Cada homicidio se asigna a su manzana mas cercana (<= 300 m) y hereda la situacion de esa manzana:
# numerador y denominador cubren exactamente el mismo territorio.
hom <- ca[delito == "Homicidio doloso"]
hp <- st_transform(st_as_sf(hom, coords = c("x", "y"), crs = 4326), 32613)
mz_h <- st_nearest_feature(hp, mz_p)
d_h <- as.numeric(st_distance(hp, mz_p[mz_h], by_element = TRUE))
hom[, `:=`(sit = mz$sit[mz_h], zona = mz$zona[mz_h], d_mz = d_h)]
cobertura_hom <- mean(d_h <= 300)
hom <- hom[d_mz <= 300]
factor_esc <- nrow(hom) / nrow(hom[n_pt < 10])
tasa <- function(h, p) { lo <- qchisq(0.025, 2*h)/2; hi <- qchisq(0.975, 2*(h+1))/2
  list(tasa = 1e5 * h * factor_esc / (p * anios), lo = 1e5 * lo * factor_esc / (p * anios), hi = 1e5 * hi * factor_esc / (p * anios)) }
grp <- function(by) {
  p <- mz[, .(pob = sum(pob, na.rm = TRUE)), by = by]
  h <- hom[n_pt < 10, .(hom = .N), by = by]
  x <- merge(p, h, by = by, all.x = TRUE); x[is.na(hom), hom := 0L]
  x[, c("tasa", "lo", "hi") := tasa(hom, pob)]; x[]
}
amg_total <- data.table(pob = sum(mz$pob, na.rm = TRUE), hom_todos = nrow(hom), cobertura_hom = cobertura_hom)
amg_total[, tasa_directa := 1e5 * hom_todos / (pob * anios)]
res_hom <- list(anios = anios, factor_esc = factor_esc, amg = amg_total,
                por_sit = grp("sit"), por_zona = grp("zona"), por_sit_zona = grp(c("zona", "sit")))
saveRDS(res_hom, file.path(d06, "homicidio_microregiones.rds"))

