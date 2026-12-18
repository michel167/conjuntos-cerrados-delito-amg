# El costo de la barda y el miedo de afuera: datos abiertos

Datos, inventario de calles cerradas, código y resultados del análisis de delito registrado y conjuntos residenciales cerrados en el Área Metropolitana de Guadalajara (2020–2026).

Autor: Michel Rosado Rivial. Versión de los datos: octubre de 2026.

El propósito de publicar esto es que el análisis se discuta, se corrija y se amplíe. Si encuentras un error o tienes una lectura distinta, abre un *issue* en este repositorio (pestaña **Issues**) o propone un cambio con un *pull request*.

El documento técnico completo está en [`documentos/`](documentos/) (PDF) y en versión de texto en [`documentos/articulo.md`](documentos/articulo.md).

## Qué contiene

| Carpeta | Contenido |
|---|---|
| `datos/` | Tabla por segmento de calle, registros de delitos con el segmento asignado, delitos por hexágono, homicidio por colonia, tendencia anual y las correcciones manuales al inventario |
| `resultados/` | Coeficientes de los modelos y tablas de tasas que respaldan cada cifra del artículo |
| `codigo/` | Scripts de R que producen el inventario, los modelos y las figuras |
| `documentos/` | El artículo y sus figuras |

El detalle de cada archivo y cada columna está en `DICCIONARIO.md`.

### Archivos pesados (en el Release, no en el repositorio)

GitHub no admite archivos de más de 100 MB en el repositorio. Estas dos capas se descargan desde la sección **Releases** (versión `v2026.10`) y se colocan en `datos/`:

| Archivo | Tamaño | Contenido |
|---|---|---|
| `red_segmentos_amg.gpkg` | 122 MB | Geometría de los 694,998 segmentos (EPSG:32613) con `id_segmento`, `cierre` y `situacion_modelo` |
| `auditoria_tipos_cierre.gpkg` | 31 MB | Capas de auditoría del inventario: conjuntos, segmentos, barreras OSM y vías restringidas no incluidas |

Todos los modelos por tipo de delito se pueden volver a ajustar solo con `datos/segmentos_amg.csv.gz`, sin esas capas.

## Cómo se hizo, en breve

- Unidad de análisis: 694,998 segmentos de calle de un modelo de space syntax del AMG (EPSG:32613).
- Cada delito con ubicación se asignó al segmento más cercano. Se excluyeron de los modelos los registros apilados en un punto genérico de colonia (puntos con 10 o más registros).
- Modelos: binomial negativa por segmento, con la longitud como exposición; controles de configuración vial (integración, elección, conectividad), nivel socioeconómico, densidad, negocios en el segmento y en su entorno y municipio; errores agrupados por hexágono.
- Conjunto residencial cerrado (conjunto cerrado): grupo de calles residenciales conectadas entre sí cuyo acceso desde la vía pública está restringido por caseta, pluma, portón o reja; se clasifica en privada, coto mediano o fraccionamiento cerrado según los kilómetros de calle cerrada.
- Inventario de cierres: unión de (a) calles residenciales con acceso privado en OpenStreetMap, (b) calles con restricción de paso del Censo 2020 confirmadas por OSM o por revisión visual, (c) conjuntos detectados por casetas y plumas, y (d) correcciones manuales verificadas en imágenes de calle. Los conjuntos conectados que comparten una calle local abierta de 200 m o menos se unen, y cada conjunto se clasifica por los kilómetros de calle cerrada que suma: privada (menos de 0.3 km), coto mediano (0.3 a 1.5 km) y fraccionamiento cerrado (1.5 km o más). Se retiraron: brechas y caminos rurales con etiqueta de acceso privado (tramos a más de 100 m de cualquier manzana habitada y lineales; `datos/retirados_brechas.gpkg`); conjuntos no residenciales sin población colindante y con actividad industrial o de bodega según el DENUE, más los marcados en la auditoría por muestra (`datos/retirados_no_residenciales.gpkg`); y los no residenciales o sin cierre real de la auditoría dirigida (`datos/retirados_auditoria_dirigida.gpkg`). El campo `cierre_origen` indica, tramo por tramo, de dónde viene cada clasificación o por qué se retiró.

## Límites que conviene conocer antes de usar los datos

1. **Son delitos registrados, no delitos ocurridos.** La denuncia varía por tipo de delito y por zona. Cada registro es una carpeta de investigación, que puede incluir a más de una víctima; las tasas de homicidio cuentan carpetas, no víctimas, y no incluyen feminicidios, que la fuente registra por separado. La fuente advierte que no siempre actualiza periodos pasados cuando un delito se reclasifica (por ejemplo, de lesión dolosa a homicidio), y que su desagregación geográfica oficial es hasta nivel colonia.
2. **Cerca de una tercera parte de los registros está ubicada en un punto genérico de colonia.** En homicidio es el 23%. Esos registros no entran a los modelos por segmento.
3. **El inventario de cierres no es exhaustivo ni está verificado calle por calle.** La mayor parte proviene de la etiqueta de acceso privado de OpenStreetMap. En una auditoría por muestra de 120 conjuntos, entre 70% y 90% de cada grupo de tamaño resultó ser vivienda con acceso restringido (`datos/auditoria_categorias_auditado MRR.csv`). En una auditoría dirigida a los 54 conjuntos con más señales de error, 63% (`datos/auditoria_riesgo_error_AuditadoMRR.csv`); los errores se retiraron.
4. **Los errores que quedan no cambian los resultados.** Una prueba de peor caso, que excluye todos los conjuntos sospechosos sin revisar como si fueran errores, mueve las estimaciones principales dos puntos porcentuales o menos (`resultados/sensibilidad_peor_caso_auditoria.csv`).
5. **Son asociaciones, no efectos causales.** Los fraccionamientos cerrados se construyen donde la violencia ya es menor, y no hay datos del despliegue policial por zona.
6. **El nivel socioeconómico es una estimación por manzana.** En una revisión de muestra, algunas manzanas clasificadas como A/B parecían de un nivel menor.
7. **La población por colonia es aproximada.** Cada manzana se asignó a la colonia del registro delictivo más cercano (hasta 200 m).
8. **Homicidio y lugar del hecho.** El registro ubica el hecho donde se levantó el reporte, que no siempre es donde ocurrió. Esto aplica a todos los delitos: un hecho en la avenida registrado en la caseta cuenta como de adentro, y al revés; no es posible saber qué sesgo domina.
9. **La medida del tamaño de los conjuntos es una decisión del estudio.** Se mide en kilómetros de calle cerrada; con otros umbrales o midiendo en número de segmentos los resultados no cambian (`resultados/sensibilidad_umbral_tamano.csv`).
10. **El inventario depende de cómo se consultó OpenStreetMap.** La consulta exacta y los filtros están en `datos/consulta_overpass_osm.txt`; las vías restringidas que no entraron (sobre todo calles de clase `service`) están en la capa `osm_restringidas_no_incluidas` de `datos/auditoria_tipos_cierre.gpkg`.

## Qué no se incluye, y por qué

- **Datos de movilidad de TomTom** y otros insumos con licencia comercial.
- **La capa original de nivel socioeconómico por manzana.** Solo se incluye el valor asignado a cada segmento.

## Preguntas abiertas

- ¿Cómo se reparte la vigilancia pública entre zonas, y cuánto explica de las diferencias?
- ¿Qué pasa con el valor de la vivienda en los desarrollos de una sola entrada sin seguridad contratada?
- ¿Cuánto cambian los resultados con un inventario de cierres verificado en campo?
- ¿El aumento de robo a persona en las avenidas colindantes es mayor riesgo por peatón o más peatones expuestos?
- ¿Qué parte de la baja del delito registrado desde 2020 es real y qué parte es registro?

## Fuentes

- Delitos georreferenciados: Laboratorio de datos de la Plataforma de Seguridad de Jalisco, Instituto de Información Estadística y Geográfica de Jalisco (IIEG), con información de la Fiscalía del Estado. 16 delitos, enero 2020 – julio 2026, municipios del AMG. https://iieg.gob.mx/plataforma_seguridad/ Los registros se reproducen con la ubicación que trae la fuente.
- Modelo de space syntax del AMG (elaboración propia).
- INEGI: DENUE (noviembre 2024), Censo de Población y Vivienda 2020 y Cuestionario de Entorno Urbano.
- OpenStreetMap (© colaboradores de OpenStreetMap).
- Nivel socioeconómico por manzana, estimación 2022.

## Uso de inteligencia artificial

El código, el inventario de cierres, los modelos, las figuras y los borradores de los textos se elaboraron con asistencia sustancial de Claude (Anthropic), bajo la dirección del autor. El autor definió las preguntas, auditó muestras en imágenes de calle, corrigió el inventario a mano y aprobó los resultados, pero no revisó el código línea por línea. La declaración completa está en el documento técnico. El modelo no figura como autor; la responsabilidad por el contenido es del autor.

## Licencia y cómo citar

- Textos, tablas y resultados: Creative Commons Atribución 4.0 (CC BY 4.0).
- Código: licencia MIT (`LICENSE`). Detalle de licencias de datos en `LICENSE-DATOS.md`.
- Las capas derivadas de OpenStreetMap (clasificación de cierres en `segmentos_amg.csv.gz`, `red_segmentos_amg.gpkg` y `poligonos_manuales.gpkg`) se distribuyen bajo Open Database License (ODbL), como exige OpenStreetMap.
- Los datos de INEGI se usan conforme a sus términos de libre uso, con atribución.
- Los registros de delitos son información pública del Gobierno de Jalisco y se reproducen citando la fuente.

Cita sugerida: Rosado Rivial, M. (2026). *El costo de la barda y el miedo de afuera: delito registrado y conjuntos residenciales cerrados en el Área Metropolitana de Guadalajara, 2020–2026* [conjunto de datos].

## Para reproducir

Los scripts están en R (paquetes: sf, data.table, MASS, sandwich, igraph, ggplot2). Leen insumos intermedios en formato `.rds` que no se incluyen por tamaño o licencia; con `datos/segmentos_amg.csv.gz` se pueden volver a ajustar todos los modelos por tipo de delito sin esos insumos.

Cada script toma su carpeta de trabajo de la variable de entorno `CRIMEN_AMG_DIR` (por omisión, la carpeta actual). Para correrlos desde la raíz del repositorio:

```r
Sys.setenv(CRIMEN_AMG_DIR = getwd())
source("codigo/tablas_paper.R")
```

Ejemplo mínimo con solo los datos publicados (robo a persona por categoría de cierre):

```r
library(data.table); library(MASS)
s <- fread("datos/segmentos_amg.csv.gz")
s[, situacion_modelo := relevel(factor(situacion_modelo), ref = "abierto")]
m <- glm.nb(robo_persona ~ situacion_modelo + log(integracion_r50) + conectividad +
              nse_2022 + log1p(negocios_segmento) +
              log1p(negocios_hexagono) + offset(log(longitud_m)),
            data = s[longitud_m > 0 & integracion_r50 > 0])
round(exp(coef(m)), 2)
```

Este ejemplo es una simplificación para empezar a explorar (sin densidad de población, que falta en unos 228 mil segmentos, ni efecto de municipio ni errores agrupados); las especificaciones exactas del artículo están en `codigo/`.

