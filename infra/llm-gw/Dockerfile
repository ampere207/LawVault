# One-port gateway from the internal network to the local Ollama server (P4.1). The AI service has no outbound
# network (spec §6.2); this container forwards only TCP 11434 to the Docker host, where Ollama runs.
FROM alpine:3.25@sha256:69447917796609cfd4bc55d0e4989e311549510ca3c5ee4eb768e25dce5f78bc
RUN apk add --no-cache socat
USER nobody
ENTRYPOINT ["socat", "TCP-LISTEN:11434,fork,reuseaddr"]
CMD ["TCP:host.docker.internal:11434"]
