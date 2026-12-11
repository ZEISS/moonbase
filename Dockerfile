# https://goreleaser.com/docker/

FROM gcr.io/distroless/static:nonroot

ARG TARGETPLATFORM

WORKDIR /
COPY $TARGETPLATFORM/moonbase /main

USER 65532:65532

ENTRYPOINT ["/main"]
