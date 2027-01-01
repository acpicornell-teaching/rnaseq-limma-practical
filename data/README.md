# Los datos de la práctica

En este repositorio no hay datos de pacientes. `scripts/00_get_data.R` los descarga de su fuente pública oficial.

## Expresión y datos clínicos: BrighTNess (se descargan)

- **Fuente:** NCBI Gene Expression Omnibus, código [GSE164458](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE164458), público desde el 8 de enero de 2021.
- **Ficheros:** `GSE164458_BrighTNess_RNAseq_log2_Processed_ASTOR.txt.gz` (73 MB, expresión) y `GSE164458_series_matrix.txt.gz` (16 KB, información de las pacientes).
- **Qué se usa aquí:** las 359 pacientes de los dos brazos con carboplatino (A y B), de las 482 disponibles. No se cambia nada más: los valores y las etiquetas de respuesta son los publicados en GEO.
- **Datos crudos:** no son públicos. Los autores declaran que no tienen permiso para depositarlos, por la privacidad de las pacientes. Solo están disponibles los valores normalizados en escala log2.
- **Condiciones:** el NCBI no pone restricciones al uso ni a la distribución de los datos de GEO, pero advierte de que quienes los depositan pueden tener derechos sobre ellos ([aviso de GEO](https://www.ncbi.nlm.nih.gov/geo/info/disclaimer.html)). Por eso los datos se descargan de GEO y no se redistribuyen aquí.

Artículos del ensayo y de los estudios que generaron y analizaron estos datos, que hay que citar:

1. Loibl S, O'Shaughnessy J, Untch M, et al. Addition of the PARP inhibitor veliparib plus carboplatin or carboplatin alone to standard neoadjuvant chemotherapy in triple-negative breast cancer (BrighTNess): a randomised, phase 3 trial. *Lancet Oncol* 2018;19(4):497-509. <https://doi.org/10.1016/S1470-2045(18)30111-6>
2. Filho OM, Stover DG, Asad S, et al. Association of immunophenotype with pathologic complete response to neoadjuvant chemotherapy for triple-negative breast cancer: a secondary analysis of the BrighTNess phase 3 randomized clinical trial. *JAMA Oncol* 2021;7(4):603-608. <https://doi.org/10.1001/jamaoncol.2020.7310> Es el artículo que analiza el RNA-seq de las 482 pacientes y su relación con la respuesta; la pregunta 16 de la guía compara tus resultados con él.
3. Metzger-Filho O, Collier K, Asad S, et al. Matched cohort study of germline BRCA mutation carriers with triple negative breast cancer in brightness. *NPJ Breast Cancer* 2021;7:142. <https://doi.org/10.1038/s41523-021-00349-y>

Registro del ensayo clínico: [NCT02032277](https://clinicaltrials.gov/study/NCT02032277).

## Conjuntos de genes: MSigDB (incluidos)

`h.all.v2025.1.Hs.symbols.gmt` (50 conjuntos Hallmark) y `c2.cp.reactome.v2025.1.Hs.symbols.gmt` (1.787 conjuntos Reactome) son ficheros sin modificar de la [Molecular Signatures Database](https://www.gsea-msigdb.org/gsea/msigdb), versión 2025.1.Hs, copyright (c) 2004-2025 Broad Institute, Inc., Massachusetts Institute of Technology y Regents of the University of California, distribuidos con la [licencia Creative Commons Attribution 4.0 International](https://creativecommons.org/licenses/by/4.0/) ([condiciones de MSigDB](https://www.gsea-msigdb.org/gsea/msigdb_license_terms.jsp)).

- Liberzon A, et al. The Molecular Signatures Database (MSigDB) hallmark gene set collection. *Cell Syst* 2015;1(6):417-425.
- Subramanian A, et al. Gene set enrichment analysis. *PNAS* 2005;102(43):15545-15550.
