# docker build -t router .

FROM alpine:latest

ENV WEBDIR_URL="https://github.com/bwks/webdir/releases/download/v0.1.7/webdir-linux-musl-amd64"

RUN mkdir -p /opt/bin/

RUN apk add --no-cache dnsmasq iptables curl
RUN mkdir -p /etc/default/ && \
    echo -e "ENABLED=1\nIGNORE_RESOLVCONF=yes" > /etc/default/dnsmasq && \
    rm -f /etc/dnsmasq.conf && \
    rm -rf /tmp/* /var/cache/apk/*

COPY --chmod=664 dnsmasq.conf /etc/dnsmasq.default

RUN curl -L -o /opt/bin/webdir "$WEBDIR_URL"
RUN chmod +x /opt/bin/webdir

RUN echo "net.ipv4.ip_forward=1" >> /etc/sysctl.conf

EXPOSE 53/tcp 53/udp 67/udp 8080/tcp
