# Diccionario de datos

## datos/segmentos_amg.csv.gz
Una fila por segmento de calle (694,998). Se une con `red_segmentos_amg.gpkg` por `id_segmento`.

| Columna | Descripción |
|---|---|
| `id_segmento` | Identificador del segmento en el modelo de space syntax |
| `longitud_m` | Longitud del segmento en metros |
| `conectividad` | Número de segmentos conectados directamente |
| `integracion_r50`, `integracion_r3` | Integración a radio de 50 y de 3 pasos |
| `eleccion_r50`, `eleccion_r3` | Elección (tránsito de paso potencial) a radio de 50 y de 3 pasos |
| `hexagono` | Identificador del hexágono (se une con `hexagonos_amg.gpkg`) |
| `nse_2022` | Nivel socioeconómico de la manzana más cercana, escala continua (2 = D … 7 = A/B) |
| `densidad_hex` | Densidad de población del hexágono |
| `negocios_segmento` | Establecimientos DENUE asignados al segmento |
| `negocios_hexagono` | Establecimientos DENUE en el hexágono |
| `cierre` | `fraccionamiento_cerrado` (conjunto de 1.5 km de calle cerrada o más), `coto_mediano` (0.3 a 1.5 km), `privada` (menos de 0.3 km) o `sin_cierre` |
| `cierre_origen` | De dónde viene la clasificación: OSM acceso privado, casetas y plumas o Censo 2020, verificación en imágenes de calle o polígono manual (con su nombre) |
| `cierre_id_conjunto` | Identificador del conjunto conectado de calles cerradas |
| `cierre_km_grupo` | Kilómetros de calle cerrada del conjunto (tras unir privadas contiguas); determina la categoría de `cierre` |
| `situacion_modelo` | Categoría usada en los modelos: `abierto`, `perimetro_100_300`, `perimetro_0_100`, `avenida_colindante`, `calle_cerrada_vecinos` (privada), `enclave` (fraccionamiento cerrado), `enclave_chico` (coto mediano) |
| `dist_fracc_cerrado_m` | Distancia al fraccionamiento cerrado más cercano |
| `vialidad_principal` | Verdadero si es vialidad principal según OpenStreetMap |
| `delitos_todos` | Delitos registrados asignados al segmento, todos los tipos |
| `delitos_sin_punto_generico` | Igual, excluyendo los puntos con 10 o más registros apilados |
| `homicidio`, `robo_persona`, `robo_vehiculo`, `robo_casa`, `robo_negocio`, `violencia_familiar`, `lesiones_dolosas`, `robo_int_vehiculo`, `robo_autopartes`, `robo_motocicleta`, `abuso_sexual_infantil`, `violacion`, `feminicidio` | Conteos por tipo, excluyendo puntos genéricos |

## red_segmentos_amg.gpkg (se descarga del Release)
Geometría de los segmentos (líneas, EPSG:32613) con `id_segmento`, `cierre` y `situacion_modelo`.

## datos/delitos_registros_asignados.csv.gz
Una fila por delito registrado con ubicación (unos 300 mil), tal como viene en la fuente, más el segmento asignado.

| Columna | Descripción |
|---|---|
| `fecha`, `delito`, `colonia`, `municipio` | Como en el índice de criminalidad |
| `lon`, `lat` | Coordenadas de la fuente (WGS84) |
| `registros_en_el_punto` | Cuántos registros comparten exactamente esa coordenada; 10 o más indica punto genérico de colonia |
| `id_segmento` | Segmento de calle más cercano |
| `dist_segmento_m` | Distancia del punto a ese segmento |

## datos/delitos_por_hexagono.csv y hexagonos_amg.gpkg
Conteos por hexágono (unos 0.2 km²) y tipo de delito, excluyendo puntos genéricos.

## datos/homicidio_por_colonia.csv
Homicidios dolosos 2020–2026 por colonia según el registro, con población aproximada y tasa anual por 100 mil habitantes. La población se estimó asignando cada manzana a la colonia del registro delictivo más cercano (hasta 200 m); úsese como orden de magnitud.

## datos/tendencia_2020_2025.csv
Delitos registrados con ubicación por año y tipo, y cambio porcentual 2020–2025.

## datos/poligonos_manuales.gpkg, estado_correcciones.csv
- `poligonos_manuales.gpkg`: polígonos dibujados a mano con `accion` (agregar o quitar), `nombre` y `motivo`.
- `estado_correcciones.csv`: los casos revisados en imágenes de calle durante la auditoría, con su veredicto.

## datos/ — capas y tablas de auditoría del inventario
- `retirados_brechas.gpkg`: tramos retirados por ser brechas o caminos rurales.
- `retirados_no_residenciales.gpkg`: tramos de conjuntos retirados por no residenciales (regla DENUE o auditoría por muestra).
- `retirados_auditoria_dirigida.gpkg`: tramos retirados en la auditoría dirigida, con el `motivo`.
- `auditoria_categorias_auditado MRR.csv`: auditoría por muestra (120 conjuntos), con `es_cerrado`, `control_acceso`, `un_solo_conjunto`, `tamano_correcto` y `nota`.
- `auditoria_riesgo_error_AuditadoMRR.csv`: lista de conjuntos con más señales de error, con su puntaje (`riesgo`), las señales que lo explican (`senales`) y, en los revisados, `es_cerrado`, `tipo_real`, `control_acceso` y `nota`. `g9` corresponde a `cierre_id_conjunto`.
- `auditoria_tipos_cierre.gpkg` (se descarga del Release): capas `conjuntos` (un punto por conjunto, con `tipo_cierre` según las barreras y etiquetas de OSM), `segmentos`, `barreras_osm` y `osm_restringidas_no_incluidas` (posibles omisiones, con `por_que_no_entro`). Estilos de QGIS en los .qml.
- `consulta_overpass_osm.txt`: consulta exacta a OpenStreetMap y filtros posteriores.

## resultados/
| Archivo | Contenido |
|---|---|
| `coeficientes_modelos_por_delito.csv` | Razones de tasas (RR) con intervalo de 95% por modelo (`run`) y variable. `F1_lt10` = todos los delitos; `T_casa`, `T_vehiculo`, `T_persona`, `T_negocio`, `T_vfam`, `T_hom` = por tipo |
| `descriptivos_por_situacion.csv` | Segmentos, kilómetros, delitos y NSE por categoría |
| `coeficientes_homicidio_nse_cierre.csv` | Modelos de homicidio con y sin NSE, con y sin cierre, y con interacción |
| `homicidio_cerrado_abierto_por_nse_sin_escalar.csv` | Homicidios, población y tasa por nivel socioeconómico, en calles cerradas y sin cierre. Multiplicar las tasas por el factor de `parametros.txt` para compensar los homicidios en puntos genéricos |
| `tasa_homicidio_por_situacion.csv` | Tasas ya escaladas, con intervalo |
| `coeficientes_una_entrada_sin_cierre.csv`, `descriptivos_una_entrada_sin_cierre.csv` | Conjuntos de una sola entrada sin control de acceso |
| `robo_negocio_por_establecimiento.csv` | Robo a negocio por establecimiento |
| `sensibilidad_peor_caso_auditoria.csv` | Prueba de peor caso: RR por categoría con el inventario sin la auditoría dirigida (`A_sin_auditoria_dirigida`), corregido por ella (`B_corregido`) y excluyendo además todos los conjuntos sospechosos sin revisar (`C_peor_caso`) |
| `heterogeneidad_por_estrato.csv` | RR por categoría (`var`), estrato socioeconómico (`corte`: todos, D y D+, C- y C, C+ y A/B) y delito, con intervalo de 95% y número de delitos (`n`) |
| `diferencia_por_tamano_conjunto.csv` | RR por tamaño del conjunto cerrado (cinco grupos) y delito |
| `sensibilidad_umbral_tamano.csv` | Robo a casa, robo a persona y violencia familiar por tamaño del conjunto, con el tamaño medido en km (umbrales 0.3/1.5, 0.2/1.0 y 0.5/3.0) o en número de segmentos (10/50) |
| `sensibilidad_densidad.csv`, `densidad_por_categoria.csv` | Modelos con densidad local de población (9 ha alrededor del segmento) como control y por habitante, y densidad por categoría de cierre |
| `parametros.txt` | Años del periodo y factor de escala del homicidio |

Una RR de 0.24 significa 76% menos; una de 1.36, 36% más.

