# Matches what's actually running today (WP 7.1.4, PHP 8.3.x) -- the chart's
# image.repository/image.tag get overridden at deploy time to this image.
ARG WP_VERSION=7.1.4
FROM wordpress:${WP_VERSION}-php8.3-apache@sha256:6888208af0e3cb93af427c13a434273b07ba353ce9e2d5a29abe3031bb28ea3a

# Re-declares the global ARG above so RUN steps in this stage can use it too
# (Docker scopes an ARG declared before FROM to the FROM line only).
ARG WP_VERSION

# bin/image-tag hashes this file's own text, not the commit, so the tag
# alone doesn't say which commit built it -- this label does.
ARG GIT_REVISION=unknown
LABEL org.opencontainers.image.revision=$GIT_REVISION \
      org.opencontainers.image.source="https://github.com/notch8/enact-wp"

# unzip: the base image ships curl + sha256sum but not this.
RUN apt-get update \
    && apt-get install -y --no-install-recommends unzip \
    && rm -rf /var/lib/apt/lists/*

# Two Factor (https://wordpress.org/plugins/two-factor/), pinned and
# checksum-verified. Staged where docker-entrypoint.sh seeds a fresh/empty
# /var/www/html on every pod start (nothing in it persists; see README.md
# "Versions").
ARG TWO_FACTOR_VERSION=0.17.0
ARG TWO_FACTOR_SHA256=4d1b0f8e5d82e24876c2b4e86f119122e28a8dbaf76dfde495173226c3356f37
RUN curl -fsSL -o /tmp/two-factor.zip "https://downloads.wordpress.org/plugin/two-factor.${TWO_FACTOR_VERSION}.zip" \
    && echo "${TWO_FACTOR_SHA256}  /tmp/two-factor.zip" | sha256sum -c - \
    && unzip -q /tmp/two-factor.zip -d /usr/src/wordpress/wp-content/plugins/ \
    && rm /tmp/two-factor.zip

# WP Offload Media Lite (https://wordpress.org/plugins/amazon-s3-and-cloudfront/),
# pinned and checksum-verified. Configured via the AS3CF_SETTINGS constant in
# deployment.yaml's s3Uploads block -- notch8-ops#738.
ARG WP_OFFLOAD_MEDIA_VERSION=3.4.4
ARG WP_OFFLOAD_MEDIA_SHA256=8f7dd3b3929e51542f2148f2350eed400a0d8daa30d575d37db86da7f8296930
RUN curl -fsSL -o /tmp/wp-offload-media.zip "https://downloads.wordpress.org/plugin/amazon-s3-and-cloudfront.${WP_OFFLOAD_MEDIA_VERSION}.zip" \
    && echo "${WP_OFFLOAD_MEDIA_SHA256}  /tmp/wp-offload-media.zip" | sha256sum -c - \
    && unzip -q /tmp/wp-offload-media.zip -d /usr/src/wordpress/wp-content/plugins/ \
    && rm /tmp/wp-offload-media.zip

# en_GB core language pack, matching WP_VERSION above by construction --
# only the checksum needs a bump when that changes.
ARG WP_LANG_EN_GB_SHA256=777b67d16b4e7b439b614124149f1e299b9fee9a2e03bd424b63a196013dd3bd
RUN mkdir -p /usr/src/wordpress/wp-content/languages \
    && curl -fsSL -o /tmp/en_GB.zip "https://downloads.wordpress.org/translation/core/${WP_VERSION}/en_GB.zip" \
    && echo "${WP_LANG_EN_GB_SHA256}  /tmp/en_GB.zip" | sha256sum -c - \
    && unzip -q /tmp/en_GB.zip -d /usr/src/wordpress/wp-content/languages/ \
    && rm /tmp/en_GB.zip
