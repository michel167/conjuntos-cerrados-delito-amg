# tablas_paper.R — genera en markdown las tablas del paper a partir de los resultados guardados.
suppressMessages(library(data.table))
d06 <- Sys.getenv("CRIMEN_AMG_DIR", ".")
rd <- function(n) readRDS(file.path(d06, n))
f1 <- function(v) sub("^-", "−", sprintf("%+.0f", 100 * (v - 1)))
pc <- function(RR, lo, hi) sprintf("%s%% (%s a %s)", f1(RR), f1(lo), f1(hi))
rr <- function(RR, lo, hi) sprintf("%.2f (%.2f–%.2f)", RR, lo, hi)
mil <- function(x) formatC(round(x), big.mark = ",", format = "d")
md <- function(h, rows) { h <- paste0("| ", paste(h, collapse = " | "), " |"); s <- paste0("|", paste(rep("----------------", lengths(regmatches(h, gregexpr("\\|", h))) - 1), collapse = "|"), "|")
  paste(c(h, s, apply(rows, 1, function(r) paste0("| ", paste(r, collapse = " | "), " |"))), collapse = "\n") }
E <- rd("experimentos_fase4_cierres.rds"); H <- rd("experimentos_fase4_homicidio.rds"); cf <- rbind(E$coefs, H$coefs); T <- list()
# Tabla 1
lab <- c(abierto = "Sin cierre, a más de 300 m de un fraccionamiento cerrado", perimetro_100_300 = "Sin cierre, a 100–300 m", perimetro_0_100 = "Sin cierre, a menos de 100 m", avenida_colindante = "Avenida colindante",
  calle_cerrada_vecinos = "Privada (menos de 0.3 km)", enclave_chico = "Coto mediano (0.3 a 1.5 km)", enclave = "Fraccionamiento cerrado (1.5 km o más)")
x <- E$desc[match(names(lab), as.character(sit))]
T$t1 <- md(c("Categoría", "Segmentos", "Kilómetros", "Delitos por km", "NSE medio"), cbind(lab, mil(x$segs), mil(x$km), sprintf("%.1f", x$tasa_km), sprintf("%.2f", x$nse22)))
# Tabla 2
vv <- c(Integration_z = "Integración (radio 50)", Choice_z = "Elección (radio 50)", Connectivity_z = "Conectividad", NSE22_z = "Nivel socioeconómico", DensHex_z = "Densidad de población (hexágono)", DenueSeg_z = "Negocios en el segmento", DenueHex_z = "Negocios en el hexágono")
g <- function(rn) { y <- cf[run == rn]; y[match(names(vv), var), rr(RR, lo, hi)] }
T$t2 <- md(c("Variable", "Todos los delitos", "Homicidio doloso"), cbind(vv, g("F1_lt10"), g("T_hom")))
# Tabla 3
runs <- c(F1_lt10 = "Todos los delitos", T_hom = "Homicidio doloso", T_vehiculo = "Robo de vehículo", T_persona = "Robo a persona", T_negocio = "Robo a negocio", T_casa = "Robo a casa habitación", T_vfam = "Violencia familiar")
cs <- c("sitenclave", "sitenclave_chico", "sitcalle_cerrada_vecinos", "sitavenida_colindante")
m3 <- sapply(cs, function(v) sapply(names(runs), function(r) cf[run == r & var == v, pc(RR, lo, hi)]))
NE <- rd("robo_negocio_por_establecimiento.rds")$neg_por_est; m3["T_negocio", ] <- sapply(cs, function(v) NE[var == v, pc(RR, lo, hi)])
rownames(m3)[rownames(m3) == "T_negocio"] <- "T_negocio"; runs["T_negocio"] <- "Robo a negocio, por establecimiento"
T$t3 <- md(c("Delito", "Fraccionamiento cerrado", "Coto mediano", "Privada", "Avenida colindante"), cbind(runs, m3))
T$sens3 <- cf[run %in% c("F1_all", "F1_lt3") & var %in% c("sitenclave", "sitenclave_chico"), .(run, var, v = pc(RR, lo, hi))]
T$perim <- cf[var %in% c("sitperimetro_0_100", "sitperimetro_100_300") & run %in% c("F1_lt10", "T_persona", "T_hom"), .(run, var, v = pc(RR, lo, hi))]
# Tabla 4
M <- rd("morfologia_una_entrada.rds"); dl <- c(total = "Todos los delitos", homicidio = "Homicidio doloso", vehiculo = "Robo de vehículo", persona = "Robo a persona", casa = "Robo a casa habitación")
mm <- function(v) sapply(names(dl), function(d) M$coefs[delito == d & var == v, pc(RR, lo, hi)])
T$t4 <- md(c("Delito", "Una entrada, sin control de acceso", "Fraccionamiento cerrado"), cbind(dl, mm("sit2una_entrada_verificada_abierta"), mm("sit2enclave")))
T$morf_desc <- M$desc[sit2 %in% c("abierto", "una_entrada_verificada_abierta")]
# Tabla 5
MR <- rd("homicidio_microregiones.rds"); z <- MR$por_sit_zona; s <- MR$por_sit
f5 <- function(n, x) c(n, mil(x$hom), sprintf("%.1f", x$tasa), sprintf("%.1f a %.1f", x$lo, x$hi))
T$t5 <- md(c("Calles", "Homicidios registrados", "Tasa", "Intervalo de 95%"), rbind(f5("Fraccionamientos cerrados", s[sit == "enclave"]), f5("Cotos medianos", s[sit == "enclave_chico"]), f5("Privadas", s[sit == "calle_cerrada_vecinos"]), f5("Sin cierre", s[sit == "abierto"])))
# Tabla 6
P <- rd("privatizacion_seguridad_homicidio.rds"); t6 <- P$tasas[nivel %in% c("D+", "C-", "C", "C+", "A/B")]; f6 <- rd("homicidio_microregiones.rds")$factor_esc; t6 <- copy(t6)[, `:=`(tasa_abierto = round(f6 * 1e5 * hom_abierto / (pob_abierto * P$anios), 1), tasa_cerrado = round(f6 * 1e5 * hom_cerrado / (pob_cerrado * P$anios), 1))]
T$t6 <- md(c("Nivel", "Calles sin cierre", "Conjuntos cerrados", "Diferencia"), cbind(t6$nivel, sprintf("%.1f", t6$tasa_abierto), sprintf("%.1f", t6$tasa_cerrado), sprintf("%.1f", t6$tasa_abierto - t6$tasa_cerrado)))
T$t6_D <- copy(P$tasas[nivel == "D"])[, `:=`(tasa_abierto = round(f6 * 1e5 * hom_abierto / (pob_abierto * P$anios), 1), tasa_cerrado = round(f6 * 1e5 * hom_cerrado / (pob_cerrado * P$anios), 1))]; T$pcoefs <- P$coefs[grepl("NSE", var)]; T$t6_red <- t6[, .(nivel, red = round(100 * (1 - tasa_cerrado / tasa_abierto)))]
# Tabla 9
C <- rd("robo_casa_por_tamano.rds"); tl <- c("cat71 privada de menos de 100 m" = "Privada de menos de 100 m", "cat72 privada de 100 a 300 m" = "Privada de 100 a 300 m", "cat73 coto de 0.3 a 1.5 km" = "Coto mediano, 0.3 a 1.5 km",
  "cat74 fraccionamiento de 1.5 a 6 km" = "Fraccionamiento cerrado de 1.5 a 6 km", "cat75 fraccionamiento de 6 km o mas" = "Fraccionamiento cerrado de 6 km o más")
km9 <- C$desc[match(sub("^cat7", "", names(tl)), as.character(cat7)), km]
c9 <- function(d) C$coefs[delito == d][match(names(tl), var), pc(RR, lo, hi)]
T$t9 <- md(c("Tamaño del conjunto", "Km", "Robo a casa habitación", "Robo de vehículo", "Robo a persona", "Violencia familiar"), cbind(tl, mil(km9), c9("casa"), c9("vehiculo"), c9("persona"), c9("vfam")))
# Tablas 10-12
HT <- rd("heterogeneidad_resultados.rds"); cortes <- c("todos", "D y D+", "C- y C", "C+ y A/B"); dh <- c(total = "Todos los delitos", hom = "Homicidio doloso", vehiculo = "Robo de vehículo", persona = "Robo a persona", casa = "Robo a casa habitación", vfam = "Violencia familiar")
th <- function(v) { m <- sapply(cortes, function(k) sapply(names(dh), function(d) HT[var == v & corte == k & delito == d, if (.N) pc(RR, lo, hi) else "—"])); md(c("Delito", "Toda la metrópoli", "D y D+", "C- y C", "C+ y A/B"), cbind(dh, m)) }
T$t10 <- th("fracc"); T$t11 <- th("coto"); T$t12 <- th("avenida_colindante"); T$het_priv <- HT[var == "privada" & delito == "casa", .(corte, v = pc(RR, lo, hi))]
# Tabla 13
# Tabla 14
SU <- rd("sensibilidad_umbral_tamano.rds"); es <- unique(SU$coefs$especificacion); lb14 <- c("Kilómetros, 0.3 y 1.5 (estudio)", "Segmentos, 10 y 50", "Kilómetros, 0.2 y 1.0", "Kilómetros, 0.5 y 3.0"); tm <- c("1 chico" = "Chico", "2 mediano" = "Mediano", "3 grande" = "Grande")
r14 <- do.call(rbind, lapply(seq_along(es), function(i) t(sapply(names(tm), function(k) { y <- SU$coefs[especificacion == es[i] & tamano == k]
  c(if (k == "1 chico") lb14[i] else "", tm[k], mil(SU$desc[especificacion == es[i] & tamano == k, km]), y[delito == "casa", pc(RR, lo, hi)], y[delito == "persona", pc(RR, lo, hi)], y[delito == "vfam", pc(RR, lo, hi)]) }))))
T$t13 <- md(c("Medida y umbrales", "Tamaño", "Km", "Robo a casa habitación", "Robo a persona", "Violencia familiar"), r14)
T$su <- SU$coefs
# peor caso auditoria
SA <- readRDS(file.path(d06, "08 Auditoria categorias/sensibilidad_auditoria_riesgo.rds")); T$sa <- SA[, .(esc, y, corte, var, v = pc(RR, lo, hi), km_coto)]
T$neg <- rd("robo_negocio_por_establecimiento.rds")$neg_por_est
D <- rd("densidad_cierres.rds"); dl15 <- c(y_total = "Todos los delitos", y_hom = "Homicidio doloso", y_vehiculo = "Robo de vehículo", y_persona = "Robo a persona", y_casa = "Robo a casa habitación")
es15 <- c("A0 base (por km)", "A1 base + densidad local", "B por habitante (9 ha)"); cat15 <- c(sitenclave = "Fraccionamiento cerrado", sitenclave_chico = "Coto mediano", sitcalle_cerrada_vecinos = "Privada")
r15 <- do.call(rbind, lapply(names(dl15), function(y) t(sapply(names(cat15), function(vv) c(if (vv == "sitenclave") dl15[y] else "", cat15[vv], sapply(es15, function(e) D$coefs[delito == y & var == vv & especificacion == e, pc(RR, lo, hi)]))))))
T$t14 <- md(c("Delito", "Categoría", "Por km (modelo principal)", "Por km, con densidad local", "Por habitante"), r15); T$dens_desc <- D$desc; T$dens_mz <- D$densidad_manzana
saveRDS(T, file.path(d06, "tablas_paper.rds"))
