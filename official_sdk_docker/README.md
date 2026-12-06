# OpenWrt Cross-Compilation with Official Docker SDK

A minimal cross-compilation environment for building C++ applications for OpenWrt devices.

This project uses the official OpenWrt SDK Docker image and targets the MediaTek Filogic platform.

The initial test device is the Xiaomi Mi Router AX3000T.

## 1. Target Device

| Parameter | Value |
|---|---|
| Device | Xiaomi Mi Router AX3000T |
| Architecture | ARMv8 |
| CPU | ARMv8 Processor rev 4 |
| OpenWrt Target | mediatek |
| OpenWrt Subtarget | filogic |
| Package Architecture | aarch64_cortex-a53 |
| Firmware | OpenWrt 25.12.5 |
| Kernel | 6.12.94 |
| Package Manager | APK |

## 2. Build Environment

The build environment runs inside Docker on a Linux host or virtual machine.

**Official SDK image:**

```text
openwrt/sdk:mediatek-filogic-25.12.5
```

The SDK provides the cross-compilation toolchain, target headers, libraries and OpenWrt package build system.

## 3. Build Workflow

### Overview

```text
+----------------------------------+
|          Linux Host              |
|                                  |
|  Git Repository                  |
|  +----------------------------+  |
|  | package/hello-world/       |  |
|  |   Makefile                 |  |
|  |   src/hello.cpp            |  |
|  +----------------------------+  |
|                                  |
|             |                    |
|             v                    |
|  +----------------------------+  |
|  | Docker                     |  |
|  | Official OpenWrt SDK       |  |
|  | mediatek / filogic         |  |
|  |                            |  |
|  | Cross-compile C++          |  |
|  | Build APK package          |  |
|  +----------------------------+  |
|             |                    |
|             v                    |
|  bin/packages/.../*.apk          |
+----------------------------------+
               |
               | SCP
               v
+----------------------------------+
|       Xiaomi Mi Router AX3000T   |
|                                  |
|  APK installation                |
|  Runtime dependencies            |
|  Application execution           |
+----------------------------------+
```

### Build stages

| Step | Description |
|---|---|
| 1 | Prepare the Docker SDK environment |
| 2 | Copy the application package into the SDK |
| 3 | Configure the SDK |
| 4 | Cross-compile the C++ application |
| 5 | Generate an APK package |
| 6 | Transfer the package to the router |
| 7 | Install the package |
| 8 | Execute the application |

## 4. Project Structure

```text
official_sdk_docker/
├── .gitignore
├── README.md
├── build.sh
├── init.sh
└── package/
    └── hello-world/
        ├── Makefile
        └── src/
            └── hello.cpp
```

Build artifacts are generated in `bin/` and are not tracked by Git.

## 5. Hello World Application

Source file: `package/hello-world/src/hello.cpp`

```cpp
#include <iostream>

int main()
{
    std::cout << "Hello from Xiaomi AX3000T!" << std::endl;
    return 0;
}
```

The application uses the C++ standard library (`libstdc++`).

The OpenWrt package declares this runtime dependency:

```makefile
DEPENDS:=+libstdcpp
```

This allows OpenWrt to resolve the required runtime library during package installation.

## 6. Build

Run the build from the `official_sdk_docker` directory.

```bash
ROOT_DIR="$PWD"

docker run --rm -it \
    -v "$ROOT_DIR/bin:/builder/bin" \
    -v "$ROOT_DIR/package/hello-world:/tmp/hello-world:ro" \
    openwrt/sdk:mediatek-filogic-25.12.5 \
    sh -c '
        [ ! -d ./scripts ] && ./setup.sh

        mkdir -p package/hello-world
        cp -a /tmp/hello-world/. package/hello-world/

        make defconfig
        make package/hello-world/compile V=s -j$(nproc)
    '
```

The application source is mounted read-only and copied into the SDK workspace.

The generated packages are exported to the host through the `bin/` volume.

### Expected output

```text
bin/
└── packages/
    └── aarch64_cortex-a53/
        └── base/
            └── hello-world-1.0.0-r1.apk
```

Additional runtime dependency packages may be generated under:

```text
bin/targets/mediatek/filogic/packages/
```

## 7. Transfer to the Router

Copy the generated APK to the router:

```bash
scp -O \
    bin/packages/aarch64_cortex-a53/base/hello-world-1.0.0-r1.apk \
    root@192.168.1.1:/tmp/
```

The `-O` option forces the legacy SCP protocol.

## 8. Install on OpenWrt

Connect to the router:

```bash
ssh root@192.168.1.1
```

Install the package:

```bash
apk add --allow-untrusted /tmp/hello-world-1.0.0-r1.apk
```

Expected output:

```text
(1/2) Installing libstdcpp6 (14.3.0-r5)
  Executing libstdcpp6-14.3.0-r5.post-install
(2/2) Installing hello-world (1.0.0-r1)
  Executing hello-world-1.0.0-r1.post-install
OK: 26.7 MiB in 167 packages
```

The installation also resolves the C++ runtime dependency.

## 9. Run the Application

Execute:

```bash
/usr/bin/hello-world
```

Expected output:

```text
Hello from Xiaomi AX3000T!
```

## 10. Verification

Check the generated binary on the build host:

```bash
file bin/packages/aarch64_cortex-a53/base/hello-world-1.0.0-r1.apk
```

Inspect the installed application on the router:

```bash
file /usr/bin/hello-world
ldd /usr/bin/hello-world
```

Check the package:

```bash
apk info hello-world
apk info libstdcpp6
```

## 11. Build Environment Notes

- Build host: Linux x86_64.
- Build environment: Docker.
- SDK: Official OpenWrt SDK image.
- Target: MediaTek Filogic.
- Target architecture: AArch64 Cortex-A53.
- C++ runtime: libstdc++.
- Package format: APK.
- Deployment: SCP over SSH.
- Installation: OpenWrt APK package manager.

## 12. Current Status

The initial cross-compilation workflow has been successfully verified on real hardware.

| Stage | Status |
|---|---|
| Docker SDK startup | PASS |
| SDK configuration | PASS |
| C++ cross-compilation | PASS |
| APK package generation | PASS |
| Runtime dependency resolution | PASS |
| Package transfer | PASS |
| Installation on AX3000T | PASS |
| Application execution | PASS |

**Verified result:**

```text
Hello from Xiaomi AX3000T!
```
