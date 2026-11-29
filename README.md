# opencode-termux-auto

Auto-build [OpenCode](https://github.com/anomalyco/opencode) V1 & V2 for Termux.

Two independent GitHub Actions workflows check npm daily for new upstream versions,
download the pre-built binaries, wrap them with bun-termux-loader for Android/Termux
compatibility, and publish .deb / .pkg.tar.xz packages to Releases:

| Workflow | Tracks | npm package | Cron | Status |
|---|---|---|---|---|
| `auto-build.yml` | OpenCode V1 (legacy) | `opencode-linux-arm64` | daily | frozen upstream, stuck at 1.19.6 |
| `auto-build-v2.yml` | **OpenCode V2 (mainline)** | `@opencode/cli-linux-arm64` | daily | active, recommended |

V2 is the priority: it is the official stable line and the only one still receiving
upstream updates. V1 is kept for compatibility until the community fully migrates.

## Quick Install (recommended: newest V2)

```bash
curl -fsSL https://raw.githubusercontent.com/zexjpg/opencode-termux-auto/main/install-opencode-v2.sh | bash
```

The script will:
1. Install glibc / openssl-glibc dependencies
2. Download the latest V2 .deb from GitHub Releases
3. Install via dpkg

Then run:

```bash
opencode-v2 --version
opencode-v2 run "hello"
```

## Choose V1 or V2

```bash
curl -fsSL https://raw.githubusercontent.com/zexjpg/opencode-termux-auto/main/install-opencode-select.sh | bash
```

- Piped (non-interactive) installs default to the **newest V2**.
- Run the script directly in a terminal to get an interactive picker.
- Explicit selection:

```bash
curl -fsSL https://raw.githubusercontent.com/zexjpg/opencode-termux-auto/main/install-opencode-select.sh | bash -s -- v2   # newest V2 (default)
curl -fsSL https://raw.githubusercontent.com/zexjpg/opencode-termux-auto/main/install-opencode-select.sh | bash -s -- v1   # newest V1 (legacy)
curl -fsSL https://raw.githubusercontent.com/zexjpg/opencode-termux-auto/main/install-opencode-select.sh | bash -s -- 2.4.2
```

V1 (`opencode`) and V2 (`opencode-v2`) use separate package names and can be
installed side by side.

## Quick Install V1 (legacy)

```bash
curl -fsSL https://raw.githubusercontent.com/zexjpg/opencode-termux-auto/main/install-opencode.sh | bash
```

Install a specific version:

```bash
curl -fsSL https://raw.githubusercontent.com/zexjpg/opencode-termux-auto/main/install-opencode.sh | bash -s -- 1.19.6
```

## Manual Install

Download from [Releases](https://github.com/zexjpg/opencode-termux-auto/releases).

```bash
# Dependencies
apt install -y glibc-repo
apt update
apt install -y glibc openssl-glibc

# Install V2 deb
apt install /path/to/opencode-v2_<version>_aarch64.deb

# Install V1 deb
apt install /path/to/opencode_<version>_aarch64.deb
```

## Usage

```bash
# V2 (mainline)
opencode-v2 --version
opencode-v2 run "hello"
opencode-v2 serve

# V1 (legacy)
opencode --version
opencode run "hello"
opencode run --mode=dev .
opencode serve
opencode web

# Android 版本（Android 12+）有 seccomp 限制，opencode web --hostname 0.0.0.0 就需要 proot -0 来绕过。
# 安装proot
pkg update && pkg install proot

#运行
proot -0 opencode web --hostname 0.0.0.0
# 或指定域名或IP,假如手机IP是192.168.1.100
opencode web --hostname 192.168.1.100
```

## How the auto-build works

Each workflow (daily, plus manual `workflow_dispatch` with an optional
`force_version` input):

1. Queries npm for the newest version of its package
   (`@opencode/cli-linux-arm64` for V2, `opencode-linux-arm64` for V1)
2. Skips if a matching release tag already exists
3. Downloads the pre-built aarch64 binary from npm
4. Wraps it with [Hope2333/bun-termux-loader](https://github.com/Hope2333/bun-termux-loader)
   for Android/bionic compatibility (V2 additionally smoke-tested on a native
   arm64 Linux runner)
5. Publishes `.deb` (Termux apt) and `.pkg.tar.xz` (Termux pacman) to Releases

## Credits

- [anomalyco/opencode](https://github.com/anomalyco/opencode) - upstream
- [Hope2333/opencode-termux](https://github.com/Hope2333/opencode-termux) - original Termux port
- [Hope2333/bun-termux-loader](https://github.com/Hope2333/bun-termux-loader) - Android loader
