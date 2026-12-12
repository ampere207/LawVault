# Not pinned by digest on purpose: the chaincode's standard-library fixes arrive with Go patch releases, so the
# builder follows the 1.26 line until it is pinned at the next redeploy (docs/security/checklist.md).
FROM golang:1.26-alpine AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -trimpath -o /lawvault-cc .

FROM alpine:3.22@sha256:49340b346798875b5592e5d420241f2f9cfba5f47e62ebb1446a1b34734e898f
RUN adduser -D -u 1000 cc
USER cc
COPY --from=build /lawvault-cc /usr/local/bin/lawvault-cc
EXPOSE 9999
ENTRYPOINT ["/usr/local/bin/lawvault-cc"]
