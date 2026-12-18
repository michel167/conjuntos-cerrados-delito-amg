
# privatizacion_seguridad_homicidio.R
# (1) Cobertura de cierres por NSE, (2) homicidio por NSE dentro y fuera de cierres,
# (3) atenuacion del gradiente NSE al incluir cierres, (4) interaccion cierre x NSE.
suppressMessages({library(sf); library(data.table); library(MASS); library(sandwich)})
d06 <- Sys.getenv("CRIMEN_AMG_DIR", ".")
flog <- file.path(d06, "privatizacion_log.txt"); cat("", file = flog)
lg <- function(...) cat(format(Sys.time(), "%H:%M:%S"), ..., "\n", file = flog, append = TRUE)
g  <- readRDS(file.path(d06, "ss_geom.rds")); ss <- readRDS(file.path(d06, "ss_full.rds"))
sc <- readRDS(file.path(d06, "segmentos_covariables_fase3.rds")); st0 <- readRDS(file.path(d06, "segmentos_situacion_cierre.rds"))
ca <- readRDS(file.path(d06, "crime_asignado_segmento.rds"))
stopifnot(identical(g$Depthmap_Ref, st0$Depthmap_Ref))
N <- nrow(g); z <- function(v) as.numeric(scale(v)); etq <- c("E","D","D+","C-","C","C+","A/B")
cierre_de <- function(s) fifelse(s == "enclave_chico", "coto_chico", fifelse(s %in% c("enclave"), "coto", fifelse(s == "calle_cerrada_vecinos", "calle_cerrada", fifelse(s == "control_blando", "control_blando", "abierta"))))

# (1) y (2): por manzana
nse <- st_transform(st_set_crs(st_set_crs(readRDS(file.path(d06, "nse_raw.rds")), NA), 6372), 32613)
mz_p <- st_point_on_surface(st_geometry(st_make_valid(nse)))
MZ <- data.table(id = seq_len(nrow(nse)), pob = nse$POBTOT, nse = nse$Score_2022, sit = st0$situacion[st_nearest_feature(mz_p, g)])
MZ[, cierre := cierre_de(sit)]
hom <- ca[delito == "Homicidio doloso" & n_pt < 10]
hp <- st_transform(st_as_sf(hom, coords = c("x", "y"), crs = 4326), 32613)
k <- st_nearest_feature(hp, mz_p); dk <- as.numeric(st_distance(hp, mz_p[k], by_element = TRUE))
hom[, `:=`(mzid = k, d = dk)]; hom <- hom[d <= 300]
hom[, `:=`(nse = MZ$nse[mzid], cierre = MZ$cierre[mzid])]
anios <- as.numeric(difftime(max(ca$fecha), min(ca$fecha), units = "days")) / 365.25
cobertura <- dcast(MZ[nse >= 2, .(pob = sum(pob)), by = .(nivel = etq[nse], nse, cierre)][, pct := round(100 * pob / sum(pob), 1), by = nivel],
                   nse + nivel ~ cierre, value.var = "pct", fill = 0)[order(nse)]
tasas <- merge(MZ[nse >= 2, .(pob = sum(pob)), by = .(nse, abierto = cierre == "abierta")],
               hom[nse >= 2, .(h = .N), by = .(nse, abierto = cierre == "abierta")], by = c("nse", "abierto"), all.x = TRUE)
tasas[is.na(h), h := 0L]
tasas[, `:=`(nivel = etq[nse], tasa = round(1e5 * h / (pob * anios), 1))]
tasas <- dcast(tasas, nse + nivel ~ abierto, value.var = c("tasa", "h", "pob"))[order(nse)]
setnames(tasas, c("tasa_FALSE","tasa_TRUE","h_FALSE","h_TRUE","pob_FALSE","pob_TRUE"), c("tasa_cerrado","tasa_abierto","hom_cerrado","hom_abierto","pob_cerrado","pob_abierto"))
lg("descriptivos listos")

# (3) y (4): modelos por segmento
mun_seg <- substr(nse$CVEGEO, 3, 5)[st_nearest_feature(st_centroid(st_geometry(g)), mz_p)]
cnt <- function(idx) { v <- integer(N); t <- data.table(seg = idx)[, .N, by = seg]; v[t$seg] <- t$N; v }
d <- data.table(y = cnt(ca[delito == "Homicidio doloso" & n_pt < 10]$seg), integ = ss$T1024_Integration_R50_step, choice = ss$T1024_Choice_R50_step,
                conn = ss$Connectivity, L = ss$seg_length_m, mun = mun_seg, sit = st0$situacion,
                sc[, .(hex, zona, Score_2022, dens_hex, denue_seg, denue_hex)])
d <- d[!is.na(integ) & !is.na(hex) & !is.na(Score_2022)]
d[, `:=`(Integration_z = z(integ), Choice_z = z(choice), Connectivity_z = z(conn), NSE22_z = z(Score_2022), DensHex_z = z(log1p(dens_hex)),
         DenueSeg_z = z(log1p(denue_seg)), DenueHex_z = z(log1p(denue_hex)), off = log(L / 100), mun = factor(mun),
         zona = factor(zona, levels = c("resto", "poniente", "poniente_sinpob")),
         cerrado = as.integer(sit %in% c("enclave", "calle_cerrada_vecinos")),
         coto = as.integer(sit == "enclave"), calle_cerr = as.integer(sit == "calle_cerrada_vecinos"),
         sit = factor(sit, levels = c("abierto", "perimetro_100_300", "perimetro_0_100", "avenida_colindante", "calle_cerrada_vecinos", "enclave", "enclave_chico")))]
base <- "y ~ offset(off) + Integration_z + Choice_z + Connectivity_z + DensHex_z + DenueSeg_z + DenueHex_z + mun"
runs <- list(
  A_sin_nse_sin_cierre = base,
  B_nse_sin_cierre     = paste(base, "+ NSE22_z"),
  C_nse_con_cierre     = paste(base, "+ NSE22_z + sit"),
  D_nse_cierre_zona    = paste(base, "+ NSE22_z + sit"),
  E_interaccion        = paste(base, "+ NSE22_z + sit + coto:NSE22_z + calle_cerr:NSE22_z"))
out <- list(); fits <- list()
for (r in names(runs)) {
  lg("ajustando", r)
  m <- glm.nb(as.formula(runs[[r]]), data = d)
  V <- vcovCL(m, cluster = d$hex, type = "HC0"); co <- coef(summary(m)); se <- sqrt(diag(V))[rownames(co)]
  out[[r]] <- data.table(run = r, var = rownames(co), RR = exp(co[, 1]), lo = exp(co[, 1] - 1.96 * se), hi = exp(co[, 1] + 1.96 * se))
  fits[[r]] <- data.table(run = r, aic = AIC(m), theta = m$theta)
  if (r == "E_interaccion") {
    b <- coef(m); Vb <- V
    efecto <- rbindlist(lapply(c(-1, 0, 1, 1.5), function(zv) {
      rbindlist(lapply(c("coto", "calle_cerr"), function(v) {
        nm_main <- if (v == "coto") "sitenclave" else "sitcalle_cerrada_vecinos"; nm_int <- paste0("NSE22_z:", v)
        if (!nm_int %in% names(b)) nm_int <- paste0(v, ":NSE22_z")
        est <- b[nm_main] + zv * b[nm_int]
        vv <- Vb[nm_main, nm_main] + zv^2 * Vb[nm_int, nm_int] + 2 * zv * Vb[nm_main, nm_int]
        data.table(tipo = v, nse_z = zv, RR = exp(est), lo = exp(est - 1.96 * sqrt(vv)), hi = exp(est + 1.96 * sqrt(vv)))
      }))
    }))
  }
  rm(m, V); gc()
}
nse_z_ref <- d[, .(nse_z = round(mean(NSE22_z), 2)), by = .(nivel = etq[Score_2022])][order(nse_z)]
res_priv <- list(cobertura = cobertura, tasas = tasas, coefs = rbindlist(out), fits = rbindlist(fits), efecto_por_nse = efecto, nse_z_ref = nse_z_ref, anios = anios)
saveRDS(res_priv, file.path(d06, "privatizacion_seguridad_homicidio.rds"))
fwrite(res_priv$coefs, file.path(d06, "privatizacion_seguridad_homicidio_coefs.csv"))
lg("FIN")

