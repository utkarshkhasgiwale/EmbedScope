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
CMD ["./embedscope"]