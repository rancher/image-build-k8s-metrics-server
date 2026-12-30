ARG GO_IMAGE=rancher/hardened-build-base:v1.26.12b2

# Image that provides cross compilation tooling.
FROM --platform=$BUILDPLATFORM rancher/mirrored-tonistiigi-xx:1.6.1 AS xx

FROM --platform=$BUILDPLATFORM ${GO_IMAGE} AS base-builder
# copy xx scripts to your build stage
COPY --from=xx / /
RUN apk add file make git

# setup the build
FROM base-builder AS metrics-builder
ARG PKG="github.com/kubernetes-sigs/metrics-server"
ARG TAG
RUN git clone --depth=1 https://${PKG}.git $GOPATH/src/${PKG}
WORKDIR $GOPATH/src/${PKG}
RUN git fetch --all --tags --prune
RUN git checkout tags/${TAG} -b ${TAG}
COPY go-mod-overrides ./go-mod-overrides
RUN go-mod-replacer -local ./go-mod-overrides

# cross-compilation setup
ARG TARGETPLATFORM
RUN xx-go --wrap && \
    GOFIPS140=v1.26.0 \
    GO_LDFLAGS="-s \
    -X ${PKG}/pkg/version.Version=${TAG} \
    -X ${PKG}/pkg/version.gitCommit=$(git rev-parse HEAD) \
    -X ${PKG}/pkg/version.gitTreeState=clean \
    " \
    go-build-static.sh -gcflags=-trimpath=${GOPATH}/src -o bin/metrics-server ./cmd/metrics-server
RUN go-assert-static.sh bin/*
RUN xx-verify --static bin/*
RUN go-assert-fips.sh bin/*
RUN install bin/metrics-server /usr/local/bin

FROM scratch AS k8s-metrics-server
COPY --from=metrics-builder /usr/local/bin/metrics-server /
ENTRYPOINT ["/metrics-server"]
