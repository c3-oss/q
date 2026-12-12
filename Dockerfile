# syntax=docker/dockerfile:1
ARG GO_VERSION=1.26.12

FROM --platform=$BUILDPLATFORM golang:${GO_VERSION}-bookworm AS build
ARG TARGETOS
ARG TARGETARCH
ARG VERSION=dev
ARG COMMIT=none
ARG BUILD_DATE=unknown
# Let the go directive in go.mod pull its required toolchain if the base
# image lags behind, so the build does not break on a go.mod patch bump.
ENV GOTOOLCHAIN=auto
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN mkdir -p /out && CGO_ENABLED=0 GOOS=$TARGETOS GOARCH=$TARGETARCH \
    go build \
      -ldflags="-s -w \
        -X github.com/c3-oss/q/internal/buildinfo.Version=${VERSION} \
        -X github.com/c3-oss/q/internal/buildinfo.Commit=${COMMIT} \
        -X github.com/c3-oss/q/internal/buildinfo.BuildDate=${BUILD_DATE}" \
      -o /out/ ./cmd/...

FROM gcr.io/distroless/static-debian12 AS q
COPY --from=build /out/q /usr/local/bin/q
ENTRYPOINT ["/usr/local/bin/q"]
