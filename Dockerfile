FROM golang:1.23-alpine AS builder

# Szükséges fordítóeszközök (ha a Go SQLite driver CGO-t igényelne)
RUN apk add --no-cache gcc musl-dev

WORKDIR /app
COPY go.mod go.sum ./
RUN go mod download

COPY . .
RUN CGO_ENABLED=1 GOOS=linux go build -o eraser ./cmd/eraser

FROM alpine:latest
RUN apk --no-cache add ca-certificates tzdata

WORKDIR /app
COPY --from=builder /app/eraser .
COPY --from=builder /app/data ./data

EXPOSE 8080
CMD ["./eraser", "serve"]

