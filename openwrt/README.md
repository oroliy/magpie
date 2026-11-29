# OpenWrt ARM64 package

The first tested package was built from upstream commit
`2c640b99f684b01ba7a61d9a8261729ba4971b11`.

This package uses the headless build; it does not include the desktop app,
Node.js, Bun, Python, or provider CLIs. Some plugins and login methods need
additional runtimes and may not work on OpenWrt's musl system.

Build from this checkout with Go 1.26.8 or newer on a Linux build host:

```sh
CGO_ENABLED=0 GOOS=linux GOARCH=arm64 go build -tags nogui,grpcnotrace \
  -trimpath -ldflags '-s -w' -o "$PWD/magpie-openwrt-arm64" .
MAGPIE_BINARY="$PWD/magpie-openwrt-arm64"
```

Use an OpenWrt SDK for the device's architecture and release. Link or copy
`openwrt/magpie` into its `package/` directory, run `make defconfig`, then:

```sh
make package/magpie/compile MAGPIE_BINARY="$MAGPIE_BINARY" V=s
```

Use the absolute path to the binary above (the SDK runs make from its own
directory). OpenWrt 25.12 produces an APK; older SDKs produce an IPK. The
result is unsigned unless the SDK is configured with a signing key.

The package is installed disabled. Enable it with `uci set magpie.main.enabled=1`,
`uci commit magpie`, then `/etc/init.d/magpie enable` and
`/etc/init.d/magpie start`. Set `magpie.main.web=1` and restart to serve the
management page on loopback. Reach it with an SSH tunnel, for example
`ssh -L 3430:127.0.0.1:3430 root@router`. Consult the service log for the
web access link. The gateway listens on 127.0.0.1:3425. Credentials and state
are stored under `/etc/magpie`; removing the package does not remove them.

The service sets `GOMAXPROCS=1`: on the tested S5P6818 board, startup stalled
in garbage collection with more than one Go execution thread. This limits Go
execution to one CPU core; the underlying cause has not been established.

The built-in updater is not integrated with the package manager. Upgrade by
building and installing a newer package instead of using `magpie update`.
