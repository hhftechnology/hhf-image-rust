FROM rust:1-slim-trixie@sha256:80ef3a39857119e38e07dec5b547e64e0834a0454a94786fd3b4addf82d18f97
USER root
RUN set -eux; if ! getent group 1000 >/dev/null; then groupadd --gid 1000 hhf; fi; \
    if ! getent passwd 1000 >/dev/null; then useradd --uid 1000 --gid 1000 --no-create-home --home-dir /home/hhf --shell /usr/sbin/nologin hhf; fi; \
    install -d -o 1000 -g 1000 -m 0755 /home/hhf /work
ENV CARGO_HOME=/home/hhf/.cargo CARGO_NET_OFFLINE=true
RUN install -d -o 1000 -g 1000 -m 0755 /home/hhf/.cargo
ENV HOME=/home/hhf
WORKDIR /work
USER 1000:1000
CMD ["rustc","--version"]
LABEL org.opencontainers.image.vendor="HHF Technology" org.opencontainers.image.title="HHF independent Rootless offline Rust build environment"
