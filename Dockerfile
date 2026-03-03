FROM debian:bookworm

ENV container=docker \
    DEBIAN_FRONTEND=noninteractive

COPY build /tmp/build
RUN run-parts --report --exit-on-error /tmp/build/scripts && rm -rfv /tmp/build

VOLUME ["/var/lib/homeassistant", "/var/lib/docker"]
WORKDIR /root

ENTRYPOINT ["/opt/init-wrapper/sbin/entrypoint.sh"]
CMD ["/sbin/init"]
