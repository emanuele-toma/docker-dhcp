# docker-dhcp

A dumb-easy Docker DHCP server: a minimal, single-container DHCP service built on dnsmasq. Configuration is done exclusively via environment variables.

## Overview

This project provides a tiny DHCP server packaged as a container image. It's intentionally simple: the container runs dnsmasq and reads configuration from environment variables at startup (see `entrypoint.sh` for details).

## Docker Hub

A pre-built image is available on Docker Hub: `emanueletoma/dhcp`.

Pull the image:

```
docker pull emanueletoma/dhcp
```

## Quick usage

The container listens for DHCP requests on UDP port 67. DHCP requires access to the host network, so run it with host networking when you want it to serve the LAN:

```
docker run --rm --network host --cap-add=NET_ADMIN \
  -e INTERFACE=eth0 \
  -e DHCP_RANGE="192.168.10.100,192.168.10.200,12h" \
  -e GATEWAY=192.168.10.1 \
  -e DNS_SERVERS="8.8.8.8,8.8.4.4" \
  emanueletoma/dhcp
```

## Configuration (environment variables)

The container is configured solely via environment variables. The entrypoint uses the following variables (with their defaults):

- `INTERFACE` - network interface to bind to (default: `eth0`)
- `DHCP_RANGE` - range passed to dnsmasq in the form `start,end,lease` (default: `192.168.10.100,192.168.10.200,12h`)
- `GATEWAY` - router IP to advertise via DHCP (dhcp-option 3) (default: `192.168.10.1`)
- `DNS_SERVERS` - DNS servers to advertise (dhcp-option 6), comma-separated (default: `8.8.8.8,8.8.4.4`)

See `entrypoint.sh` for the exact behavior and defaults.

## Notes

- This project is intended for simple or lab networks, not for production deployments.
- Running multiple DHCP servers on the same network will cause conflicts. Make sure no other DHCP server is active when using this container.

## Docker Compose example

Use host networking and grant NET_ADMIN capability so the container can bind and advertise DHCP on the host interface. Save this as `docker-compose.yml` and run `docker compose up`.

```yaml
name: dhcp
services:
  dhcp:
    image: emanueletoma/dhcp
    network_mode: 'host'
    cap_add:
      - NET_ADMIN
    environment:
      - INTERFACE=eth0
      - DHCP_RANGE=192.168.10.100,192.168.10.200,12h
      - GATEWAY=192.168.10.1
      - DNS_SERVERS=8.8.8.8,8.8.4.4
    restart: unless-stopped
```

Notes:

- `network_mode: "host"` is recommended so the container can see and bind to DHCP traffic on UDP/67.
- `cap_add: [NET_ADMIN]` is required on some platforms so dnsmasq can operate correctly and bind to network interfaces.

## License

Unlicense

This project is released into the public domain under "The Unlicense". You are free to copy, modify, publish, use, compile, sell, or distribute this software, either in source code form or as a compiled binary, either with or without modifications, without restriction.
