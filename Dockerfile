FROM golang:1.22 as builder

WORKDIR /app

COPY go.mod ./
RUN go mod download

COPY . .

RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o tasks ./cmd/tasks


FROM alpine:latest

WORKDIR /root/

COPY --from=builder /app/tasks .

EXPOSE 8082

CMD ["./tasks"]