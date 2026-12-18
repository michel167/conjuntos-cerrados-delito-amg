# sensibilidad_auditoria_riesgo.R — prueba de peor caso de la auditoria dirigida. Sobre el inventario v9 (antes de retirar los errores) ajusta
# robo a casa (total y por estrato) y robo a persona con tres versiones: A) v9; B) corregido con la auditoria dirigida; C) peor caso: ademas excluye
# todos los conjuntos de puntaje alto no revisados. Salida: 08 Auditoria categorias/sensibilidad_auditoria_riesgo.rds
d06 <- Sys.getenv("CRIMEN_AMG_DIR", ".")
suppressMessages({library(sf); library(data.table); library(MASS); library(sandwich)})
g <- readRDS(file.path(d06, "ss_geom.rds")); ss <- readRDS(file.path(d06, "ss_full.rds")); sc <- readRDS(file.path(d06, "segmentos_covariables_fase3.rds"))
inv <- readRDS(file.path(d06, "inventario_cierres_segmentos.rds")); sit <- readRDS(file.path(d06, "segmentos_situacion_cierre.rds")); ca <- readRDS(file.path(d06, "crime_asignado_segmento.rds"))
au <- fread(file.path(d06, "08 Auditoria categorias/auditoria_riesgo_error_AuditadoMRR.csv"), encoding = "UTF-8")
rev <- au[es_cerrado != "" | tipo_real != ""]; g_nores <- rev[tipo_real != "residencial", g9]; g_abie <- rev[tipo_real == "residencial" & es_cerrado != "si", g9]; g_pend <- au[!(caso %in% rev$caso), g9]
N <- nrow(ss); z <- function(v) as.numeric(scale(v)); cnt <- function(idx) { v <- integer(N); t <- data.table(seg = idx)[, .N, by = seg]; v[t$seg] <- t$N; v }
e9 <- if ("enclave9_v9" %in% names(inv)) inv$enclave9_v9 else inv$enclave9; c9 <- if ("enclave9_chico_v9" %in% names(inv)) inv$enclave9_chico_v9 else inv$enclave9_chico; p9 <- if ("s_inegi9_v9" %in% names(inv)) inv$s_inegi9_v9 else inv$s_inegi9
cerr <- e9 | c9 | p9; tam <- fifelse(!cerr, "0", fifelse(inv$enclave9_km < 0.3, "privada", fifelse(inv$enclave9_km < 1.5, "coto", "fracc")))
situ <- as.character(sit$situacion); cat0 <- fifelse(cerr, tam, fifelse(situ %in% c("enclave", "enclave_chico", "calle_cerrada_vecinos"), "abierto", situ))
nse <- st_transform(st_set_crs(st_set_crs(readRDS(file.path(d06, "nse_raw.rds")), NA), 6372), 32613); mz_p <- st_point_on_surface(st_geometry(st_make_valid(nse)))
mun <- substr(nse$CVEGEO, 3, 5)[st_nearest_feature(st_centroid(st_geometry(g)), mz_p)]
tipos <- c(casa = "Robo casa habitacion", persona = "Robo a persona")
d <- data.table(Int = ss$T1024_Integration_R50_step, Cho = ss$T1024_Choice_R50_step, Con = ss$Connectivity, L = ss$seg_length_m, mun = mun, cat0 = cat0, g9 = inv$enclave9_id, sc[, .(hex, zona, Score_2022, dens_hex, denue_seg, denue_hex)])
for (k in names(tipos)) set(d, j = paste0("y_", k), value = cnt(ca[n_pt < 10 & delito == tipos[k]]$seg))
d <- d[!is.na(Int) & !is.na(hex) & !is.na(Score_2022)]
d[, `:=`(Integration_z = z(Int), Choice_z = z(Cho), Connectivity_z = z(Con), NSE22_z = z(Score_2022), DensHex_z = z(log1p(dens_hex)), DenueSeg_z = z(log1p(denue_seg)), DenueHex_z = z(log1p(denue_hex)), off = log(L / 100), mun = factor(mun), zona = factor(zona, levels = c("resto", "poniente", "poniente_sinpob")))]
d[, nse_g := cut(Score_2022, c(0, 3.5, 5.5, 8), labels = c("D y D+", "C- y C", "C+ y A/B"))]
esc <- list(A_v9 = d$cat0, B_corregido = fifelse(d$g9 %in% g_nores & d$cat0 %in% c("privada","coto","fracc"), "excluir", fifelse(d$g9 %in% g_abie & d$cat0 %in% c("privada","coto","fracc"), "abierto", d$cat0)))
esc$C_peor_caso <- fifelse(d$g9 %in% g_pend & esc$B_corregido %in% c("privada","coto","fracc"), "excluir", esc$B_corregido)
base <- "offset(off) + Integration_z + Choice_z + Connectivity_z + NSE22_z + DensHex_z + DenueSeg_z + DenueHex_z + mun + cat"
fit <- function(dd, y) { m <- glm.nb(as.formula(paste0(y, " ~ ", base)), data = dd); V <- vcovCL(m, cluster = dd$hex, type = "HC0"); co <- coef(summary(m)); se <- sqrt(diag(V))[rownames(co)]
  data.table(var = rownames(co), RR = exp(co[, 1]), lo = exp(co[, 1] - 1.96 * se), hi = exp(co[, 1] + 1.96 * se))[grepl("^cat(privada|coto|fracc)", var)] }
res <- list()
for (e in names(esc)) { d[, cat := relevel(factor(esc[[e]]), ref = "abierto")]; dd <- d[cat != "excluir"]; dd[, cat := droplevels(cat)]; kmc <- dd[cat == "coto", sum(L)] / 1000
  for (y in c("y_casa", "y_persona")) res[[paste(e, y)]] <- fit(dd, y)[, `:=`(esc = e, y = y, corte = "todos", km_coto = kmc)]
  for (gq in c("D y D+", "C- y C", "C+ y A/B")) { r <- tryCatch(fit(dd[nse_g == gq], "y_casa"), error = function(err) NULL); if (!is.null(r)) res[[paste(e, gq)]] <- r[, `:=`(esc = e, y = "y_casa", corte = gq, km_coto = kmc)] } }
saveRDS(rbindlist(res), file.path(d06, "08 Auditoria categorias/sensibilidad_auditoria_riesgo.rds"))

