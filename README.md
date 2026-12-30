# rancher/hardened-k8s-metrics-server

This repo builds hardened, statically-linked Go binaries from
[kubernetes-sigs/metrics-server](https://github.com/kubernetes-sigs/metrics-server) and packages them in a minimal
scratch image.

The resulting image is published to [rancher/hardened-k8s-metrics-server](https://hub.docker.com/r/rancher/hardened-k8s-metrics-server).

Binaries are compiled against [`rancher/hardened-build-base`](https://github.com/rancher/image-build-base),
using the Go native FIPS 140-3 cryptographic module snapshot `v1.26.0`.

## Build

```sh
TAG=v0.9.2 make
```