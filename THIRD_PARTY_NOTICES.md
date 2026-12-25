# Third-party notices

This repository contains no third-party source code. The **container image** it
builds does contain third-party software. The full license texts are inside the
image, in `/usr/share/licenses/outline-server-arm64/`:

```sh
docker run --rm --entrypoint ls ghcr.io/aboooooo57/outline-server-arm64:1.13.0 -R /usr/share/licenses/outline-server-arm64
```

| Component | Copyright | License |
|---|---|---|
| [Outline Server](https://github.com/OutlineFoundation/outline-server) | The Outline Authors | Apache-2.0 |
| [outline-ss-server](https://github.com/Jigsaw-Code/outline-ss-server) | Jigsaw Operations LLC / The Outline Authors | Apache-2.0 |
| [Prometheus](https://github.com/prometheus/prometheus) (official binary) | The Prometheus Authors | Apache-2.0, with NOTICE |
| [Node.js](https://github.com/nodejs/node) | Node.js contributors | MIT and others, see its LICENSE |
| Go standard library and Go modules | their respective authors | see `go/` in the image |
| npm packages | their respective authors | see `npm/` in the image |
| [Alpine Linux](https://alpinelinux.org) packages | their respective authors | various, including GPL-2.0 and GPL-3.0; see `alpine-packages.txt` in the image |
| IP-to-Country Lite and IP-to-ASN Lite databases | DB-IP | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |

## IP geolocation data

[IP Geolocation by DB-IP](https://db-ip.com). The databases are downloaded
unmodified (only decompressed) from <https://db-ip.com/db/lite.php> by Outline's
own update script.

## Source code for GPL-licensed packages

The Alpine packages (such as BusyBox and GNU coreutils) are unmodified binaries
from the official Alpine repositories. `alpine-packages.txt` in the image lists
each package's exact version and license. The matching source and build recipes
are in [Alpine aports](https://gitlab.alpinelinux.org/alpine/aports), with source
archives at <https://distfiles.alpinelinux.org/distfiles/>. If you cannot obtain
the source for a package in a published image, open an issue and it will be
provided.
