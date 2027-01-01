# Fallback for a computer where the R packages of 01_INSTALACION.md cannot be installed:
# the same R and the packages recorded in renv.lock, inside a container.
#
# The image holds the software only. The folder of the practical (guides, scripts) is
# mounted when the container starts, and the data and the results are written back to it:
#
#   docker build --platform linux/amd64 -t limma-practical .
#   docker run --rm -it --platform linux/amd64 --user "$(id -u):$(id -g)" \
#       -v "$PWD":/practical limma-practical Rscript START_HERE.R
#
# linux/amd64 only, as in the other practicals: it is the platform the image is published
# for. On an Apple Silicon Mac Docker runs it under emulation, which is slower. Give
# --platform to both commands there: an image built without it is not found by a run that
# asks for it.
FROM --platform=linux/amd64 rocker/r-ver:4.5.2@sha256:fd4ccdd3a4a6f7ef805e2daeee2a0fe3bf126bc231f36351223baecf5a595a4c

LABEL org.opencontainers.image.source="https://github.com/acpicornell-teaching/rnaseq-limma-practical" \
      org.opencontainers.image.description="R and the packages of the limma practical, from renv.lock" \
      org.opencontainers.image.licenses="MIT"

# renv keeps the packages of a project in a folder inside the project. In the container that
# folder belongs to the host, so the packages live in a fixed place of the image instead.
# They are copied there, not linked from a cache that another user could not read.
ENV RENV_PATHS_LIBRARY=/opt/renv/library \
    RENV_CONFIG_CACHE_ENABLED=FALSE

# The packages are installed the way the practical does it in its "exact" mode: the profile
# of the project starts renv, which restores the versions recorded in renv.lock. CRAN
# packages come pre-built from Posit Package Manager; the versions are those of the lock.
COPY .Rprofile renv.lock /tmp/project/
COPY renv/activate.R renv/settings.json /tmp/project/renv/
RUN cd /tmp/project \
    && Rscript -e 'options(renv.consent = TRUE); renv::restore(prompt = FALSE, repos = c(CRAN = "https://packagemanager.posit.co/cran/__linux__/noble/latest"))' \
    && Rscript -e 'stopifnot(startsWith(.libPaths()[1], "/opt/renv/library")); for (p in c("limma", "statmod", "fgsea", "ggplot2", "ggrepel", "pheatmap", "cowplot", "here")) library(p, character.only = TRUE); png(tempfile(fileext = ".png")); plot(1); dev.off()' \
    && cd / && rm -rf /tmp/project /tmp/Rtmp* /root/.cache \
    && chmod -R a+rX /opt/renv

# The container runs as the user of the host (--user), who has no home directory in the image:
# R and the font cache write their temporary files here instead.
ENV HOME=/tmp

WORKDIR /practical
CMD ["R"]
