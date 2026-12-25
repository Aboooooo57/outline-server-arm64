# Outline Server for ARM64

An ARM64 (aarch64) container image of [Outline Server](https://github.com/OutlineFoundation/outline-server), built from the official source.

> **Unofficial.** This project is not affiliated with or endorsed by the Outline Foundation, Jigsaw or Google. Please don't report problems with this image to them.

## Why

Outline's source code supports ARM64, and its install script accepts ARM64 servers, but as of v1.13.0 the official image (`quay.io/outline/shadowbox:stable`) is published for x86-64 only. On an ARM server the container restarts forever with:

```
exec /usr/local/bin/docker-entrypoint.sh: exec format error
```

Running the x86-64 image through QEMU emulation didn't work when I tried it either: Prometheus crashed with `lfstack.push invalid packing`.

## Install

Run Outline's official install script and point it at this image:

```sh
sudo SB_IMAGE=ghcr.io/aboooooo57/outline-server-arm64:latest bash -c "$(wget -qO- https://raw.githubusercontent.com/OutlineFoundation/outline-apps/master/server_manager/install_scripts/install_server.sh)"
```

At the end it prints a line starting with `{"apiUrl":`. Paste that into Outline Manager. **Keep it private:** anyone who has it controls your server.

If an earlier attempt failed, the script offers to replace the existing `watchtower` container; either answer is fine. Running it again on a **working** server creates a new management key, so don't do that just to update.

## How it is built

[The workflow](.github/workflows/build.yml) runs on GitHub's ARM64 runners and:

1. checks out the official source at the exact commit in [`upstream.env`](upstream.env)
2. runs Outline's unit tests and its own ARM64 build target, with no source changes
3. adds the license texts of everything in the image
4. starts the image and checks the API, access keys, TCP and UDP proxy, and Prometheus
5. publishes to GitHub Container Registry

New Outline releases are not picked up automatically. To build one, update the version, tag and commit in `upstream.env`.

## License

The files in this repository are licensed under [Apache-2.0](LICENSE). The image contains third-party software under its own licenses; see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

[IP Geolocation by DB-IP](https://db-ip.com)
