
# figuras_substack.R — figuras para el artículo de divulgación
suppressMessages({library(data.table); library(sf); library(ggplot2); library(scales); library(patchwork); library(ragg)})
d06 <- Sys.getenv("CRIMEN_AMG_DIR", ".")
fd <- file.path(d06, "02 Divulgacion", "figuras"); dir.create(fd, showWarnings = FALSE)
c_gdl <- "#B5523B"; c_ref <- "#9AA0A6"; c_ink <- "#222222"; c_cerr <- "#2F5D7C"; c_abierto <- "#B5523B"
fuente <- "Fuente: análisis propio con datos de la Plataforma de Seguridad de Jalisco (IIEG, 2020–2026), INEGI y OpenStreetMap."
tema <- theme_minimal(base_size = 13) + theme(plot.title = element_text(face = "bold", size = 17, colour = c_ink), plot.title.position = "plot",
  plot.subtitle = element_text(size = 12, colour = "#555555", margin = margin(b = 10)), plot.caption = element_text(size = 9, colour = "#777777", hjust = 0),
  plot.caption.position = "plot", panel.grid.minor = element_blank(), panel.grid.major.y = element_blank(), plot.background = element_rect(fill = "white", colour = NA),
  plot.margin = margin(18, 22, 12, 18))
guarda <- function(p, nombre, w = 8, h = 5) { agg_png(file.path(fd, nombre), width = w, height = h, units = "in", res = 220); print(p); invisible(dev.off()) }

rh <- readRDS(file.path(d06, "homicidio_microregiones.rds")); f <- rh$factor_esc; a <- rh$anios
tasa <- function(h, p) 1e5 * h * f / (p * a)
psz <- rh$por_sit_zona; ps <- rh$por_sit; pz <- rh$por_zona
amg <- ps[, tasa(sum(hom), sum(pob))]
micro <- data.table(lugar = c("Fraccionamientos cerrados", "Cotos medianos", "Privadas", "Guadalajara metropolitana", "Calles sin cierre"),
  tasa = c(ps[sit == "enclave", tasa(hom, pob)], ps[sit == "enclave_chico", tasa(hom, pob)], ps[sit == "calle_cerrada_vecinos", tasa(hom, pob)], amg, ps[sit == "abierto", tasa(hom, pob)]), grupo = "Guadalajara (2020–2026)")

intl <- data.table(lugar = c("Buenos Aires", "São Paulo (estado)", "Ciudad de México", "Medellín", "Bogotá", "Brasil (nacional)", "México (nacional)", "Colombia (nacional)", "Cali"),
  tasa = c(2.5, 6.6, 8.7, 11.7, 15, 20.8, 25.6, 25.7, 41.5), grupo = "América Latina (2024)")
d1 <- rbind(micro, intl)[order(tasa)]; d1[, lugar := factor(lugar, levels = lugar)]
p1 <- ggplot(d1, aes(tasa, lugar, fill = grupo)) + geom_col(width = 0.72) +
  geom_text(aes(label = format(round(tasa, 1), decimal.mark = ".")), hjust = -0.15, size = 3.6, colour = c_ink) +
  scale_fill_manual(values = c("Guadalajara (2020–2026)" = c_gdl, "América Latina (2024)" = c_ref), breaks = c("Guadalajara (2020–2026)", "América Latina (2024)"), name = NULL) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.12))) +
  labs(title = "Una metrópoli, muchas ciudades", subtitle = "Homicidios por cada 100 mil habitantes al año", x = NULL, y = NULL,
       caption = paste0(fuente, "\nGuadalajara: promedio 2020–2026. Referencias: cifras oficiales 2024; Cali con 946 homicidios.")) + tema + theme(legend.position = "top", legend.justification = "left")
guarda(p1, "fig1_homicidio_comparado.png", h = 6)

rp <- readRDS(file.path(d06, "privatizacion_seguridad_homicidio.rds"))
cob <- melt(rp$cobertura, id.vars = c("nse", "nivel"), measure.vars = c("coto", "calle_cerrada"), variable.name = "tipo", value.name = "pct")
cob[, tipo := factor(tipo, levels = c("calle_cerrada", "coto"), labels = c("Privada", "Fraccionamiento cerrado"))]
cob[, nivel := factor(nivel, levels = rev(c("A/B", "C+", "C", "C-", "D+", "D")))]
tot <- cob[, .(pct = sum(pct)), by = nivel]
p2 <- ggplot(cob, aes(pct, nivel, fill = tipo)) + geom_col(width = 0.7) +
  geom_text(data = tot, aes(pct, nivel, label = paste0(round(pct), "%")), inherit.aes = FALSE, hjust = -0.2, size = 3.8, colour = c_ink) +
  scale_fill_manual(values = c("Fraccionamiento cerrado" = c_cerr, "Privada" = "#8FB3CC"), name = NULL) +
  scale_x_continuous(labels = function(x) paste0(x, "%"), expand = expansion(mult = c(0, 0.15))) +
  labs(title = "¿Quién vive tras una barda?", subtitle = "Población que vive en una privada o un fraccionamiento cerrado, por nivel socioeconómico", x = NULL, y = NULL, caption = fuente) +
  tema + theme(legend.position = "top", legend.justification = "left")
guarda(p2, "fig2_acceso_privatizacion.png")

ta <- copy(rp$tasas[nivel %in% c("D+", "C-", "C", "C+", "A/B")]); ta[, `:=`(tasa_abierto = f * 1e5 * hom_abierto / (pob_abierto * rp$anios), tasa_cerrado = f * 1e5 * hom_cerrado / (pob_cerrado * rp$anios))]; ta[, nivel := factor(nivel, levels = c("D+", "C-", "C", "C+", "A/B"))]
tl <- melt(ta, id.vars = "nivel", measure.vars = c("tasa_abierto", "tasa_cerrado"), variable.name = "tipo", value.name = "tasa")
tl[, tipo := factor(tipo, levels = c("tasa_abierto", "tasa_cerrado"), labels = c("Calles sin cierre", "Conjuntos cerrados"))]
p3 <- ggplot(ta) + geom_segment(aes(x = nivel, xend = nivel, y = tasa_cerrado, yend = tasa_abierto), colour = "#CCCCCC", linewidth = 2.2) +
  geom_point(data = tl, aes(nivel, tasa, colour = tipo), size = 4.2) +
  geom_text(data = tl, aes(nivel, tasa, label = format(round(tasa, 1), nsmall = 1), colour = tipo, vjust = ifelse(tipo == "Calles sin cierre", -0.9, 1.9)), size = 3.5, show.legend = FALSE) + scale_y_continuous(limits = c(0, 32)) +
  scale_colour_manual(values = c("Calles sin cierre" = c_abierto, "Conjuntos cerrados" = c_cerr), name = NULL) +
  labs(title = "Tras la barda hay menos homicidio en todos los estratos", subtitle = "Homicidios por cada 100 mil habitantes al año, por nivel socioeconómico de la zona", x = "Nivel socioeconómico", y = NULL,
       caption = paste0(fuente, "\nTasas observadas, sin controles. El nivel D se omite: casi no tiene población en conjuntos cerrados.")) +
  tema + theme(legend.position = "top", legend.justification = "left", panel.grid.major.x = element_blank(), panel.grid.major.y = element_line(colour = "#EEEEEE"))
guarda(p3, "fig3_homicidio_tasas_por_nse.png")

# Tendencia 2020-2025 (registros con coordenadas del indice de criminalidad)
cc <- as.data.table(readRDS(file.path(d06, "crime_clean.rds"))); cc[, anio := as.integer(format(as.Date(fecha), "%Y"))]; cc <- cc[anio <= 2025]
dl <- c("Homicidio doloso" = "Homicidio doloso", "Robo a persona" = "Robo a persona", "Robo a vehiculos particulares" = "Robo de vehículo", "Robo a negocio" = "Robo a negocio", "Robo casa habitacion" = "Robo a casa habitación", "Violencia familiar" = "Violencia familiar", "Lesiones dolosas" = "Lesiones dolosas")
tt <- rbind(cc[, .(delito = "Todos los delitos registrados", n = .N), by = anio], cc[delito %in% names(dl), .(n = .N), by = .(delito = dl[delito], anio)])
tw <- dcast(tt, delito ~ anio, value.var = "n"); tw[, cambio := round(100 * (`2025` / `2020` - 1))]; tw <- tw[match(c("Todos los delitos registrados", dl), delito)]
saveRDS(tw, file.path(d06, "tendencia_2020_2025.rds"))
tm7 <- melt(tw, id.vars = "delito", variable.name = "col", value.name = "v"); tm7[, lab := ifelse(col == "cambio", paste0(ifelse(v > 0, "+", ""), v, "%"), format(v, big.mark = ",", trim = TRUE))]
tm7[, delito := factor(delito, levels = rev(tw$delito))]; tm7[, col := factor(col, levels = c(2020:2025, "cambio"), labels = c(2020:2025, "2020–2025"))]
p7 <- ggplot(tm7, aes(col, delito)) + geom_tile(aes(fill = ifelse(col == "2020–2025", ifelse(v < 0, "baja", "sube"), "n")), colour = "white", linewidth = 1) +
  geom_text(aes(label = lab, fontface = ifelse(col == "2020–2025" | delito == "Todos los delitos registrados", "bold", "plain")), size = 3.7, colour = c_ink) +
  scale_fill_manual(values = c(baja = "#CFE0EC", sube = "#F1D2C8", n = "#F6F6F6"), guide = "none") + scale_x_discrete(position = "top") +
  labs(title = "El delito registrado va a la baja", subtitle = "Delitos registrados por año en la zona metropolitana de Guadalajara", x = NULL, y = NULL,
       caption = paste0(fuente, "\nRegistros con ubicación de la Plataforma de Seguridad de Jalisco. Son delitos registrados, no delitos ocurridos.")) + tema + theme(panel.grid = element_blank(), axis.text.x = element_text(face = "bold"))
guarda(p7, "fig7_tendencia_2020_2025.png", w = 9, h = 4.6)

r4 <- readRDS(file.path(d06, "experimentos_fase4_cierres.rds"))$coefs; rhm <- readRDS(file.path(d06, "experimentos_fase4_homicidio.rds"))$coefs
saca <- function(v) { x <- rbind(r4[run %in% c("F1_lt10","T_casa","T_vehiculo","T_persona","T_negocio","T_vfam") & var == v], rhm[run == "T_hom" & var == v], fill = TRUE)
  x[, delito := c(F1_lt10 = "Todos los delitos", T_casa = "Robo a casa habitación", T_vehiculo = "Robo de vehículo", T_persona = "Robo a persona",
                  T_negocio = "Robo a negocio", T_vfam = "Violencia familiar (referencia)", T_hom = "Homicidio")[run]]
  x[, cambio := 100 * (RR - 1)][] }
e4 <- saca("sitenclave")[run != "T_negocio"][order(cambio)]; e4[, delito := factor(delito, levels = rev(delito))]; e4[, ref := grepl("referencia", delito)]
p4 <- ggplot(e4, aes(cambio, delito, fill = ref)) + geom_col(width = 0.7) + geom_errorbarh(aes(xmin = 100 * (lo - 1), xmax = 100 * (hi - 1)), height = 0.2, colour = "#555555") + geom_vline(xintercept = 0, colour = c_ink) +
  geom_vline(xintercept = e4[ref == TRUE, cambio], linetype = "dashed", colour = "#777777") +
  geom_text(aes(x = 100 * (lo - 1), label = paste0(round(cambio), "%")), hjust = 1.15, size = 3.6, colour = c_ink) +
  scale_fill_manual(values = c(`FALSE` = c_cerr, `TRUE` = c_ref), guide = "none") + scale_x_continuous(labels = function(x) paste0(x, "%"), limits = c(-105, 12), expand = expansion(mult = c(0.04, 0))) +
  labs(title = "Qué cambia dentro de un fraccionamiento cerrado", subtitle = "Diferencia frente a calles sin cierre comparables. La violencia familiar (gris) sirve de referencia:\nrefleja diferencias de perfil y de denuncia que no dependen de la barda. Líneas: intervalo de 95%.",
       x = NULL, y = NULL, caption = paste0(fuente, "\nComparación con la misma configuración vial, actividad comercial, NSE, densidad y municipio.")) + tema
guarda(p4, "fig4_dentro_fracc_cerrado.png", h = 5.4)

e5 <- saca("sitavenida_colindante")[run != "T_negocio"][order(cambio)]; e5[, delito := factor(delito, levels = delito)]
p5 <- ggplot(e5, aes(cambio, delito, fill = lo > 1)) + geom_col(width = 0.7) + geom_vline(xintercept = 0, colour = c_ink) + geom_errorbarh(aes(xmin = 100 * (lo - 1), xmax = 100 * (hi - 1)), height = 0.2, colour = "#555555") +
  geom_text(aes(x = ifelse(cambio > 0, 100 * (hi - 1), 100 * (lo - 1)), label = paste0(ifelse(cambio > 0, "+", ""), round(cambio), "%"), hjust = ifelse(cambio > 0, -0.15, 1.15)), size = 3.6, colour = c_ink) +
  scale_fill_manual(values = c(`TRUE` = c_gdl, `FALSE` = "#C9C9C9"), guide = "none") + scale_x_continuous(labels = function(x) paste0(x, "%"), expand = expansion(mult = 0.18)) +
  labs(title = "En el borde", subtitle = "Avenidas junto a fraccionamientos cerrados, frente a vialidades comparables.\nLíneas: intervalo de 95%. Solo el robo a persona aumenta de forma distinguible.", x = NULL, y = NULL,
       caption = paste0(fuente, "\nComparación con la misma configuración vial, actividad comercial, NSE, densidad y municipio.")) + tema
guarda(p5, "fig5_avenidas_colindantes.png")

# Mapa: NSE y homicidio por hexágono, con fraccionamientos cerrados
hx <- st_transform(readRDS(file.path(d06, "hex_amg_insumo.rds")), 32613); hx$hex <- seq_len(nrow(hx))
HD <- readRDS(file.path(d06, "hexagonos_fase3.rds"))
ca <- readRDS(file.path(d06, "crime_asignado_segmento.rds"))
hp <- st_transform(st_as_sf(ca[delito == "Homicidio doloso" & n_pt < 10], coords = c("x", "y"), crs = 4326), 32613)
hh <- data.table(hex = vapply(st_intersects(hp, hx), function(v) if (length(v)) v[1] else NA_integer_, integer(1)))[!is.na(hex), .(hom = .N), by = hex]
m <- merge(HD[, .(hex, pob, nse_w)], hh, by = "hex", all.x = TRUE); m[is.na(hom), hom := 0L]
m[, tasa := fifelse(pob >= 300, 1e5 * hom * f / (pob * a), NA_real_)]
m[, tasa_c := cut(tasa, c(-Inf, 0, 5, 10, 20, 40, Inf), labels = c("0", "hasta 5", "5–10", "10–20", "20–40", "más de 40"))]
m[, nse_c := cut(nse_w, c(0, 2.5, 3.5, 4.5, 5.5, 6.5, 7.1), labels = c("D", "D+", "C-", "C", "C+", "A/B"))]
hxm <- merge(hx, m, by = "hex")
enc <- st_read(file.path(d06, "cierres_v9_segmentos.gpkg"), quiet = TRUE); enc <- enc[enc$enclave9 == 1 | enc$enclave9 == TRUE, ]
bb <- st_bbox(hxm[!is.na(hxm$tasa), ])
tm <- theme_void(base_size = 12) + theme(plot.title = element_text(face = "bold", size = 13), legend.position = "bottom", legend.title = element_text(size = 10),
  legend.text = element_text(size = 9), plot.background = element_rect(fill = "white", colour = NA))
mA <- ggplot() + geom_sf(data = hxm, aes(fill = nse_c), colour = NA) + geom_sf(data = enc, aes(colour = "Calles dentro de fraccionamientos cerrados"), linewidth = 0.4) + scale_colour_manual(values = c("Calles dentro de fraccionamientos cerrados" = "#00A651"), name = NULL, guide = guide_legend(order = 2, override.aes = list(linewidth = 2))) +
  scale_fill_manual(values = c("D" = "#F1E3D3", "D+" = "#E3C7A8", "C-" = "#C9A27E", "C" = "#8FB3CC", "C+" = "#4F86AE", "A/B" = "#1F4E79"), na.value = "#F4F4F4", name = "Nivel socioeconómico", drop = FALSE, na.translate = FALSE) +
  coord_sf(xlim = bb[c(1,3)], ylim = bb[c(2,4)], datum = NA) + labs(title = "Nivel socioeconómico y fraccionamientos cerrados") + tm + guides(fill = guide_legend(nrow = 1, title.position = "top", order = 1)) + theme(legend.box = "vertical")
mB <- ggplot() + geom_sf(data = hxm, aes(fill = tasa_c), colour = NA) + geom_sf(data = enc, aes(colour = "Calles dentro de fraccionamientos cerrados"), linewidth = 0.4) + scale_colour_manual(values = c("Calles dentro de fraccionamientos cerrados" = "#00A651"), name = NULL, guide = guide_legend(order = 2, override.aes = list(linewidth = 2))) +
  scale_fill_manual(values = c("0" = "#F7F4EF", "hasta 5" = "#F3D9C4", "5–10" = "#E8B08C", "10–20" = "#D9805A", "20–40" = "#B5523B", "más de 40" = "#7A2A1C"),
                    na.value = "#F4F4F4", name = "Homicidios por 100 mil hab. al año", drop = FALSE, na.translate = FALSE) +
  coord_sf(xlim = bb[c(1,3)], ylim = bb[c(2,4)], datum = NA) + labs(title = "Homicidio y fraccionamientos cerrados") + tm + guides(fill = guide_legend(nrow = 1, title.position = "top", order = 1)) + theme(legend.box = "vertical")
p6 <- (mA | mB) + plot_annotation(title = "Dónde está la barda y dónde está la violencia",
  subtitle = "Hexágonos de ~0.2 km². En verde, las calles dentro de fraccionamientos cerrados.",
  caption = paste0(fuente, "\nHexágonos con menos de 300 habitantes en gris claro."),
  theme = theme(plot.title = element_text(face = "bold", size = 17), plot.subtitle = element_text(size = 12, colour = "#555555"),
                plot.caption = element_text(size = 9, colour = "#777777", hjust = 0), plot.background = element_rect(fill = "white", colour = NA)))
guarda(p6, "fig6_mapa_nse_homicidio_cierres.png", w = 14, h = 8.6)
cat("FIN\n", file = file.path(fd, "figuras_log.txt"))

