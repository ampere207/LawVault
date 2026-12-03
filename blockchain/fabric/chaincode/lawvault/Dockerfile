FROM golang:1.26-alpine AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -trimpath -o /lawvault-cc .

FROM alpine:3.22
RUN adduser -D -u 1000 cc
USER cc
COPY --from=build /lawvault-cc /usr/local/bin/lawvault-cc
EXPOSE 9999
ENTRYPOINT ["/usr/local/bin/lawvault-cc"]
