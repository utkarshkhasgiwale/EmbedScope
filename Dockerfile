# Stage 1: Compile the C++17 server
FROM debian:bookworm-slim AS builder
RUN apt-get update && apt-get install -y g++ && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY main.cpp httplib.h ./
RUN g++ -std=c++17 -O2 main.cpp -o embedscope -lpthread

# Stage 2: Minimal runtime container
FROM debian:bookworm-slim
WORKDIR /app
COPY --from=builder /app/embedscope .
COPY index.html .
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
CMD wget -qO- http://127.0.0.1:8080/status >/dev/null 2>&1 || exit 1
CMD ["./embedscope"]