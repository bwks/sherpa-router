# docker build -t router .

FROM alpine:latest

ENV WEBDIR_URL="https://github.com/bwks/webdir/releases/download/v0.1.7/webdir-linux-musl-amd64"

RUN apk add --no-cache dnsmasq iptables curl tini
RUN mkdir -p /etc/default/ && \
    echo -e "ENABLED=1\nIGNORE_RESOLVCONF=yes" > /etc/default/dnsmasq && \
    rm -f /etc/dnsmasq.conf && \
    rm -rf /tmp/* /var/cache/apk/*

RUN mkdir -p /opt/ztp/dnsmasq && mkdir -p /opt/ztp/tftp && mkdir -p /opt/ztp/configs

COPY --chmod=664 dnsmasq.conf /etc/dnsmasq.default

RUN curl -L -o /usr/local/bin/webdir "$WEBDIR_URL"
RUN chmod +x /usr/local/bin/webdir

RUN echo "net.ipv4.ip_forward=1" >> /etc/sysctl.conf

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

EXPOSE 53/tcp 53/udp 67/udp 8080/tcp

# Use the tiny init wrapper as the container's entrypoint
ENTRYPOINT ["/sbin/tini", "--", "/usr/local/bin/entrypoint.sh"]
