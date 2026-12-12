# One-port gateway from the internal network to the local Ollama server (P4.1). The AI service has no outbound
# network (spec §6.2); this container forwards only TCP 11434 to the Docker host, where Ollama runs.
FROM alpine:3.22@sha256:49340b346798875b5592e5d420241f2f9cfba5f47e62ebb1446a1b34734e898f
RUN apk add --no-cache socat
USER nobody
ENTRYPOINT ["socat", "TCP-LISTEN:11434,fork,reuseaddr"]
CMD ["TCP:host.docker.internal:11434"]
