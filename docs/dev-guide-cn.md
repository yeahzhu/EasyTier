# EasyTier 项目概览

> 一个全网格 P2P VPN，一条命令将你所有设备连接到同一个网络。

- **主页**: https://github.com/EasyTier/EasyTier
- **最低 Rust 版本**: 1.95 (edition 2024)
- **最低 Node.js 版本**: 18

---

## 项目结构

```
EasyTier/
├── easytier/                    # 核心包：VPN 引擎、CLI 工具
│   ├── src/easytier-core.rs     # 守护进程入口（VPN 核心）
│   ├── src/easytier-cli.rs      # CLI 管理工具入口
│   ├── src/lib.rs               # 库入口
│   ├── src/core.rs              # 核心逻辑模块
│   ├── src/launcher.rs          # 启动器
│   ├── src/connector/           # 连接器（各种协议实现）
│   ├── src/tunnel/              # 隧道抽象层
│   ├── src/peers/               # 对等节点管理
│   ├── src/peer_center/         # 对等中心
│   ├── src/gateway/             # 网关
│   ├── src/vpn_portal/          # VPN 门户
│   ├── src/rpc_service/         # RPC 服务
│   ├── src/proto/               # Protobuf 定义
│   └── build.rs                 # 构建脚本（proto 编译、protoc 下载）
│
├── easytier-web/                # Web 管理后台（配置服务器 + REST API）
│   ├── frontend/                # Vue 前端
│   └── frontend-lib/            # 前端共享库
│
├── easytier-gui/                # Tauri 桌面客户端
│   ├── src/                     # Vue 前端代码
│   └── src-tauri/               # Tauri Rust 后端
│
├── easytier-rpc-build/          # 构建辅助：自定义 protobuf Service 代码生成器
│
├── easytier-contrib/            # 附属/扩展包
│   ├── easytier-ffi/            # C 动态库接口（供其他语言调用）
│   ├── easytier-android-jni/    # Android JNI 桥接
│   ├── easytier-uptime/         # 节点在线状态监控服务
│   └── easytier-ohrs/           # 鸿蒙 SDK 适配（需 ohrs SDK，默认不编译）
│
├── tauri-plugin-vpnservice/     # Tauri VPN 服务插件（Android）
│
├── assets/                      # 项目资源（图标等）
├── script/                      # 安装/构建脚本
└── docs/                        # 文档
```

### Workspace 成员一览

| 成员 | 路径 | 说明 |
|------|------|------|
| `easytier` | `easytier/` | 核心库 + CLI（默认成员） |
| `easytier-web` | `easytier-web/` | Web 后台服务（默认成员） |
| `easytier-gui` | `easytier-gui/src-tauri/` | Tauri 桌面端 |
| `easytier-rpc-build` | `easytier-rpc-build/` | RPC 构建工具 |
| `easytier-ffi` | `easytier-contrib/easytier-ffi/` | C 动态库接口 |
| `easytier-uptime` | `easytier-contrib/easytier-uptime/` | 在线监控服务 |
| `easytier-android-jni` | `easytier-contrib/easytier-android-jni/` | Android JNI |
| `easytier-ohrs` | `easytier-contrib/easytier-ohrs/` | 鸿蒙适配（排除项） |

### 构建产物

| 产物 | 来源 | 说明 |
|------|------|------|
| `easytier-core` | `easytier/` | VPN 核心守护进程 |
| `easytier-cli` | `easytier/` | CLI 管理工具 |
| `easytier-web` | `easytier-web/` | Web 管理后台服务 |
| `easytier-uptime` | `easytier-contrib/easytier-uptime/` | 节点监控服务 |

---

## 构建命令

```bash
# 开发构建（仅核心 + CLI）
cargo build -p easytier

# 构建指定二进制
cargo build -p easytier --bin easytier-core
cargo build -p easytier --bin easytier-cli

# 构建 Web 管理后台
cargo build -p easytier-web

# Release 构建
cargo build -p easytier --release

# 交叉编译到 Linux（Windows 上）
cargo build -p easytier --target x86_64-unknown-linux-musl --release

# 构建 Tauri 桌面客户端
cd easytier-gui && cargo tauri build
```

### 构建优化

`Cargo.toml` 中 `[profile.dev]` 设置了 `debug = 1` 加速开发构建，仍然保留 panic 行号。

---

## Feature Flags（easytier 核心）

| Feature | 默认启用 | 说明 |
|---------|---------|------|
| `wireguard` | ✔️ | WireGuard 隧道（`boringtun`） |
| `websocket` | ✔️ | WebSocket 隧道 |
| `smoltcp` | ✔️ | 用户态 TCP/IP 协议栈 |
| `tun` | ✔️ | 虚拟网卡设备 |
| `socks5` | ✔️ | SOCKS5 代理（依赖 `smoltcp`） |
| `kcp` | ✔️ | KCP 可靠 UDP |
| `quic` | ✔️ | QUIC 协议 |
| `faketcp` | ✔️ | 伪装 TCP（UDP 包装） |
| `magic-dns` | ✔️ | 内置 DNS 服务器 |
| `zstd` | ✔️ | Zstandard 压缩 |
| `aes-gcm` | | AES-GCM 加密 |
| `openssl-crypto` | | OpenSSL 加密后端 |
| `mimalloc` | | mimalloc 内存分配器 |
| `jemalloc` | | jemalloc 内存分配器 |
| `jemalloc-prof` | | jemalloc 性能分析 |
| `tracing` | | tokio-console 追踪 |
| `macos-ne` | | macOS Network Extension 支持 |

---

## 依赖分析

### 核心包 `easytier` 依赖

#### 传输协议 / 连接器

| 依赖 | Feature | 作用 |
|------|---------|------|
| `quinn` + `quinn-plaintext` | `quic` | QUIC 协议（基于 UDP），高性能低延迟传输 |
| `tokio-websockets` + `http` | `websocket` | WebSocket 协议，用于穿透防火墙/代理 |
| `boringtun-easytier` | `wireguard` | WireGuard 协议的纯 Rust 实现（fork），核心 VPN 加密隧道 |
| `kcp-sys` | `kcp` | KCP 协议（可靠 UDP），牺牲部分带宽换取低延迟 |
| `smoltcp` | `smoltcp` | 用户态 TCP/IP 协议栈，实现 SOCKS5 代理 |
| `flume` | `faketcp` | 高性能 MPMC channel，伪造 TCP 包装 UDP 穿透限制 |
| `zstd` | `zstd` | Zstandard 压缩算法，压缩隧道数据减少流量 |
| `http_req` | — | HTTP 连接器，通过 HTTP 请求建立穿透连接 |
| `hickory-resolver/proto` | — | DNS 协议解析 |

#### 加密 / 安全

| 依赖 | 作用 |
|------|------|
| `snow` | Noise 协议框架，用于密钥协商 |
| `x25519-dalek` | ECDH 密钥交换（Curve25519） |
| `ring` | 密码学原语库（Rustls 底层） |
| `aes-gcm` | AES-GCM 对称加密（可选 feature） |
| `openssl` | OpenSSL 绑定（可选加密后端，vendored 模式） |
| `rustls` + `rcgen` | TLS 客户端/服务器 + 自签名证书 |
| `hmac` + `sha2` | HMAC-SHA256，API 认证 |
| `base64` | Base64 编解码 |

#### 虚拟网卡 (TUN/TAP) & 系统网络

| 依赖 | 平台 | 作用 |
|------|------|------|
| `tun-easytier` | 通用 | 创建虚拟网卡，拦截/注入 IP 数据包 |
| `nix` | Unix | 系统调用封装（网络命名空间、ioctl、socket 等） |
| `netlink-sys/packet-*` | Linux | Netlink 协议，操作内核路由表 |
| `windivert-rust` | Windows | Windows 网络包拦截/重定向 |
| `windows` | Windows | Win32 API（防火墙、IP Helper、Winsock 等） |
| `pnet` | 通用 | 跨平台网络包构造与解析 |

#### NAT 穿透

| 依赖 | 作用 |
|------|------|
| `stun_codec` + `bytecodec` | STUN 协议编解码，NAT 类型探测与穿透 |
| `igd-next` | UPnP IGD 协议，自动端口映射 |
| `natpmp` | NAT-PMP 协议（Apple 端口映射协议） |

#### 异步运行时

| 依赖 | 作用 |
|------|------|
| `tokio` (full) | 异步运行时，整个项目的核心引擎 |
| `tokio-stream` | Stream trait 支持 |
| `tokio-util` | Tokio 工具集（codec、io、net、rt） |
| `futures` | Future 组合子（bi_lock、unstable） |
| `async-trait` | trait 中支持 async fn |
| `async-stream` | 宏生成 async Stream |
| `async-recursion` | 异步递归函数支持 |
| `pin-project-lite` | 安全 Pin Projection，与零拷贝配合 |

#### RPC / 序列化

| 依赖 | 作用 |
|------|------|
| `prost` + `prost-wkt` + `prost-wkt-types` | Protobuf 序列化（纯 Rust 实现） |
| `prost-reflect` | Protobuf 反射，动态消息处理 |
| `serde` + `serde_json` | 通用序列化框架 / JSON |
| `bytes` | 零拷贝字节缓冲区 |
| `ron` | Rusty Object Notation（部分配置序列化用） |

#### 并发 / 数据结构

| 依赖 | 作用 |
|------|------|
| `dashmap` | 高并发 HashMap |
| `moka` | 高性能并发缓存（支持 TTL 过期） |
| `timedmap` | 带过期时间的 Map |
| `crossbeam` | 并发原语（channel、epoch GC 等） |
| `arc-swap` | 无锁 Arc 热替换 |
| `atomic_refcell` | 原子引用计数 |
| `parking_lot` | 更快的 Mutex / RwLock 实现 |
| `zerocopy` | 零拷贝字节序列化（SIMD 加速） |
| `flume` | 高性能无界/有界 MPMC channel |
| `ringbuf` + `async-ringbuf` | 环形缓冲区（日志等） |

#### 路由 / 网络算法

| 依赖 | 作用 |
|------|------|
| `petgraph` | 图数据结构，实现 OSPF 路由算法 |
| `ordered_hash_map` | 有序 HashMap |
| `prefix-trie` | CIDR 前缀树，高效 IP 路由查找 |
| `cidr` | CIDR 地址/网段处理 |
| `hickory-client/server` | DNS 客户端/服务器（Magic DNS 功能） |
| `multimap` | 一对多 Map |

#### CLI / 配置

| 依赖 | 作用 |
|------|------|
| `clap` | 命令行参数解析（derive 模式） |
| `clap_complete` + `clap_complete_nushell` | Shell 补全脚本生成 |
| `toml` | TOML 配置文件读写 |
| `tabled` | 终端表格格式化输出 |
| `humansize` | 人类可读文件大小 |
| `terminal_size` | 终端窗口尺寸 |
| `unicode-width` | Unicode 字符宽度测量 |
| `indoc` | 缩进字符串字面量 |

#### 平台服务

| 依赖 | 平台 | 作用 |
|------|------|------|
| `service-manager` (fork) | 通用 | 系统服务安装/管理（Windows Service、systemd） |
| `windows-service` | Windows | Windows 服务 API |
| `dbus` | Linux | D-Bus 通信（DNS 配置等） |
| `resolv-conf` | Linux | `/etc/resolv.conf` 解析 |

#### 工具 / 基础设施

| 依赖 | 作用 |
|------|------|
| `tracing` + `tracing-subscriber` + `console-subscriber` | 结构化日志/追踪（支持 tokio-console 实时诊断） |
| `chrono` + `time` | 时间日期处理 |
| `uuid` | UUID v4 生成（设备/节点唯一标识） |
| `regex` | 正则表达式 |
| `rust-i18n` + `sys-locale` | 国际化多语言支持 |
| `machine-uid` | 获取机器唯一硬件 ID |
| `gethostname` | 获取主机名 |
| `mimalloc` / `tikv-jemallocator` | 高性能内存分配器（可选） |
| `rand` | 随机数生成 |
| `derive_builder` + `bon` | Builder 模式宏 |
| `derive_more` | 自动派生标准 trait |
| `strum` | 枚举增强宏 |
| `thiserror` | 错误类型派生 |
| `delegate` | 委托模式宏 |
| `paste` | 标识符拼接宏 |
| `auto_impl` | 自动为类型实现 trait |
| `version-compare` | 版本号比较（升级检测） |
| `shellexpand` | 路径中 `~` 展开 |
| `wildmatch` | 通配符匹配 |
| `once_cell` | 惰性初始化 |
| `itertools` | 迭代器扩展方法 |
| `guarden` | 作用域守卫 |
| `bitflags` | 位标志宏 |
| `humantime-serde` | 人类可读时间格式序列化 |
| `byteorder` | 字节序转换 |
| `encoding` | 字符编码转换（Windows GBK 等） |
| `git-version` | 编译期嵌入 Git 版本信息 |

#### 构建依赖

| 依赖 | 作用 |
|------|------|
| `prost-build` + `prost-wkt-build` | 编译 `.proto` → Rust 代码 |
| `prost-reflect-build` | 生成 protobuf 反射描述符 |
| `easytier-rpc-build` | 自定义 protobuf Service 生成器 |
| `tonic-build` | gRPC 服务生成 |
| `cfg_aliases` | 条件编译别名 |
| `thunk-rs` | Windows API 兼容层（支持 Win7） |
| `globwalk` | 文件遍历（i18n locale 文件检查） |
| `reqwest` + `zip` (Windows) | 下载并解压 protoc |

---

### `easytier-web`（Web 管理后台）

| 依赖 | 作用 |
|------|------|
| `easytier` | 引用核心包所有功能 |
| `axum` | HTTP Web 框架 |
| `axum-login` + `password-auth` | 用户登录认证 |
| `tower-sessions` + `tower-sessions-sqlx-store` | Session 管理（签名 Cookie + SQLite 存储） |
| `tower-http` | CORS、响应压缩中间件 |
| `sqlx` + `sea-orm` | SQLite 数据库驱动 + ORM |
| `maxminddb` | GeoIP 数据库（IP 地理位置查询） |
| `openidconnect` | OIDC / OAuth2 单点登录 |
| `rust-embed` + `image` + `rusttype` + `imageproc` | 嵌入前端资源 + 验证码图片生成 |
| `mimalloc` | 高性能内存分配器 |
| `reqwest` | HTTP 客户端 |

---

### `easytier-gui`（Tauri 桌面客户端）

| 依赖 | 作用 |
|------|------|
| `tauri` 2.7.0 | 跨平台桌面框架 |
| `easytier` | 核心 VPN 功能 |
| `tauri-plugin-shell` | 执行系统命令 |
| `tauri-plugin-process` | 进程管理 |
| `tauri-plugin-clipboard-manager` | 剪贴板 |
| `tauri-plugin-positioner` | 窗口定位 + 托盘图标 |
| `tauri-plugin-os` | 系统信息 |
| `tauri-plugin-single-instance` | 单实例运行 |
| `tauri-plugin-vpnservice` | 自定义 VPN 服务插件（Android） |
| `windows` (Windows) | Win32 Shell、窗口消息 |
| `libc` (Unix) | 系统调用 |
| `dunce` | 规范化 Windows 路径 |

---

### 附属包依赖

#### `easytier-ffi`（C 动态库）

| 依赖 | 作用 |
|------|------|
| `easytier` | 核心库 |
| `once_cell` | 全局状态惰性初始化 |
| `dashmap` | 并发 Map |
| `serde` + `serde_json` | JSON 序列化 |
| `uuid` | 标识符 |

> 编译为 `cdylib`（动态库），供 Swift、Kotlin 等语言通过 FFI 调用 EasyTier。

#### `easytier-android-jni`（Android 桥接）

| 依赖 | 作用 |
|------|------|
| `easytier` | 核心库 |
| `jni` | Java/Kotlin Native Interface |
| `android_logger` | Android logcat 日志输出 |

#### `easytier-uptime`（在线监控）

| 依赖 | 作用 |
|------|------|
| `easytier` | 核心库 |
| `axum` + `tower-http` | HTTP API 服务 |
| `sea-orm` + `sqlx` | SQLite 存储 |
| `jsonwebtoken` | JWT 认证 |
| `validator` | 数据验证 |
| `serde_yaml` + `toml` | 配置文件 |
| `mimalloc` | 内存分配器 |

---

## 架构概览

```
                         ┌─────────────────────┐
                         │   easytier-gui      │
                         │   (Tauri 桌面端)     │
                         └──────────┬──────────┘
                                    │ 调用
                         ┌──────────▼──────────┐
                         │   easytier-web       │
                         │   (Web 管理后台)      │
                         │   REST API + 前端     │
                         └──────────┬──────────┘
                                    │ 调用
┌────────────────────────┐  ┌───────▼───────────────┐
│   easytier-cli (CLI)   │  │  easytier-core (守护)  │
│   命令行管理工具         │  │  VPN 核心引擎          │
└──────────┬─────────────┘  └───────────┬───────────┘
           │                            │
           └──────────┬─────────────────┘
                      │ 内部 crate 共享
           ┌──────────▼──────────┐
           │   easytier (lib)    │
           │   核心库             │
           │                     │
           │  • TUN/TAP 虚拟网卡  │
           │  • 隧道协议         │
           │  │ WireGuard（默认） │
           │  │ QUIC             │
           │  │ WebSocket        │
           │  │ KCP              │
           │  │ FakeTCP          │
           │  • NAT 穿透         │
           │  │ STUN / UPnP      │
           │  │ NAT-PMP          │
           │  • 路由（OSPF）     │
           │  • Magic DNS        │
           │  • SOCKS5 代理      │
           │  • RPC 通信         │
           └─────────────────────┘
```

---

## 常见构建问题

### protoc not found

```
error: Could not find `protoc`. If `protoc` is installed...
```

**原因**: `prost-wkt-types` 传递依赖在编译时需要 protobuf 编译器。

**解决**:
1. 下载 https://github.com/protocolbuffers/protobuf/releases/download/v26.0-rc1/protoc-26.0-rc-1-win64.zip
2. 解压并设置环境变量: `set PROTOC=C:\path\to\protoc\bin\protoc.exe`
3. 重新构建: `cargo build -p easytier`

### 构建速度慢

- 将 `[profile.dev]` 中 `debug` 改为 `1`（已默认设置）
- 安装 `sccache`: `cargo install sccache --locked`
- 只构建需要的包: `cargo build -p easytier`
