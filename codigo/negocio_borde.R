# negocio_borde.R — los robos a negocio asignados a calles cerradas, ¿estan pegados a la calle exterior?
suppressMessages({library(sf); library(data.table)})
d06 <- Sys.getenv("CRIMEN_AMG_DIR", ".")
g <- readRDS(file.path(d06, "ss_geom.rds")); inv <- readRDS(file.path(d06, "inventario_cierres_segmentos.rds")); ca <- readRDS(file.path(d06, "crime_asignado_segmento.rds"))
cerr <- inv$enclave9 | inv$enclave9_chico | inv$s_inegi9
r <- ca[n_pt < 10 & delito == "Robo a negocio" & cerr[seg]]
p <- st_transform(st_as_sf(r, coords = c("x", "y"), crs = 4326), 32613); ab <- which(!cerr)
nn <- st_nearest_feature(p, st_geometry(g)[ab]); d_ab <- as.numeric(st_distance(p, st_geometry(g)[ab][nn], by_element = TRUE))
res <- data.table(robos = nrow(r), mediana_m = median(d_ab), a_30m = mean(d_ab <= 30), a_50m = mean(d_ab <= 50), a_100m = mean(d_ab <= 100))
saveRDS(res, file.path(d06, "negocio_borde.rds"))

