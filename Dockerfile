FROM golang:1.27.5-alpine AS builder

WORKDIR /app

COPY go.mod go.mod
COPY go.sum go.sum
RUN go mod download

COPY cloudflare.go cloudflare.go
COPY main.go main.go
COPY prometheus.go prometheus.go

RUN CGO_ENABLED=0 GOOS=linux go build --ldflags '-w -s -extldflags "-static"' -o cloudflare_exporter .

FROM alpine:3.24

RUN apk add --no-cache ca-certificates

COPY --from=builder /app/cloudflare_exporter cloudflare_exporter

ENV CF_API_KEY=""
ENV CF_API_EMAIL=""

USER 65534:65534

ENTRYPOINT [ "./cloudflare_exporter" ]
