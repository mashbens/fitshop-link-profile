# --- Tahap 1: build binary Go (statis, tanpa CGO) ---
FROM golang:1.23-alpine AS build
WORKDIR /src
COPY go.mod ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /out/fitshop .

# --- Tahap 2: image kecil, jalan sebagai non-root ---
FROM alpine:3.20
RUN adduser -D -H -u 10001 app
COPY --from=build /out/fitshop /usr/local/bin/fitshop
USER app
ENV PORT=8080
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=3s CMD ["fitshop", "-health"]
CMD ["fitshop"]
