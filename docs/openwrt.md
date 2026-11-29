# OpenWrt

The headless gateway and LuCI application are separate OpenWrt packages. The
OpenWrt 25.12 builds target `aarch64_cortex-a53` and `aarch64_generic`; choose
the architecture in `/etc/apk/arch`. The Cortex-A53 package was
tested on an S5P6818 board; other boards are not yet verified. Node.js, Bun,
Python and provider CLIs are not bundled, and plugins and sign-in methods
requiring them may not work on musl.

The initial OpenWrt release is based on upstream commit
`2c640b99f684b01ba7a61d9a8261729ba4971b11`; its package version identifies
the fork's snapshot, not an upstream release tag.

OpenWrt 24.10 builds additionally provide IPKs for `aarch64_cortex-a72`.

## Install and configure

Install both matching APK files from this fork's OpenWrt release:

```sh
apk add --allow-untrusted ./magpie-*.apk ./luci-app-magpie-*.apk
```

The release packages are not signed by an OpenWrt repository key. Check their
`SHA256SUMS` before installation. Refresh or log out and back in to LuCI, then
open **Services → Magpie**. The service starts disabled. Save and apply the
settings to register it for boot and start or stop it. The gateway listens at
`127.0.0.1:3425`.

The optional management page listens on loopback at port 3430 by default.
Reach it with `ssh -L 3430:127.0.0.1:3430 root@router` and use the access
link in `logread -e magpie`. Alternatively enable listening on all interfaces
in LuCI and use the router's IP in that link. This includes WAN interfaces;
restrict access with your firewall. Anyone with the link can change settings
and use accounts; plain HTTP carries the key unencrypted. The link changes on
restart. Credentials and state stay
in `/etc/magpie` when the package is removed.

The `gateway_addr` and `web_addr` UCI options accept explicit addresses such
as `192.168.1.1:3425` and `192.168.1.1:3430`. An explicit web address takes
precedence over `web_lan`. `public_url` optionally sets MAGPIE_PUBLIC_URL.
To retain a web key across restarts, put it on one line in
`/etc/magpie/web.key` and restrict the file to root (mode 0600). Binding either
service outside loopback exposes it to the network; use gateway keys, the web
key, and firewall rules appropriate to that network.

The service sets `GOMAXPROCS=1`: on the tested S5P6818 board, startup stalled
in garbage collection with more than one Go execution thread. This limits Go
execution to one CPU core; the underlying cause has not been established.
The built-in updater is not integrated with OpenWrt. Upgrade by installing a
new package instead of running `magpie update`.

## Build and release

On Linux, install the Go version required by `go.mod` and the OpenWrt SDK
prerequisites. From the repository root, pass a clean SDK, a numeric version,
and an output directory to the build script:

```sh
bash build/openwrt/build.sh /path/to/openwrt-sdk 0.1.5049 /path/to/packages
```

The script builds the headless binary from this checkout and packages it and
the LuCI application with the SDK. OpenWrt 25.12 produces APK files. The
workflow `.github/workflows/openwrt-release.yml` verifies the hashes of the
25.12.0 Cortex-A53 and generic ARM64 SDKs, builds both targets, and uploads
workflow artifacts. Pushing an `openwrt-v<version>` tag also publishes a
release in the current repository; manual runs only upload artifacts. This
does not use the upstream maintainers' separate release repository or keys.
GitHub requires the workflow to exist on the repository's default branch
before it offers manual dispatch; tag-triggered builds use the tagged commit.
