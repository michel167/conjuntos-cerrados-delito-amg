**Resumen.** El cierre de calles y la construcción de conjuntos residenciales cerrados es la respuesta residencial más extendida a la inseguridad en el Área Metropolitana de Guadalajara (AMG), pero no se había medido su relación con el delito a escala de calle. Este trabajo cruza cerca de 300 mil delitos georreferenciados (enero de 2020 a julio de 2026) con un modelo de sintaxis espacial de 694,998 segmentos viales, el directorio de unidades económicas, el nivel socioeconómico por manzana y un inventario de calles cerradas construido y auditado para el estudio. Los conjuntos residenciales cerrados (en adelante, conjuntos cerrados) se clasifican por la longitud de calle cerrada en privadas (menos de 0.3 km), cotos medianos (0.3 a 1.5 km) y fraccionamientos cerrados (1.5 km o más). Con modelos binomiales negativos por segmento, que controlan configuración vial, actividad comercial, nivel socioeconómico, densidad y municipio, se estima que dentro de los fraccionamientos cerrados se registra 32% menos delito que en calles comparables sin cierre (IC 95%: −38 a −25) y 83% menos homicidio doloso (−88 a −77). La reducción se concentra en delitos de calle (robo de vehículo −63%, robo a persona −63%) y, junto con la del homicidio, se mantiene en todos los tamaños de conjunto y estratos socioeconómicos. El robo a casa habitación es menor en las privadas (−35%) y en los cotos medianos (−27%) y no difiere en los fraccionamientos cerrados (−5%). Por estrato, solo es menor en el estrato alto; en los estratos bajo y medio, las estimaciones para fraccionamientos cerrados y cotos medianos son positivas (entre +7% y +14%), pero no se distinguen de cero. En las avenidas colindantes el robo a persona es 44% mayor (+19 a +74). Los desarrollos de una sola entrada sin control de acceso muestran menos robo de vehículo, pero no menos delito total ni homicidio. En todos los estratos socioeconómicos la tasa de homicidio en conjuntos cerrados es menor que en calles sin cierre, y la mayor diferencia absoluta corresponde al estrato C-. Los resultados son asociaciones y dependen de un inventario de cierres que no es exhaustivo; una prueba de peor caso sobre los errores de clasificación no los modifica. Se publican los datos, el código y los resultados.

**Palabras clave:** conjuntos residenciales cerrados; fraccionamientos cerrados; delito registrado; homicidio; sintaxis espacial; privatización de la seguridad; morfología urbana; Guadalajara.

**Abstract.** Street closures and gated residential developments are the most widespread residential response to insecurity in the Guadalajara Metropolitan Area, yet their association with crime had not been measured at street level. We link about 300,000 georeferenced crime records (January 2020 – July 2026) to a space syntax model of 694,998 street segments, business census data, block-level socioeconomic status and a purpose-built, audited inventory of closed streets. Gated residential developments (hereafter, gated developments) are classified by length of closed streets as small (privadas, under 0.3 km), mid-sized (cotos medianos, 0.3 to 1.5 km) and large (fraccionamientos cerrados, 1.5 km or more). Segment-level negative binomial models controlling for street configuration, commercial activity, socioeconomic status, density and municipality show 32% less recorded crime inside large gated developments than on comparable open streets (95% CI: −38 to −25) and 83% fewer intentional homicides (−88 to −77). The reduction is concentrated in street crime (vehicle theft −63%, robbery of persons −63%) and, together with homicide, holds across development sizes and socioeconomic strata. Residential burglary is lower in small (−35%) and mid-sized gated developments (−27%) and does not differ in large ones (−5%). By stratum, it is lower only in the upper stratum; in the lower and middle strata, the estimates for large and mid-sized gated developments are positive (between +7% and +14%) but indistinguishable from zero. On the avenues bordering large gated developments, robbery of persons is 44% higher (+19 to +74). Single-entrance developments without access control show less vehicle theft but no reduction in total crime or homicide. Across all socioeconomic strata, homicide rates in gated developments are lower than on open streets, with the largest absolute difference in the lower-middle stratum. Results are associations and depend on an inventory of closures that is not exhaustive; a worst-case test of classification errors does not change them. Data, code and results are openly available.

# Introducción

El cierre de calles con casetas, plumas y rejas, y la construcción de conjuntos residenciales cerrados, rodeados por una barda, es la respuesta residencial más extendida a la inseguridad en el AMG. En Zapopan, alrededor de una quinta parte de la superficie urbanizada es de acceso privado (Pfannenstein, Anacleto y Sevilla, 2018). La investigación local ha documentado cómo esta forma de urbanización segrega y fragmenta la ciudad (Cabrales y Canosa), pero no su relación con el delito a escala de calle.

Este trabajo plantea cuatro preguntas: (1) si dentro de los conjuntos cerrados se registra menos delito que en calles comparables sin cierre, y en qué tipos de delito; (2) si el delito se desplaza a su entorno inmediato; (3) si la morfología de una sola entrada, sin control de acceso, reproduce esa diferencia; y (4) cómo se relaciona el cierre con la desigualdad socioeconómica del homicidio.

# Antecedentes

La evidencia internacional no es concluyente. En Estados Unidos, las viviendas en comunidades cerradas reportan menos robo a casa que las no cerradas (Addington y Rennison, 2015). En Pretoria, Sudáfrica, las comunidades cerradas y su entorno registran más robo a casa, no menos (Breetzke, Landman y Cohn, 2014). En China, un control de acceso más estricto se asocia con menos robo (Wang et al., 2021). El contexto institucional y el tipo de control parecen determinantes.

Para Guadalajara, Reyna Sevilla et al. (2020) georreferenciaron los homicidios de 2013 y 2018 y encontraron una fuerte concentración espacial: una sexta parte de las colonias en 2013 y una cuarta parte en 2018 concentraban los casos, con una tasa en la colonia más afectada 55 veces mayor que en la menos afectada. No se identificaron estudios previos que relacionen el cierre de calles con el delito registrado en el AMG.

# Datos

**Delito registrado.** Laboratorio de datos de la Plataforma de Seguridad de Jalisco (IIEG), con información de la Fiscalía del Estado: 16 delitos, de enero de 2020 a julio de 2026, con fecha, colonia y coordenadas. Se usaron 300,380 registros con ubicación. Cada registro es una carpeta de investigación, que puede incluir a más de una víctima. La fuente indica que su desagregación geográfica es hasta nivel colonia y que no siempre actualiza periodos pasados cuando un delito se reclasifica. El 36% de los registros (23% en homicidio) comparte coordenada con diez o más registros, lo que corresponde a un punto genérico de colonia.

**Red vial.** Modelo de sintaxis espacial (*space syntax*) del AMG, de elaboración propia, con 694,998 segmentos. De él se toman la conectividad (número de segmentos conectados), la integración y la elección (*choice*) a radio de 50 pasos topológicos, y la longitud. El mapa siguiente muestra la integración por segmento; las calles de los fraccionamientos cerrados y los cotos medianos aparecen como zonas de baja integración dentro de la red.

![Integración de la red vial del AMG (sintaxis espacial) y calles dentro de fraccionamientos cerrados y cotos medianos](figuras/fig8_sintaxis_espacial_integracion.png)

**Actividad comercial.** Establecimientos del DENUE (INEGI, noviembre de 2024), asignados al segmento más cercano y agregados por hexágono de unos 0.2 km².

**Nivel socioeconómico y población.** Estimación por manzana del nivel socioeconómico (2022), en escala continua de 2 (D) a 7 (A/B), y población del Censo 2020.

**Terminología.** En este estudio, un *conjunto residencial cerrado* (en adelante, *conjunto cerrado*) es un grupo de calles residenciales conectadas entre sí cuyo acceso desde la vía pública está restringido por caseta, pluma, portón o reja. Los conjuntos cerrados se dividen en tres categorías: privada, coto mediano y fraccionamiento cerrado. "Coto" y "privada" son términos de uso común en Guadalajara, no figuras jurídicas. La legislación de Jalisco distingue entre el conjunto habitacional, con vías públicas en su interior (Código Urbano para el Estado de Jalisco, art. 5, fr. XXVI), y el régimen de propiedad en condominio, cuyas vialidades son áreas comunes de propiedad privada (art. 5, fr. XXIV; Reglamento de Urbanización de Zapopan, art. 94). El reglamento de Zapopan define la vialidad privada como la calle de uso restringido y propiedad privada, frente a la vialidad pública, de libre tránsito (art. 4, fr. LXVI y LXVII). Un fraccionamiento con calles públicas también puede restringir el acceso mediante una concesión a la asociación de vecinos (Código Urbano, art. 305, fr. III). Las tres categorías del estudio son morfológicas y se definen por la longitud de calle cerrada (los umbrales se describen en el inventario), sin distinguir el régimen jurídico: **privada**, una o pocas calles cerradas, por lo general sin salida, con pluma o portón; **coto mediano**, un conjunto cerrado de varias calles, por lo general con caseta de acceso; y **fraccionamiento cerrado**, un desarrollo de mayor extensión con uno o varios accesos controlados. Las categorías incluyen tanto condominios como fraccionamientos de calles públicas con acceso restringido.

**Inventario de cierres.** No existe un registro público de calles ni de conjuntos cerrados. Se construyó uno a partir de: (a) calles residenciales con acceso privado en OpenStreetMap (la consulta y los filtros exactos están en el Anexo); (b) frentes de manzana con restricción de paso del Cuestionario de Entorno Urbano del Censo 2020, conservados solo cuando OpenStreetMap o una revisión visual confirman el cierre; (c) conjuntos de calles que quedan desconectados de la red al retirar los accesos con caseta o pluma; y (d) correcciones manuales con verificación en imágenes de calle: 57 polígonos que agregan o retiran calles y el resultado de auditar 150 conjuntos candidatos. Las calles cerradas se agrupan en conjuntos conectados, y los conjuntos que se conectan a una misma calle local abierta de 200 m o menos (privadas contiguas) se unen en uno solo. Cada conjunto se clasifica por los kilómetros de calle cerrada que suma: **privada** (menos de 0.3 km), **coto mediano** (0.3 a 1.5 km) y **fraccionamiento cerrado** (1.5 km o más). Los umbrales son convencionales; la Tabla 13 muestra que los resultados no cambian con otros umbrales ni al medir el tamaño en número de segmentos.

Del inventario se retiraron tres tipos de falsos positivos: (1) brechas y caminos rurales que OpenStreetMap etiqueta como de acceso privado, definidos como tramos a más de 100 m de cualquier manzana habitada que además son lineales (menos de dos cruces por kilómetro), 75 km; (2) conjuntos no residenciales: los que no tienen población censal en las manzanas colindantes y tienen dos o más establecimientos industriales, de mayoreo o bodega, o uno no residencial de 51 o más empleados según el DENUE, más los identificados en las auditorías; y (3) vivienda sin cierre real (portones siempre abiertos, desarrollos en urbanización). El inventario final suma 1,250 km de fraccionamientos cerrados, 616 de cotos medianos y 123 de privadas.

**Verificación del inventario.** Se hicieron dos auditorías en imágenes de calle. La primera revisó una muestra de 120 conjuntos repartida en cinco grupos de tamaño, de las privadas más pequeñas a los fraccionamientos cerrados más grandes. La proporción que resultó ser vivienda con acceso restringido fue de 80%, 80%, 70%, 88% y 90%, respectivamente; los errores fueron sobre todo naves industriales, terrenos agrícolas y estacionamientos. El tipo de control cambia con el tamaño: en las privadas predominan la pluma o el portón sin guardia; en cotos medianos y fraccionamientos cerrados, la caseta con vigilante. La segunda auditoría fue dirigida: se calculó para cada conjunto un puntaje de señales de error (sin población colindante, establecimientos industriales, baja población por kilómetro y en su entorno, distancia al centro mayor a 15 km y fuente única en OpenStreetMap) y se revisaron los 54 conjuntos de mayor puntaje. El 63% resultó correcto; los 14 no residenciales y los 6 sin cierre real se retiraron del inventario. Como prueba de peor caso, se reestimaron los modelos retirando además los 229 conjuntos de puntaje alto que no se revisaron, como si todos fueran errores (87 km de coto mediano). Las estimaciones principales cambiaron dos puntos porcentuales o menos (robo a casa en cotos medianos: −27% con el inventario corregido y −29% en el peor caso; robo a persona: −66% en ambos), y los resultados por estrato no cambiaron de signo ni de significancia.

# Método

Cada delito se asignó al segmento más cercano. La variable dependiente es el número de delitos por segmento, excluyendo los registros en puntos genéricos. Se ajustaron modelos binomiales negativos:

log E(y) = log(longitud / 100 m) + β·X + γ·municipio + θ·situación

donde X contiene integración, elección, conectividad, nivel socioeconómico, densidad de población del hexágono y número de negocios en el segmento y en el hexágono, todas estandarizadas. *Situación* es la categoría de cierre del segmento; para los segmentos sin cierre distingue además la distancia al fraccionamiento cerrado más cercano (menos de 100 m, de 100 a 300 m, más de 300 m) y las vialidades principales a 150 m o menos de uno (avenidas colindantes). La categoría de referencia son los segmentos sin cierre a más de 300 m. Los errores estándar se agrupan por hexágono. Los coeficientes se reportan como cambio porcentual de la tasa, 100·(RR − 1), con intervalo de confianza de 95%.

La muestra son los 467,364 segmentos con todas las covariables, con 185,073 delitos (5,255 homicidios dolosos). Se ajustó un modelo para el total y uno por tipo de delito. En el robo a negocio la exposición es el número de establecimientos del segmento y no su longitud, porque dentro de los conjuntos cerrados casi no hay comercio y los robos a negocio que se les asignan provienen sobre todo del frente exterior: el 56% de los 319 está a 50 m o menos de una calle abierta. La violencia familiar se usa como referencia: no hay razón para que una barda modifique lo que ocurre dentro de una vivienda, de modo que su diferencia entre calles cerradas y abiertas indica diferencias de población o de denuncia no capturadas por los controles.

Las tasas de homicidio por habitante se calcularon con la población de las manzanas asociadas a cada segmento, se anualizaron (6.58 años) y se escalaron por 1.33 para compensar los homicidios en puntos genéricos, bajo el supuesto de que se distribuyen como los demás. Los intervalos son de Poisson exactos.

Para la morfología de una sola entrada se identificaron los desarrollos residenciales que se conectan con la red por un único punto y, entre ellos, los que una revisión visual confirmó sin control de acceso (2,982 segmentos, 84 km).

**Tabla 1. Segmentos de la muestra por categoría de cierre**

| Categoría | Segmentos | Kilómetros | Delitos por km | NSE medio |
|----------------|----------------|----------------|----------------|----------------|
| Sin cierre, a más de 300 m de un fraccionamiento cerrado | 338,124 | 12,905 | 12.7 | 3.71 |
| Sin cierre, a 100–300 m | 36,724 | 1,193 | 8.4 | 4.40 |
| Sin cierre, a menos de 100 m | 14,350 | 407 | 6.5 | 4.90 |
| Avenida colindante | 6,478 | 208 | 9.6 | 5.10 |
| Privada (menos de 0.3 km) | 5,687 | 122 | 4.2 | 5.15 |
| Coto mediano (0.3 a 1.5 km) | 23,615 | 580 | 3.8 | 5.29 |
| Fraccionamiento cerrado (1.5 km o más) | 42,386 | 1,087 | 4.0 | 5.38 |

Delitos por km: registros sin punto genérico, 2020–2026. NSE en escala continua (2 = D, 7 = A/B). Los kilómetros son los de la muestra con todas las covariables, por lo que son menores que los del inventario.

# Resultados

## Covariables

**Tabla 2. Covariables de control: razones de tasas por desviación estándar** (IC 95%)

| Variable | Todos los delitos | Homicidio doloso |
|----------------|----------------|----------------|
| Integración (radio 50) | 0.96 (0.93–0.99) | 0.82 (0.77–0.87) |
| Elección (radio 50) | 1.12 (1.11–1.14) | 1.12 (1.10–1.15) |
| Conectividad | 1.55 (1.53–1.58) | 1.31 (1.26–1.35) |
| Nivel socioeconómico | 0.91 (0.89–0.92) | 0.72 (0.69–0.75) |
| Densidad de población (hexágono) | 1.20 (1.17–1.24) | 1.45 (1.37–1.53) |
| Negocios en el segmento | 0.90 (0.89–0.91) | 0.90 (0.88–0.92) |
| Negocios en el hexágono | 1.64 (1.58–1.70) | 1.29 (1.21–1.37) |

Los modelos incluyen además efectos fijos de municipio.

## Dentro de los conjuntos cerrados

Dentro de los fraccionamientos cerrados se registra 32% menos delito que en segmentos comparables sin cierre (Tabla 3). La diferencia se concentra en los delitos que ocurren en la vía pública: robo de vehículo (−63%), robo a persona (−63%) y homicidio doloso (−83%). En los fraccionamientos cerrados, el robo a casa habitación no difiere de forma distinguible (−5%) y la violencia familiar registrada es 11% menor (−20 a −1). Los cotos medianos y las privadas muestran el mismo patrón en los delitos de calle y, además, menos robo a casa (−27% y −35%); pero en ellos también es menor la violencia familiar registrada (−31% y −28%), lo que indica que una parte de su diferencia refleja la composición de la población o la propensión a denunciar, no el cierre.

![Diferencia en delito registrado dentro de fraccionamientos cerrados](figuras/fig4_dentro_fracc_cerrado.png)

**Tabla 3. Diferencia en delito registrado frente a calles sin cierre comparables** (intervalo de confianza de 95% entre paréntesis)

| Delito | Fraccionamiento cerrado | Coto mediano | Privada | Avenida colindante |
|----------------|----------------|----------------|----------------|----------------|
| Todos los delitos | −32% (−38 a −25) | −47% (−53 a −40) | −48% (−57 a −37) | 0% (−13 a +16) |
| Homicidio doloso | −83% (−88 a −77) | −73% (−82 a −60) | −62% (−80 a −27) | −11% (−36 a +24) |
| Robo de vehículo | −63% (−70 a −54) | −72% (−78 a −64) | −54% (−69 a −34) | +21% (−2 a +48) |
| Robo a persona | −63% (−69 a −56) | −66% (−73 a −57) | −56% (−68 a −39) | +44% (+19 a +74) |
| Robo a negocio, por establecimiento | −13% (−45 a +37) | −35% (−65 a +21) | −61% (−88 a +25) | +3% (−27 a +45) |
| Robo a casa habitación | −5% (−16 a +8) | −27% (−40 a −12) | −35% (−54 a −8) | −15% (−35 a +10) |
| Violencia familiar | −11% (−20 a −1) | −31% (−40 a −22) | −28% (−42 a −10) | −17% (−31 a −1) |

Un intervalo que incluye el cero (va de un valor negativo a uno positivo) indica que la diferencia no se distingue estadísticamente de cero. El robo a negocio se mide por establecimiento (véase Método); ninguna de sus diferencias se distingue de cero.

Con todos los registros, incluidos los de puntos genéricos, la diferencia en el delito total es de −28% en fraccionamientos cerrados y −48% en cotos medianos; restringiendo a coordenadas con menos de tres registros, de −21% y −33%.

## El entorno

En los segmentos locales sin cierre próximos a un fraccionamiento cerrado no hay evidencia de desplazamiento: a menos de 100 m el delito total es 11% menor (IC −20 a −1) y el robo a persona 28% menor (−39 a −15). En las avenidas colindantes, en cambio, el robo a persona es 44% mayor (IC +19 a +74). El robo a negocio en esas avenidas es mayor por kilómetro (+136%), pero medido por establecimiento no se distingue de cero (RR 1.03; IC 0.73–1.45).

![Avenidas colindantes a fraccionamientos cerrados](figuras/fig5_avenidas_colindantes.png)

## Una sola entrada sin control de acceso

En los desarrollos de una sola entrada verificados sin control de acceso, el robo de vehículo es 63% menor y el robo a persona 40% menor, pero el delito total no difiere del de los segmentos sin cierre, y la diferencia en homicidio no es distinguible de cero (Tabla 4). Estos desarrollos tienen un nivel socioeconómico similar al de la ciudad abierta (3.78 frente a 3.71), 2.9 negocios por kilómetro frente a 16.7 y una integración media de 239 frente a 799.

**Tabla 4. Una sola entrada sin control de acceso, frente al fraccionamiento cerrado** (diferencia frente a calles sin cierre comparables; intervalo de 95%)

| Delito | Una entrada, sin control de acceso | Fraccionamiento cerrado |
|----------------|----------------|----------------|
| Todos los delitos | 0% (−19 a +24) | −34% (−40 a −27) |
| Homicidio doloso | −28% (−55 a +15) | −84% (−88 a −78) |
| Robo de vehículo | −63% (−78 a −38) | −64% (−72 a −56) |
| Robo a persona | −40% (−60 a −10) | −65% (−70 a −58) |
| Robo a casa habitación | −16% (−45 a +26) | −7% (−18 a +6) |

Estimaciones de un modelo que separa la categoría de una sola entrada; por ello las del fraccionamiento cerrado difieren ligeramente de las de la Tabla 3.

## Homicidio y desigualdad

La tasa de homicidio en calles sin cierre es de 23.2 por cada 100 mil habitantes al año, y dentro de los fraccionamientos cerrados, de 5.0 (Tabla 5). Las tasas del AMG cuentan carpetas de investigación y las de referencia cuentan víctimas, por lo que las primeras están, en todo caso, subestimadas en la comparación.

![Tasa de homicidio en el AMG y referencias de América Latina](figuras/fig1_homicidio_comparado.png)

**Tabla 5. Tasa de homicidio según el tipo de calle** (por cada 100 mil habitantes al año, 2020–2026)

| Calles | Homicidios registrados | Tasa | Intervalo de 95% |
|----------------|----------------|----------------|----------------|
| Fraccionamientos cerrados | 69 | 5.0 | 3.9 a 6.3 |
| Cotos medianos | 62 | 7.1 | 5.4 a 9.0 |
| Privadas | 31 | 7.9 | 5.4 a 11.3 |
| Sin cierre | 3,911 | 23.2 | 22.5 a 23.9 |

Referencias 2024: Buenos Aires 2.5; São Paulo (estado) 6.6; Ciudad de México 8.7; Medellín 11.7; Bogotá 15; Brasil 20.8; México 25.6; Colombia 25.7; Cali 41.5.

![Nivel socioeconómico, homicidio y fraccionamientos cerrados](figuras/fig6_mapa_nse_homicidio_cierres.png)

En todos los estratos de D+ a A/B, la tasa en conjuntos cerrados es menor que en calles sin cierre, entre 40% y 64% (Tabla 6). La mayor diferencia absoluta corresponde al estrato C- (16.6 puntos) y la menor al A/B (4.5).

![Homicidio por nivel socioeconómico, en calles sin cierre y en conjuntos cerrados](figuras/fig3_homicidio_tasas_por_nse.png)

**Tabla 6. Homicidios por cada 100 mil habitantes al año, por nivel socioeconómico**

| Nivel | Calles sin cierre | Conjuntos cerrados | Diferencia |
|----------------|----------------|----------------|----------------|
| D+ | 24.3 | 14.7 | 9.6 |
| C- | 27.1 | 10.5 | 16.6 |
| C | 15.6 | 6.7 | 8.9 |
| C+ | 11.0 | 4.0 | 7.0 |
| A/B | 8.7 | 4.2 | 4.5 |

El estrato D no se incluye: en conjuntos cerrados registra 15 homicidios sobre una población de unos 5,600 habitantes, insuficiente para una tasa estable.

En el modelo de homicidio, una desviación estándar más de nivel socioeconómico se asocia con una RR de 0.66 (IC 0.63–0.69) sin la categoría de cierre y de 0.72 (0.69–0.75) al incluirla: la categoría de cierre absorbe cerca de una quinta parte del gradiente socioeconómico (21% en escala logarítmica). La interacción entre nivel socioeconómico y fraccionamiento cerrado apunta a una diferencia relativa que crece con el estrato, pero no es concluyente (RR 0.81; IC 0.64–1.02). Los segmentos sin cierre próximos a fraccionamientos cerrados también registran menos homicidio (−53% a menos de 100 m; −32% de 100 a 300 m), lo que indica que estos desarrollos se localizan donde la violencia letal ya es menor.

## Tendencia y concentración

Entre 2020 y 2025 el delito registrado con ubicación disminuyó 33% y el homicidio doloso 42% (Tabla 7). Las lesiones dolosas aumentaron 23% y la violencia familiar se mantuvo.

**Tabla 7. Delitos registrados por año, Área Metropolitana de Guadalajara**

| Delito | 2020 | 2021 | 2022 | 2023 | 2024 | 2025 | Cambio 2020–2025 |
|----------------------------------|-----------|-----------|-----------|-----------|-----------|-----------|-----------|
| Todos los delitos registrados | 54,932 | 50,392 | 48,601 | 47,534 | 42,422 | 36,725 | −33% |
| Homicidio doloso | 1,305 | 1,399 | 1,239 | 1,140 | 1,129 | 754 | −42% |
| Robo a persona | 9,884 | 8,017 | 8,725 | 6,805 | 6,015 | 4,526 | −54% |
| Robo de vehículo | 8,617 | 8,764 | 8,000 | 6,730 | 5,627 | 4,479 | −48% |
| Robo a negocio | 9,245 | 6,954 | 4,668 | 3,658 | 3,296 | 2,472 | −73% |
| Robo a casa habitación | 3,419 | 2,452 | 1,962 | 1,672 | 1,346 | 1,234 | −64% |
| Violencia familiar | 8,437 | 8,991 | 9,983 | 12,262 | 10,377 | 8,197 | −3% |
| Lesiones dolosas | 4,643 | 4,936 | 5,233 | 5,376 | 5,214 | 5,711 | +23% |

Según la colonia que consta en cada registro, el 10% de las colonias concentra el 60% de los homicidios, y 125 de 1,837 colonias con algún delito registrado, la mitad. Al estimar tasas por habitante destacan dos zonas: el sur de Tlajomulco y el entorno del Cerro del Cuatro (Tabla 8). Juntas reúnen menos del 6% de la población y el 15% de los homicidios.

**Tabla 8. Colonias de las dos zonas de mayor incidencia** (homicidios 2020–2026; población y tasa aproximadas)

| Colonia | Municipio | Población aproximada | Homicidios | Tasa por 100 mil al año |
|----------------------------|----------------|----------------|----------------|----------------|
| Villa Fontana Aqua | Tlajomulco | 15,600 | 119 | 116 |
| Lomas del Mirador | Tlajomulco | 18,500 | 123 | 101 |
| Santa Cruz del Valle | Tlajomulco | 13,900 | 59 | 65 |
| Chulavista E1 | Tlajomulco | 38,100 | 139 | 55 |
| Valle De Tejeda | Tlajomulco | 8,000 | 25 | 48 |
| Hacienda Santa Fe | Tlajomulco | 45,600 | 109 | 36 |
| Cerro del Cuatro | Tlaquepaque | 8,700 | 56 | 98 |
| Guayabitos | Tlaquepaque | 9,600 | 57 | 90 |
| Francisco I. Madero 2a Sección | Tlaquepaque | 7,700 | 45 | 89 |
| Francisco I. Madero | Tlaquepaque | 6,400 | 36 | 86 |
| Miravalle | Guadalajara | 17,700 | 72 | 62 |
| Lomas del Cuatro | Tlaquepaque | 10,900 | 41 | 57 |
| Arroyo las Flores | Tlaquepaque | 7,000 | 26 | 56 |
| Buenos Aires | Tlaquepaque | 12,200 | 45 | 56 |
| Nueva Santa María | Tlaquepaque | 19,500 | 66 | 52 |

## Heterogeneidad por tamaño y estrato

Los promedios anteriores ocultan diferencias relevantes. Se reestimaron los modelos separando los conjuntos cerrados en cinco tamaños (Tabla 9) y, para los fraccionamientos cerrados, los cotos medianos y las avenidas colindantes, por estrato socioeconómico de la zona (Tablas 10 a 12).

**Tabla 9. Diferencia según el tamaño del conjunto cerrado** (frente a segmentos sin cierre comparables; IC 95%)

| Tamaño del conjunto | Km | Robo a casa habitación | Robo de vehículo | Robo a persona | Violencia familiar |
|----------------|----------------|----------------|----------------|----------------|----------------|
| Privada de menos de 100 m | 32 | −68% (−88 a −15) | −56% (−73 a −28) | −46% (−68 a −8) | −47% (−67 a −15) |
| Privada de 100 a 300 m | 90 | −25% (−49 a +8) | −54% (−71 a −26) | −59% (−73 a −39) | −21% (−38 a +1) |
| Coto mediano, 0.3 a 1.5 km | 580 | −27% (−39 a −12) | −72% (−78 a −64) | −66% (−73 a −57) | −31% (−40 a −22) |
| Fraccionamiento cerrado de 1.5 a 6 km | 551 | −10% (−24 a +7) | −61% (−71 a −49) | −64% (−70 a −56) | −5% (−17 a +8) |
| Fraccionamiento cerrado de 6 km o más | 536 | +1% (−15 a +20) | −66% (−75 a −54) | −62% (−71 a −50) | −19% (−30 a −6) |

La reducción del robo de vehículo y del robo a persona aparece en todos los tamaños, con magnitudes parecidas, y el patrón se mantiene con otras unidades y umbrales de tamaño (Tabla 13). El robo a casa habitación es menor en las privadas y los cotos medianos, y no difiere en los fraccionamientos cerrados; pero en esos mismos conjuntos pequeños y medianos también es menor la violencia familiar registrada, de modo que no puede atribuirse su menor robo a casa solo al cierre.

![Robo a casa habitación y robo de vehículo según el tamaño del conjunto cerrado](figuras/fig9_casa_por_tamano.png)

**Tabla 10. Fraccionamientos cerrados (1.5 km o más): diferencia por estrato** (IC 95%)

| Delito | Toda la metrópoli | D y D+ | C- y C | C+ y A/B |
|----------------|----------------|----------------|----------------|----------------|
| Todos los delitos | −32% (−38 a −25) | −21% (−34 a −7) | −20% (−32 a −7) | −40% (−48 a −31) |
| Homicidio doloso | −83% (−88 a −77) | −81% (−89 a −66) | −70% (−80 a −53) | −89% (−94 a −81) |
| Robo de vehículo | −63% (−70 a −54) | −54% (−70 a −30) | −38% (−58 a −10) | −75% (−81 a −69) |
| Robo a persona | −63% (−69 a −56) | −55% (−69 a −34) | −61% (−72 a −45) | −69% (−76 a −61) |
| Robo a casa habitación | −5% (−16 a +8) | +13% (−9 a +42) | +7% (−16 a +37) | −25% (−38 a −8) |
| Violencia familiar | −11% (−20 a −1) | 0% (−17 a +22) | −6% (−21 a +13) | −14% (−26 a −0) |

![Diferencias dentro de fraccionamientos cerrados, por estrato socioeconómico](figuras/fig4_dentro_por_estrato.png)

**Tabla 11. Cotos medianos (0.3 a 1.5 km): diferencia por estrato** (IC 95%)

| Delito | Toda la metrópoli | D y D+ | C- y C | C+ y A/B |
|----------------|----------------|----------------|----------------|----------------|
| Todos los delitos | −47% (−53 a −40) | −34% (−46 a −18) | −36% (−49 a −19) | −56% (−63 a −48) |
| Homicidio doloso | −73% (−82 a −60) | −72% (−86 a −43) | −54% (−75 a −17) | −81% (−90 a −62) |
| Robo de vehículo | −72% (−78 a −64) | −40% (−61 a −7) | −67% (−80 a −45) | −83% (−88 a −76) |
| Robo a persona | −66% (−73 a −57) | −63% (−76 a −42) | −67% (−79 a −49) | −68% (−77 a −57) |
| Robo a casa habitación | −27% (−40 a −12) | +14% (−20 a +62) | 0% (−31 a +43) | −50% (−61 a −34) |
| Violencia familiar | −31% (−40 a −22) | −17% (−34 a +6) | −17% (−33 a +3) | −42% (−51 a −30) |

Tres resultados se mantienen en todos los cortes de las Tablas 10 y 11: dentro de los fraccionamientos cerrados y de los cotos medianos hay menos homicidio, menos robo a persona y menos robo de vehículo, con intervalos que excluyen el cero en los tres estratos. El delito total también es menor en todos los estratos, con mayor magnitud en el estrato alto. El robo a casa habitación, en cambio, solo es menor en el estrato alto: en los cotos medianos es 50% menor en C+ y A/B, y no se distingue de cero en C- y C (0%) ni en D y D+ (+14%); en los fraccionamientos cerrados es 25% menor en el estrato alto, y no se distingue de cero en C- y C (+7%) ni en D y D+ (+13%). En los estratos bajo y medio, las estimaciones para fraccionamientos cerrados y cotos medianos tienen signo positivo, aunque con pocos casos (entre 52 y 94 robos a casa por celda) y con intervalos que incluyen el cero. Las privadas siguen el mismo patrón: el robo a casa es 54% menor en el estrato alto (−74 a −17) y no se distingue de cero en los estratos medio (−23%) y bajo (−2%).

La violencia familiar registrada es menor justamente donde el robo a casa es menor: −42% en los cotos medianos y −14% en los fraccionamientos cerrados del estrato alto. Dado que no hay razón para que el cierre modifique este delito, la diferencia indica que en esos subgrupos una parte de lo observado refleja la composición de la población o su propensión a denunciar. En los estratos medio y bajo, donde la violencia familiar no se distingue de cero, las estimaciones son las más interpretables como asociadas al cierre; en ellas el cierre se asocia con menos delito en la calle y no con menos robo a la vivienda.

**Tabla 12. Avenidas colindantes: diferencia por estrato** (IC 95%)

| Delito | Toda la metrópoli | D y D+ | C- y C | C+ y A/B |
|----------------|----------------|----------------|----------------|----------------|
| Todos los delitos | 0% (−13 a +16) | −4% (−24 a +20) | +23% (−4 a +57) | −5% (−23 a +18) |
| Homicidio doloso | −11% (−36 a +24) | −6% (−46 a +65) | −29% (−62 a +33) | +10% (−33 a +80) |
| Robo de vehículo | +21% (−2 a +48) | +57% (+8 a +128) | +68% (+18 a +140) | −9% (−31 a +21) |
| Robo a persona | +44% (+19 a +74) | +54% (+8 a +118) | +82% (+36 a +143) | +20% (−9 a +56) |
| Robo a casa habitación | −15% (−35 a +10) | 0% (−37 a +59) | +4% (−34 a +65) | −32% (−53 a −3) |
| Violencia familiar | −17% (−31 a −1) | −46% (−62 a −22) | +3% (−24 a +39) | −8% (−28 a +16) |

![Avenidas colindantes, por estrato socioeconómico](figuras/fig5_avenidas_por_estrato.png)

En las avenidas colindantes, el mayor robo a persona es significativo en los estratos bajo (+54%) y medio (+82%); en el estrato alto (+20%) no se distingue de cero. El robo de vehículo, que en promedio no difiere de forma clara (+21%), es mayor en los estratos bajo (+57%) y medio (+68%) y no difiere en el estrato alto (−9%). La diferencia en el borde se concentra, por lo tanto, en los estratos bajo y medio.

**Tabla 13. Sensibilidad a la medida y a los umbrales de tamaño** (diferencia frente a calles sin cierre comparables; IC 95%)

| Medida y umbrales | Tamaño | Km | Robo a casa habitación | Robo a persona | Violencia familiar |
|----------------|----------------|----------------|----------------|----------------|----------------|
| Kilómetros, 0.3 y 1.5 (estudio) | Chico | 122 | −35% (−54 a −8) | −56% (−68 a −39) | −28% (−42 a −10) |
|  | Mediano | 580 | −27% (−40 a −12) | −66% (−73 a −57) | −31% (−40 a −22) |
|  | Grande | 1,087 | −5% (−16 a +8) | −63% (−69 a −56) | −11% (−20 a −1) |
| Segmentos, 10 y 50 | Chico | 100 | −29% (−52 a +4) | −56% (−69 a −37) | −16% (−35 a +7) |
|  | Mediano | 566 | −23% (−35 a −7) | −67% (−73 a −59) | −30% (−38 a −20) |
|  | Grande | 1,123 | −9% (−20 a +4) | −62% (−68 a −55) | −14% (−23 a −5) |
| Kilómetros, 0.2 y 1.0 | Chico | 78 | −36% (−60 a −0) | −55% (−70 a −33) | −38% (−54 a −18) |
|  | Mediano | 422 | −31% (−45 a −13) | −69% (−75 a −60) | −33% (−42 a −24) |
|  | Grande | 1,289 | −7% (−18 a +5) | −62% (−68 a −55) | −13% (−21 a −4) |
| Kilómetros, 0.5 y 3.0 | Chico | 223 | −34% (−50 a −12) | −60% (−70 a −47) | −28% (−39 a −15) |
|  | Mediano | 805 | −20% (−32 a −7) | −67% (−73 a −60) | −23% (−31 a −13) |
|  | Grande | 760 | −1% (−15 a +15) | −60% (−68 a −51) | −13% (−23 a −1) |

Con las cuatro especificaciones el patrón es el mismo: el robo a persona es entre 55% y 69% menor en todos los tamaños; el robo a casa es entre 20% y 36% menor en los conjuntos chicos y medianos y no se distingue de cero en los grandes (entre −1% y −9%); y la violencia familiar registrada es más baja en los conjuntos chicos y medianos (entre −16% y −38%) que en los grandes (entre −11% y −14%), lo que indica que esa diferencia por tamaño refleja en parte la composición de la población.

**Densidad de población.** La densidad neta de las manzanas de los conjuntos cerrados es menor (95 habitantes por hectárea en fraccionamientos cerrados y 99 en cotos medianos, frente a 115 en calles sin cierre), pero alrededor de sus calles no lo es: en las 9 ha que rodean cada segmento, según la población del Censo 2020 en una retícula de 100 m, hay 58 habitantes por hectárea en fraccionamientos cerrados, 67 en cotos medianos y 87 en privadas, frente a 66 en calles sin cierre. Se reestimaron los modelos agregando esa densidad local como control y, alternativamente, midiendo el delito por habitante en lugar de por kilómetro (Tabla 14).

**Tabla 14. Sensibilidad a la densidad de población** (diferencia frente a calles sin cierre comparables; IC 95%)

| Delito | Categoría | Por km (modelo principal) | Por km, con densidad local | Por habitante |
|----------------|----------------|----------------|----------------|----------------|
| Todos los delitos | Fraccionamiento cerrado | −32% (−38 a −25) | −32% (−38 a −25) | −48% (−53 a −43) |
|  | Coto mediano | −47% (−53 a −40) | −48% (−54 a −41) | −58% (−63 a −53) |
|  | Privada | −48% (−57 a −37) | −52% (−60 a −41) | −62% (−69 a −53) |
| Homicidio doloso | Fraccionamiento cerrado | −83% (−88 a −77) | −83% (−88 a −78) | −86% (−91 a −77) |
|  | Coto mediano | −73% (−82 a −60) | −73% (−82 a −60) | −79% (−89 a −61) |
|  | Privada | −62% (−80 a −27) | −64% (−81 a −31) | −71% (−86 a −38) |
| Robo de vehículo | Fraccionamiento cerrado | −63% (−70 a −54) | −64% (−71 a −55) | −64% (−76 a −46) |
|  | Coto mediano | −72% (−78 a −64) | −73% (−79 a −65) | −69% (−81 a −50) |
|  | Privada | −54% (−69 a −34) | −58% (−71 a −39) | −77% (−85 a −65) |
| Robo a persona | Fraccionamiento cerrado | −63% (−69 a −56) | −63% (−69 a −57) | −57% (−69 a −41) |
|  | Coto mediano | −66% (−73 a −57) | −67% (−73 a −58) | −48% (−71 a −9) |
|  | Privada | −56% (−68 a −39) | −58% (−69 a −41) | −63% (−82 a −23) |
| Robo a casa habitación | Fraccionamiento cerrado | −5% (−16 a +8) | −7% (−18 a +6) | −33% (−42 a −22) |
|  | Coto mediano | −27% (−40 a −12) | −28% (−40 a −13) | −42% (−53 a −29) |
|  | Privada | −35% (−54 a −8) | −40% (−57 a −14) | −55% (−68 a −36) |

Con el control de densidad local las estimaciones prácticamente no cambian. Medido por habitante, el delito total, el homicidio y el robo a casa habitación muestran diferencias mayores; en ese caso el robo a casa también es menor en los fraccionamientos cerrados (−33%), aunque por kilómetro no lo es. El robo a persona por habitante es menor en las tres categorías (entre −48% y −63%), con intervalos más amplios que por kilómetro. La menor criminalidad registrada en los conjuntos cerrados no se explica por una menor densidad de población.

Estos cortes suman decenas de modelos sobre subgrupos que se traslapan; deben leerse como patrones, no como contrastes independientes, y algunas celdas descansan en pocos casos.

# Discusión

Los resultados son consistentes con un mecanismo de control de acceso que actúa sobre la vía pública: al suprimir el tránsito de paso y la presencia de extraños, el cierre reduce los delitos que ocurren en la calle, en todos los tamaños de conjunto y estratos. La protección de la vivienda es distinta: aparece en privadas y cotos medianos y, por estrato, solo en el estrato alto; en los estratos medio y bajo las estimaciones son positivas en fraccionamientos cerrados y cotos medianos, pero no se distinguen de cero. Que la violencia familiar sea también menor donde el robo a casa es menor sugiere que esa diferencia depende más de quién vive en el conjunto que de la barda. Otra posible fuente de diferencia es la calidad de la seguridad privada, que el estudio no observa (limitación 9). La comparación con los desarrollos de una sola entrada sugiere que la morfología explica la reducción del robo de vehículo, pero no la del delito total ni la del homicidio, que aparecen asociadas al control efectivo del acceso.

El aumento del robo a persona en las avenidas colindantes, y del robo de vehículo en las de estratos bajo y medio, admite dos lecturas que los datos no permiten separar. La primera es el desplazamiento: quien ya no puede actuar dentro del conjunto busca a sus víctimas en el borde. La segunda es la concentración de la exposición: un conjunto con cientos de viviendas y pocas salidas reúne a sus habitantes en unos cuantos puntos de la avenida, junto a las paradas de transporte, de modo que hay más víctimas potenciales por kilómetro aunque el riesgo de cada persona no cambie. Los frentes continuos sin puertas ni ventanas, con poca vigilancia natural, son compatibles con ambas. Sin aforos peatonales no es posible distinguirlas.

La menor tasa de homicidio en conjuntos cerrados se observa en todos los estratos, y en términos absolutos es mayor en los estratos medios bajos, donde la violencia letal es más alta. El cierre no es, por lo tanto, un beneficio exclusivo de los estratos altos. Sin embargo, el cierre absorbe solo una quinta parte del gradiente socioeconómico del homicidio, y su localización en zonas de menor violencia impide leer estas diferencias como efectos causales.

Como política urbana, la generalización del cierre tiene límites evidentes: no es extensible a toda la población, traslada costos al espacio público colindante y condiciona la seguridad a la capacidad de pago. La disminución del delito registrado desde 2020 y la concentración del homicidio en un número reducido de colonias sugieren una alternativa: focalizar la intervención pública en las zonas de mayor incidencia, regular el frente de los desarrollos hacia la vía pública y tratar las avenidas perimetrales como espacio prioritario. Para los desarrollos de una sola entrada, los resultados sugieren distinguir entre la forma urbana y la provisión efectiva de seguridad al autorizarlos y comercializarlos.

# Limitaciones

1. **Delito registrado.** Los datos reflejan la denuncia y el registro, que varían por tipo de delito y por zona. Las cifras de homicidio cuentan carpetas, no víctimas, no incluyen feminicidios (que la fuente registra aparte) ni personas desaparecidas, y la fuente no siempre actualiza periodos pasados.
2. **Precisión geográfica.** Una tercera parte de los registros está en puntos genéricos y se excluye de los modelos; la fuente declara una desagregación hasta nivel colonia. En una revisión visual de 40 registros con ubicación propia, todos correspondían a un lugar plausible. Además, la ubicación es la del registro, que no siempre es el lugar del hecho. Si un robo ocurrido en la avenida se registra en el domicilio o en la caseta, se cuenta dentro del conjunto, y las reducciones estimadas para los delitos de calle serían conservadoras; si un hecho ocurrido dentro se registra en el acceso o en la avenida, se cuenta fuera, y tanto la reducción dentro como el exceso en las avenidas colindantes estarían sobreestimados. Los datos no permiten saber cuál de los dos sesgos domina, y ambos son más probables en los segmentos cercanos a los accesos.
3. **Inventario de cierres.** No es exhaustivo ni está verificado segmento por segmento. La mayor parte proviene de la etiqueta de acceso privado de OpenStreetMap. En la auditoría por muestra, entre 70% y 90% de los conjuntos de cada tamaño eran vivienda con acceso restringido; en la auditoría dirigida a los casos más sospechosos, 63%. La prueba de peor caso indica que los errores restantes no modifican los resultados, pero no descarta conjuntos cerrados que faltan en el inventario; las vías restringidas de OpenStreetMap que no entraron se publican para su revisión (Anexo). Los umbrales de tamaño son convencionales, pero los resultados no cambian con otros umbrales ni midiendo el tamaño en segmentos (Tabla 13), ni al controlar la densidad de población o medir el delito por habitante (Tabla 14).
4. **Causalidad.** Son asociaciones transversales. Los fraccionamientos cerrados se localizan en zonas de menor violencia, y no hay datos del despliegue policial por zona.
5. **Nivel socioeconómico.** Es una estimación por manzana; en una revisión visual de muestra, 3 de 10 manzanas clasificadas como A/B parecían de un nivel menor.
6. **Tasas por habitante.** Dependen de la asignación de población a segmentos y, por colonia, de una aproximación que asigna cada manzana a la colonia del registro delictivo más cercano. Las tasas de zonas con pocos casos deben leerse como orden de magnitud.
7. **Subgrupos y confusión residual.** Los cortes por tamaño y estrato multiplican las comparaciones y reducen los casos por celda. La menor violencia familiar registrada en privadas, cotos medianos y en los conjuntos del estrato alto indica diferencias de población o de denuncia que los controles no capturan.
8. **Una sola entrada.** La muestra verificada es pequeña (84 km) y procede de desarrollos que tenían algún indicio de cierre.
9. **Heterogeneidad de la vigilancia privada.** El estudio trata cada categoría de cierre como una condición homogénea de acceso. No se cuenta con información sobre la empresa o el personal de seguridad (rotación, turnos, capacitación), sobre los sistemas complementarios ni sobre el presupuesto que cada conjunto asigna a la vigilancia, factores que pueden variar sustancialmente con el nivel socioeconómico de los residentes y confundirse con él.

# Conclusiones

En el AMG, vivir en un conjunto cerrado se asocia con menos delito registrado en la vía pública y con una tasa de homicidio sustancialmente menor, en todos los tamaños de conjunto y estratos socioeconómicos. El robo a casa habitación es menor en privadas y cotos medianos y no difiere en los fraccionamientos cerrados. Por estrato, solo es menor en el estrato alto; en los estratos bajo y medio, las estimaciones para fraccionamientos cerrados y cotos medianos son positivas, pero no se distinguen de cero. La morfología de una sola entrada, sin control de acceso, reproduce solo una parte de esa diferencia. En las avenidas colindantes el robo a persona es mayor, y en los estratos bajo y medio también el robo de vehículo. La violencia letal está concentrada en un número reducido de colonias y el delito registrado ha disminuido desde 2020.

Quedan abiertas varias preguntas: la distribución de la vigilancia pública entre zonas; el efecto de la morfología de una sola entrada sobre el valor de la vivienda; la separación entre riesgo por persona y exposición en las avenidas colindantes; la sensibilidad de los resultados a un inventario de cierres verificado en campo; y la medición de la intensidad y calidad de la vigilancia privada (por ejemplo, mediante cuotas de mantenimiento o número de guardias por cada 100 viviendas), para separar el efecto de la barda del efecto de la inversión en personal de seguridad.

# Declaración de uso de inteligencia artificial

Este trabajo se realizó con asistencia sustancial de Claude, un modelo de lenguaje de Anthropic (modelo configurado: claude-opus-5-5), operado entre septiembre y octubre de 2026 mediante una conexión directa a la sesión de R del autor.

**Qué hizo el modelo.** Escribió y ejecutó el código en R de todo el procesamiento: la asignación de delitos a segmentos, la construcción del inventario de cierres, el ajuste de los modelos, el cálculo de tasas y la elaboración de tablas y figuras. Propuso las especificaciones estadísticas, los criterios de depuración y el puntaje de señales de error usado en la auditoría dirigida, consultó OpenStreetMap, buscó y resumió la literatura citada y redactó los borradores de este documento, de la documentación de los datos y del artículo de divulgación.

**Qué hizo el autor.** Definió las preguntas y el alcance, aportó los datos y el modelo de sintaxis espacial, dirigió cada etapa y decidió qué análisis conservar o descartar. Verificó en imágenes de calle 150 conjuntos candidatos, los 174 conjuntos de las dos auditorías de clasificación y una muestra de 160 casos (cierres, nivel socioeconómico y ubicación de delitos), dibujó a mano 57 polígonos de corrección y identificó errores de clasificación, entre ellos conjuntos mal clasificados, caminos rurales y zonas industriales o agrícolas confundidas con calles cerradas. Revisó y aprobó el texto final.

**Qué no se hizo.** El autor no programa y no revisó el código línea por línea; la verificación se hizo sobre los resultados, mediante las auditorías descritas y pruebas de consistencia, no sobre la implementación. Las referencias bibliográficas fueron localizadas por el modelo y sus datos de publicación deben cotejarse con las fuentes. Ningún resultado de este documento ha sido revisado por pares.

Conforme a la práctica editorial vigente, el modelo no figura como autor: no puede asumir responsabilidad por el trabajo. La responsabilidad por el contenido, incluidos los errores que pueda contener, es del autor. El código y los datos se publican completos para que terceros puedan verificar lo que el autor no pudo verificar por sí mismo.

# Disponibilidad de datos y código

Los datos por segmento, los registros de delitos con el segmento asignado, el inventario de cierres con sus correcciones manuales y las auditorías, los resultados de los modelos y el código en R acompañan a este documento en el mismo repositorio. El archivo README describe su estructura y DICCIONARIO, cada variable.

# Anexo. Consulta a OpenStreetMap

Las calles con acceso restringido y las barreras se descargaron de OpenStreetMap mediante la API Overpass el 30 de septiembre de 2026, con la siguiente consulta (caja: latitud 20.40 a 20.85, longitud −103.70 a −103.15):

```
[out:json][timeout:300];(way["highway"]["access"~"^(private|no|residents|permit|destination)$"](20.40,-103.70,20.85,-103.15);way["highway"]["motor_vehicle"~"^(private|no)$"](20.40,-103.70,20.85,-103.15);node["barrier"~"^(gate|lift_gate|guard_house|booth|swing_gate|sliding_gate)$"](20.40,-103.70,20.85,-103.15);way["landuse"="residential"]["access"~"^(private|no)$"](20.40,-103.70,20.85,-103.15);way["gated"="yes"](20.40,-103.70,20.85,-103.15););out geom;
```

Filtros posteriores: (1) de las vías restringidas solo entran al inventario las clases `highway` = residential, living_street, unclassified, tertiary y road; se excluyen service, footway, path, track, pedestrian y busway; (2) un segmento de la red se marca cerrado si está a 10 m o menos de una de esas vías y no es vialidad principal (a 12 m o menos de una vía primaria o secundaria de OpenStreetMap, o en el 5% de mayor elección de la red); (3) de las barreras se usan gate, lift_gate y swing_gate a más de 15 m de una vialidad principal (en los datos descargados no aparecen guard_house, booth ni sliding_gate). La consulta no incluyó `access=customers` ni `access=delivery`, ni barreras de tipo chain, bollard o fence. Las 2,031 vías de clase service con acceso restringido que quedaron fuera del inventario se publican, junto con las demás vías restringidas no incluidas, en una capa de auditoría para evaluar posibles omisiones.

# Referencias

Addington, L. A. y Rennison, C. M. (2015). Keeping the Barbarians Outside the Gate? Comparing Burglary Victimization in Gated and Non-Gated Communities. *Justice Quarterly*, 32(1).

Breetzke, G. D., Landman, K. y Cohn, E. G. (2014). Is it safer behind the gates? Crime and gated communities in South Africa. *Journal of Housing and the Built Environment*, 29.

Cabrales Barajas, L. F. y Canosa Zamora, E. Segregación residencial y fragmentación urbana: los fraccionamientos cerrados en Guadalajara. *Espiral*. https://www.espiral.cucsh.udg.mx/index.php/EEES/article/view/1191

Pfannenstein, B., Anacleto Herrera, E. E. y Sevilla Villalobos, S. (2018). Zapopan y la urbanización cerrada. *Limaq*. https://revistas.ulima.edu.pe/index.php/Limaq/article/view/2635

Reyna Sevilla, A., González Pérez, G. J., Vega López, M. G., Ramos Herrera, I. M. y González Castañeda, M. E. (2020). Magnitud, distribución y tendencia espacial de homicidios registrados en el Área Metropolitana de Guadalajara: análisis comparativo entre 2013 y 2018. *Investigaciones Geográficas*, 103. https://doi.org/10.14350/rig.60060

Wang, F. et al. (2021). Burglaries and entry controls in gated communities. *Urban Studies*. https://journals.sagepub.com/doi/10.1177/0042098020972636

**Fuentes de datos**

Instituto de Información Estadística y Geográfica de Jalisco (IIEG). Plataforma de Seguridad de Jalisco, Laboratorio de datos, con información de la Fiscalía del Estado. https://iieg.gob.mx/plataforma_seguridad/

INEGI. Directorio Estadístico Nacional de Unidades Económicas (DENUE), noviembre de 2024.

INEGI. Censo de Población y Vivienda 2020 y Cuestionario de Entorno Urbano.

OpenStreetMap, © colaboradores de OpenStreetMap. https://www.openstreetmap.org

**Tasas de homicidio de referencia (2024)**

Buenos Aires: Mapa del Delito, Gobierno de la Ciudad de Buenos Aires. São Paulo y Brasil: Atlas da Violência, IPEA y Fórum Brasileiro de Segurança Pública. Ciudad de México: SESNSP. Medellín: SISC. Bogotá: Bogotá Cómo Vamos. Cali: Policía Metropolitana de Cali. Colombia: Observatorio de Seguridad y Convivencia, DNP. México: INEGI, Defunciones por homicidio 2024.
