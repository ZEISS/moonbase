# https://goreleaser.com/docker/

FROM gcr.io/distroless/static:nonroot

ARG TARGETPLATFORM

WORKDIR /
COPY $TARGETPLATFORM/moonbase /main

RUN mkdir -p /pb_data /pb_public /pb_hooks \
  && chown -R 65532:65532 /pb_data /pb_public /pb_hooks

USER 65532:65532

CMD ["/main"]
