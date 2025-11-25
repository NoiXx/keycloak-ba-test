ARG KEYCLOAK_BASE_IMAGE=quay.io/keycloak/keycloak:26.3
# ARG: definiert eine Build-Variable mit dem Standard-Keycloak-Image und dessen Tag.

FROM ${KEYCLOAK_BASE_IMAGE} AS builder
# FROM ... AS builder: legt die Basis-Image-Stage für den Build-Prozess fest.

# Configure build properties for optimization
ENV KC_DB=postgres
# ENV KC_DB=postgres: legt die verwendete Datenbank (hier Postgres) für Build/Runtime fest.
ENV KC_FEATURES=passkeys
# ENV KC_FEATURES=passkeys: aktiviert während des Builds das Feature 'passkeys'.
ENV KC_HEALTH_ENABLED=true
# ENV KC_HEALTH_ENABLED=true: aktiviert Health-Endpoints im Keycloak-Image.
ENV KC_METRICS_ENABLED=true
# ENV KC_METRICS_ENABLED=true: schaltet die Metriken-Erfassung ein.
ENV KC_EVENT_METRICS_USER_ENABLED=true
# ENV KC_EVENT_METRICS_USER_ENABLED=true: ermöglicht das Sammeln von Benutzer-Event-Metriken.
ENV KC_TRACING_ENABLED=true
# ENV KC_TRACING_ENABLED=true: aktiviert verteiltes Tracing, falls konfiguriert.

# Copy build relevant resources
COPY ./certs /opt/keycloak/certs
# COPY certs: kopiert Zertifikate in das Image, damit sie beim Build verfügbar sind.
COPY ./providers /opt/keycloak/providers
# COPY providers: eigene Provider/JARs werden in das Keycloak-Verzeichnis gelegt.
COPY ./themes /opt/keycloak/themes
# COPY themes: UI-Themes werden für den Build in das Image kopiert.

# Do the Keycloak Build
RUN /opt/keycloak/bin/kc.sh build
# RUN ... build: führt den Keycloak-Build aus und erzeugt eine optimierte Laufzeitstruktur.

# Create the actual runtime image
FROM ${KEYCLOAK_BASE_IMAGE}
# Neue Stage: Basis-Image für das Runtime-Image (ohne Build-Tools, kleiner).
COPY --from=builder /opt/keycloak/ /opt/keycloak/
# COPY --from=builder: kopiert die aus der Build-Stage erzeugten Artefakte in die Runtime-Stage.

# Copy runtime resources (certs, providers, themes)
COPY ./certs /opt/keycloak/certs
# Sicherstellen, dass Zertifikate auch in der Laufzeit-Stage vorhanden sind.
COPY ./providers /opt/keycloak/providers
# Eigene Provider für die Laufzeit verfügbar machen.
COPY ./themes /opt/keycloak/themes
# Themes ebenfalls zur Laufzeit bereitstellen.

# Set env vars for runtime (bootstrap admin on first start)
ENV KC_ADMIN=admin
# ENV KC_ADMIN: Default-Admin-Benutzername für das initiale Bootstrap (nur beim ersten Start).
ENV KC_ADMIN_PASSWORD=admin
# ENV KC_ADMIN_PASSWORD: Default-Admin-Passwort für das initiale Bootstrap (nur beim ersten Start).

ENTRYPOINT [ "/opt/keycloak/bin/kc.sh" ]
# ENTRYPOINT: definitives Startskript für den Container (wird immer ausgeführt).
CMD [ "start" ]
# CMD: Standard-Argument für das ENTRYPOINT-Skript, hier `start` um Keycloak zu starten.
