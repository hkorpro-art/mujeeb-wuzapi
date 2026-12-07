FROM golang:alpine AS builder

RUN apk add --no-cache git
WORKDIR /src
RUN git clone --depth 1 https://github.com/asternic/wuzapi.git .
RUN CGO_ENABLED=0 GOOS=linux go build -o /wuzapi .

FROM alpine:latest

RUN apk add --no-cache ca-certificates tzdata
WORKDIR /app

COPY --from=builder /wuzapi /app/wuzapi
COPY --from=builder /src/static /app/static

RUN mkdir -p /app/dbdata /app/files && chmod -R 777 /app

ENV PORT=8080
EXPOSE 8080

CMD ["sh", "-c", "exec /app/wuzapi -port=${PORT:-8080}"]
