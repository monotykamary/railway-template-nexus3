FROM docker.io/sonatype/nexus3:3.98.1-alpine@sha256:91a9af44af777c353db11a5ee73850c7eb24b03c997ff4cc62a3500ad38a1332
USER root
RUN apk add --no-cache su-exec
COPY entrypoint.sh /usr/local/bin/nexus-railway-entrypoint
RUN chmod +x /usr/local/bin/nexus-railway-entrypoint
EXPOSE 8081
COPY --chmod=0755 pace.sh /usr/local/bin/nexus-pace
ENTRYPOINT ["/usr/local/bin/nexus-pace"]
