# inventario_cierres_v7.R — (5 oct 2026) union del inventario previo con las calles de acceso privado de OpenStreetMap.
#  Cerrada = calle residencial con acceso privado en OSM (s_osm2, sin exclusiones no residenciales).
#  Lo que el inventario previo marcaba como cerrado se conserva aunque OSM lo muestre abierto (se descarto que predomine OSM: saca cotos reales como El Palomar),
#  salvo lo verificado por el usuario en Street View o dibujado en 06 Auditoria final/cotos_manuales.gpkg.
#  Precedencia: quitar manual > agregar manual > verificado "no" > verificado "si" > OSM.
suppressMessages({library(sf); library(data.table); library(igraph)})
d06 <- Sys.getenv("CRIMEN_AMG_DIR", ".")
do <- file.path(d06, "06 Auditoria final")
g <- readRDS(file.path(d06, "ss_geom.rds")); inv <- readRDS(file.path(d06, "inventario_cierres_segmentos.rds")); N <- nrow(inv)
bk <- readRDS(file.path(d06, "respaldo_resultados_v6", "inventario_cierres_segmentos.rds"))   # v6 antes de retirar Lomas de San Agustin
cd <- readRDS(file.path(d06, "candidatos_coto.rds"))
ka <- fread(file.path(d06, "05 Revision candidatos coto", "candidatos_coto_K1-K150_auditado.csv"), encoding = "UTF-8")
a1 <- fread(file.path(d06, "04 Auditoria", "auditoria_muestras_auditado MRR.csv"), encoding = "UTF-8")
q  <- readRDS(file.path(d06, "correcciones_v6c_refs.rds"))
previo <- fifelse(inv$enclave6, "coto", fifelse(inv$enclave6_chico, "coto_pequeno", fifelse(inv$s_inegi6, "calle_cerrada", "sin_cierre")))
osm <- inv$s_osm2 & !inv$excluido_v3 & !inv$nores_osm
E <- a1[tipo %like% "enclave"]
ver_si <- (!is.na(cd$seg$cand_grp) & cd$seg$cand_grp %in% ka[resultado == "si", grupo]) | (inv$enclave4_id %in% E[resultado == "si", enclave_id])
ver_no <- (!is.na(cd$seg$cand_grp) & cd$seg$cand_grp %in% ka[resultado == "no", grupo]) | (inv$enclave4_id %in% E[resultado == "error", enclave_id]) |
          inv$Depthmap_Ref %in% c(q$coto_pequeno_error, q$calle_cerrada_error) | (bk$enclave6 & bk$enclave6_id %in% 206)
mp <- st_read(file.path(do, "cotos_manuales.gpkg"), layer = "cambios_manuales", quiet = TRUE); mp <- st_make_valid(st_transform(mp, 32613)); mp$accion <- tolower(trimws(mp$accion))
stopifnot(all(mp$accion %in% c("agregar", "quitar")))
cen <- st_centroid(st_geometry(g)); hit <- st_intersects(cen, mp)
m_ag <- vapply(hit, function(h) { h <- h[mp$accion[h] == "agregar"]; if (length(h)) h[1] else NA_integer_ }, integer(1))
m_qu <- vapply(hit, function(h) { h <- h[mp$accion[h] == "quitar"];  if (length(h)) h[1] else NA_integer_ }, integer(1))
cerr <- osm | previo != "sin_cierre"; origen <- fifelse(osm, "OSM acceso privado", fifelse(previo != "sin_cierre", "inventario previo (casetas, censo)", NA_character_))
i <- ver_si & !cerr;  cerr[i] <- TRUE;  origen[i] <- "verificado en Street View (si)"
i <- ver_no & cerr;   cerr[i] <- FALSE; origen[i] <- "verificado en Street View (no)"
i <- !is.na(m_ag) & !cerr; cerr[i] <- TRUE; origen[i] <- paste0("manual agregar: ", mp$nombre[m_ag[i]])
i <- !is.na(m_ag) & is.na(origen); origen[i] <- paste0("manual agregar: ", mp$nombre[m_ag[i]])
i <- !is.na(m_qu) & cerr; cerr[i] <- FALSE; origen[i] <- paste0("manual quitar: ", mp$nombre[m_qu[i]])
# tamano del conjunto conectado (en segmentos)
xy <- as.data.table(st_coordinates(st_geometry(g))); ends <- xy[, .(x0 = X[1], y0 = Y[1], x1 = X[.N], y1 = Y[.N]), by = L1]
k0 <- paste(round(ends$x0), round(ends$y0)); k1 <- paste(round(ends$x1), round(ends$y1))
ic <- which(cerr); G <- graph_from_data_frame(data.table(a = k0[ic], b = k1[ic]), directed = FALSE); cm <- components(G)
mb <- cm$membership[match(k0[ic], V(G)$name)]; nseg <- table(mb)
tam <- integer(N); tam[ic] <- as.integer(nseg[as.character(mb)]); id <- rep(NA_integer_, N); id[ic] <- as.integer(mb)
UMBRAL_COTO <- 50L; UMBRAL_CHICO <- 10L
inv[, `:=`(enclave7 = cerr & tam >= UMBRAL_COTO, enclave7_chico = cerr & tam >= UMBRAL_CHICO & tam < UMBRAL_COTO, s_inegi7 = cerr & tam < UMBRAL_CHICO,
           enclave7_id = id, enclave7_tam = tam, origen7 = origen)]
saveRDS(inv, file.path(d06, "inventario_cierres_segmentos.rds"))
nuevo <- fifelse(inv$enclave7, "coto", fifelse(inv$enclave7_chico, "coto_pequeno", fifelse(inv$s_inegi7, "calle_cerrada", "sin_cierre")))
sel <- cerr
st_write(st_sf(inv[sel, .(Depthmap_Ref, enclave7, enclave7_chico, enclave7_id, s_inegi7, origen7)], geometry = st_geometry(g)[sel]), file.path(d06, "cierres_v7_segmentos.gpkg"), delete_dsn = TRUE, quiet = TRUE)
# rastreo
cam <- which(previo != nuevo | !is.na(m_ag) | !is.na(m_qu))
fwrite(data.table(Depthmap_Ref = inv$Depthmap_Ref[cam], categoria_anterior = previo[cam], categoria_nueva = nuevo[cam], origen = origen[cam], osm_privada = osm[cam],
                  poligono_agregar = mp$nombre[m_ag[cam]], poligono_quitar = mp$nombre[m_qu[cam]], motivo = fifelse(!is.na(m_qu[cam]), mp$motivo[m_qu[cam]], mp$motivo[m_ag[cam]])),
       file.path(do, "registro_cambios_v7.csv"), bom = TRUE)
mp$tramos_afectados <- vapply(seq_len(nrow(mp)), function(k) sum((m_ag == k | m_qu == k) & previo != nuevo, na.rm = TRUE), integer(1))
mp$tramos_dentro <- vapply(seq_len(nrow(mp)), function(k) sum(m_ag == k | m_qu == k, na.rm = TRUE), integer(1))
ss <- readRDS(file.path(d06, "ss_full.rds"))
res <- list(trans = table(previo, nuevo), km = tapply(ss$seg_length_m, nuevo, sum) / 1000, origen = sort(table(sub(":.*", "", origen[cerr])), decreasing = TRUE),
            tam = table(cut(as.integer(nseg), c(0, 2, 9, 49, 199, Inf))), manual = st_drop_geometry(mp))
saveRDS(res, file.path(d06, "inventario_v7_resumen.rds"))
vis <- cerr | previo != "sin_cierre"
st_write(st_sf(Depthmap_Ref = inv$Depthmap_Ref[vis], categoria = fifelse(nuevo[vis] == "sin_cierre", "retirado", nuevo[vis]), categoria_anterior = previo[vis], origen = origen[vis], id_conjunto = id[vis], geometry = st_geometry(g)[vis]),
         file.path(do, "clasificacion_vigente_v7.gpkg"), layer = "calles_clasificadas", delete_dsn = TRUE, quiet = TRUE)

