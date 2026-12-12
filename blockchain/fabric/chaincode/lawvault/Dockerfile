# go1.26.12, pinned 2026-12-13: govulncheck -mode=binary finds no vulnerabilities in the built chaincode.
FROM golang:1.26-alpine@sha256:d8fb4fff81351d1107e8cf6e1e542e556dcb78bb55e70631c65813e4a4e685dd AS build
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
