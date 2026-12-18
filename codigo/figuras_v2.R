# figuras_v2.R — figuras con los resultados por estrato, zona y tamano, y mapa de sintaxis espacial.
suppressMessages({library(data.table); library(sf); library(ggplot2); library(patchwork); library(ragg)})
d06 <- Sys.getenv("CRIMEN_AMG_DIR", ".")
fd <- file.path(d06, "02 Divulgacion", "figuras"); lf <- file.path(d06, "figuras_v2_log.txt"); cat("", file = lf); lg <- function(...) cat(format(Sys.time(), "%H:%M:%S"), ..., "\n", file = lf, append = TRUE)
c_ink <- "#222222"; fuente <- "Fuente: análisis propio con datos de la Plataforma de Seguridad de Jalisco (IIEG, 2020–2026), INEGI y OpenStreetMap."
tema <- theme_minimal(base_size = 13) + theme(plot.title = element_text(face = "bold", size = 17, colour = c_ink), plot.title.position = "plot",
  plot.subtitle = element_text(size = 12, colour = "#555555", margin = margin(b = 10)), plot.caption = element_text(size = 9, colour = "#777777", hjust = 0), plot.caption.position = "plot",
  panel.grid.minor = element_blank(), panel.grid.major.y = element_blank(), plot.background = element_rect(fill = "white", colour = NA), plot.margin = margin(18, 22, 12, 18), legend.position = "top", legend.justification = "left")
guarda <- function(p, nombre, w = 8, h = 5) { agg_png(file.path(fd, nombre), width = w, height = h, units = "in", res = 220); print(p); invisible(dev.off()) }
h <- readRDS(file.path(d06, "heterogeneidad_resultados.rds")); h[, `:=`(c = 100 * (RR - 1), l = 100 * (lo - 1), u = 100 * (hi - 1))]
dl <- c(hom = "Homicidio", vehiculo = "Robo de vehículo", persona = "Robo a persona", total = "Todos los delitos", casa = "Robo a casa habitación", vfam = "Violencia familiar (referencia)")
pal3 <- c("D y D+" = "#B5523B", "C- y C" = "#C9A227", "C+ y A/B" = "#2F5D7C")
dot <- function(x, grupo, pal, titulo, sub, lim) { x <- copy(x); x[, delito := factor(dl[delito], levels = rev(dl))]; x[, u2 := pmin(u, lim[2])]
  ggplot(x, aes(c, delito, colour = get(grupo))) + geom_vline(xintercept = 0, colour = c_ink) +
    geom_linerange(aes(xmin = l, xmax = u2), position = position_dodge(width = 0.62), linewidth = 0.9, alpha = 0.55) + geom_point(position = position_dodge(width = 0.62), size = 3.2) +
    scale_colour_manual(values = pal, name = NULL, guide = guide_legend(reverse = TRUE)) + scale_x_continuous(labels = function(v) paste0(ifelse(v > 0, "+", ""), v, "%"), limits = lim) +
    labs(title = titulo, subtitle = sub, x = NULL, y = NULL, caption = paste0(fuente, "\nDiferencia frente a calles sin cierre comparables. Las líneas son el intervalo de confianza de 95%; si cruzan el cero, la diferencia no es clara.")) +
    tema + theme(panel.grid.major.y = element_line(colour = "#EEEEEE")) }
xe <- h[var == "fracc" & corte %in% names(pal3)]; xe[, g := factor(corte, levels = names(pal3))]
guarda(dot(xe, "g", pal3, "Dentro del fraccionamiento cerrado, por estrato", "La calle es más segura en todos los estratos; la casa, solo en el alto", c(-100, 55)), "fig4_dentro_por_estrato.png", h = 6)
# (corte por zona eliminado: el "poniente" era un rectangulo trazado a mano)

xa <- h[var == "avenida_colindante" & corte %in% names(pal3) & delito %in% c("persona", "vehiculo", "total", "casa")]; xa[, g := factor(corte, levels = names(pal3))]
guarda(dot(xa, "g", pal3, "En el borde: avenidas junto a fraccionamientos cerrados", "Más robo a persona y de vehículo en los estratos bajo y medio", c(-60, 160)) + labs(caption = paste0(fuente, "\nDiferencia frente a vialidades comparables. Las líneas son el intervalo de confianza de 95%.")), "fig5_avenidas_por_estrato.png", h = 5)
rc <- readRDS(file.path(d06, "robo_casa_por_tamano.rds"))$coefs[grepl("^cat7[1-5]", var) & delito %in% c("casa", "vehiculo")]
rc[, `:=`(c = 100 * (RR - 1), l = 100 * (lo - 1), u = pmin(100 * (hi - 1), 30), k = substr(sub("cat7", "", var), 1, 1))]
tl <- c("1" = "Privada\nmenos de\n100 m", "2" = "Privada\n100–300 m\n", "3" = "Coto\nmediano\n0.3–1.5 km", "4" = "Fraccionamiento\ncerrado\n1.5–6 km", "5" = "Fraccionamiento\ncerrado\n6 km o más"); rc[, tam := factor(tl[k], levels = tl)]; rc[, d2 := factor(ifelse(delito == "casa", "Robo a casa habitación", "Robo de vehículo"), levels = c("Robo de vehículo", "Robo a casa habitación"))]
p9 <- ggplot(rc, aes(tam, c, colour = d2, group = d2)) + geom_hline(yintercept = 0, colour = c_ink) + geom_linerange(aes(ymin = l, ymax = u), position = position_dodge(width = 0.35), linewidth = 0.9, alpha = 0.55) + geom_line(position = position_dodge(width = 0.35), linewidth = 0.6, alpha = 0.6) + geom_point(position = position_dodge(width = 0.35), size = 3.4) +
  scale_colour_manual(values = c("Robo de vehículo" = "#2F5D7C", "Robo a casa habitación" = "#B5523B"), name = NULL) + scale_y_continuous(labels = function(v) paste0(ifelse(v > 0, "+", ""), v, "%"), limits = c(-85, 30)) +
  labs(title = "La casa: menos robo en privadas y cotos medianos", subtitle = "En los fraccionamientos cerrados no hay diferencia. Diferencia frente a calles sin cierre comparables,\nsegún el tamaño del conjunto cerrado", x = NULL, y = NULL, caption = paste0(fuente, "\nLas líneas verticales son el intervalo de confianza de 95%.")) +
  tema + theme(panel.grid.major.y = element_line(colour = "#EEEEEE"), panel.grid.major.x = element_blank())
guarda(p9, "fig9_casa_por_tamano.png", h = 5.4); lg("graficas listas")
# Mapa de sintaxis espacial: integracion por segmento y fraccionamientos cerrados
g <- readRDS(file.path(d06, "ss_geom.rds")); ss <- readRDS(file.path(d06, "ss_full.rds")); inv <- readRDS(file.path(d06, "inventario_cierres_segmentos.rds")); sc <- readRDS(file.path(d06, "segmentos_covariables_fase3.rds"))
ok <- !is.na(ss$T1024_Integration_R50_step) & !is.na(sc$hex); it <- ss$T1024_Integration_R50_step
br <- quantile(it[ok], seq(0, 1, 0.1), na.rm = TRUE); dec <- cut(it, unique(br), include.lowest = TRUE, labels = FALSE)
S <- st_sf(dec = factor(dec[ok]), cerr = (inv$enclave9 | inv$enclave9_chico)[ok], geometry = st_geometry(g)[ok]); S <- S[order(S$dec), ]
pal <- c("#2C3E7B", "#3F6FB0", "#5BA3C9", "#8CCBC0", "#C4E3B0", "#F3E99A", "#F9C76B", "#F29B4C", "#E0662F", "#B8321F"); names(pal) <- as.character(1:10)
bb <- st_bbox(st_transform(st_as_sfc(st_bbox(c(xmin = -103.60, xmax = -103.20, ymin = 20.44, ymax = 20.80), crs = 4326)), 32613))
tm <- theme_void(base_size = 12) + theme(plot.title = element_text(face = "bold", size = 13), legend.position = "bottom", legend.title = element_text(size = 10), legend.text = element_text(size = 9), plot.background = element_rect(fill = "white", colour = NA))
mapa <- function(xl, yl, lw, tit, cierres = TRUE) { p <- ggplot() + geom_sf(data = S, aes(colour = dec), linewidth = lw, show.legend = TRUE) + scale_colour_manual(values = pal, name = "Integración (de menos a más conectada con toda la ciudad)", labels = c("baja", rep("", 8), "alta"), guide = guide_legend(nrow = 1, title.position = "top", override.aes = list(linewidth = 3), keywidth = unit(0.9, "cm")))
  if (cierres) p <- p + geom_sf(data = S[S$cerr, ], colour = "#111111", linewidth = lw * 1.6)
  p + coord_sf(xlim = xl, ylim = yl, datum = NA) + labs(title = tit) + tm }
zb <- st_bbox(st_transform(st_as_sfc(st_bbox(c(xmin = -103.47, xmax = -103.39, ymin = 20.66, ymax = 20.73), crs = 4326)), 32613))
mA <- mapa(bb[c(1, 3)], bb[c(2, 4)], 0.12, "Área Metropolitana de Guadalajara") + annotate("rect", xmin = zb[1], xmax = zb[3], ymin = zb[2], ymax = zb[4], fill = NA, colour = "#111111", linewidth = 0.6)
mB <- mapa(zb[c(1, 3)], zb[c(2, 4)], 0.45, "Detalle (recuadro)")
p8 <- (mA | mB) + plot_layout(widths = c(1.25, 1), guides = "collect") + plot_annotation(title = "Qué tan conectada está cada calle con el resto de la ciudad", subtitle = "Integración de la red vial (space syntax). En negro, las calles dentro de fraccionamientos cerrados y cotos medianos: bolsas de baja integración.",
  caption = "Fuente: modelo de sintaxis espacial del AMG, elaboración propia; inventario de cierres del estudio.", theme = theme(plot.title = element_text(face = "bold", size = 17), plot.subtitle = element_text(size = 12, colour = "#555555"), plot.caption = element_text(size = 9, colour = "#777777", hjust = 0), plot.background = element_rect(fill = "white", colour = NA), legend.position = "bottom"))
guarda(p8, "fig8_sintaxis_espacial_integracion.png", w = 14, h = 8.6); lg("FIN")

