# Not pinned by digest on purpose: the chaincode's standard-library fixes arrive with Go patch releases, so the
# builder follows the 1.26 line until it is pinned at the next redeploy (docs/security/checklist.md).
FROM golang:1.26-alpine AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -trimpath -o /lawvault-cc .

FROM alpine:3.25@sha256:69447917796609cfd4bc55d0e4989e311549510ca3c5ee4eb768e25dce5f78bc
RUN adduser -D -u 1000 cc
USER cc
COPY --from=build /lawvault-cc /usr/local/bin/lawvault-cc
EXPOSE 9999
ENTRYPOINT ["/usr/local/bin/lawvault-cc"]
