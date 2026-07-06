<h1 align="center">Suo5</h1>

<p align="center">High-Performance HTTP Forward Proxy Tool</p>

<div align="center">

![Workflow Status](https://img.shields.io/github/actions/workflow/status/zema1/suo5/release.yml?label=release&style=flat-square)
![Workflow Status](https://img.shields.io/github/actions/workflow/status/zema1/suo5/test.yml?label=test&style=flat-square)
![Latest release](https://img.shields.io/github/v/release/zema1/suo5?label=latest&style=flat-square)
![License](https://img.shields.io/github/license/zema1/suo5?style=flat-square)

</div>


![experience](./tests/img/suo5.gif)


Suo5 is a battle-tested, high-performance HTTP forward proxy tool, continuously refined to solve one specific need: stable forward proxying in environments without direct internet access.

> [!WARNING]
> This tool is intended solely for authorized security testing, vulnerability assessment, and security auditing by security researchers, network administrators, and related technical personnel. Using this tool to conduct any unauthorized network attacks or penetration testing is illegal, and users bear full legal responsibility for any such actions.

## Key Features

- **Excellent Transfer Performance**
    - Full-duplex: Uses bidirectional Chunked-Encoding to achieve two-way communication over a single connection, with transfer performance approaching FRP
    - Half-duplex: Implemented with a persistent downstream connection and short-lived upstream connections, maintaining good performance even behind Nginx reverse proxies
    - Short-connection: Both upstream and downstream use short connections, suitable for multi-layer reverse proxies and strict long-connection-restricted environments, serving as a fallback option
- **Good Server-Side Compatibility**
    - Java supports mainstream middleware including Tomcat, WebLogic, JBoss, and Resin; full support for JDK 6 through JDK 2x
    - .NET supports all .NET Framework versions (>=2.0) under IIS
    - PHP supports Nginx/Apache server environments; full support for PHP 5.6 through PHP 8.x
- **Complex Network Environment Support**
    - Stable connections through one, two, or multiple layers of reverse proxies
    - Load-balancing support via traffic forwarding and request retries
    - Upstream proxy configuration support (HTTP/SOCKS5)
- **Stable and Reliable Engineering**
    - Correct and reliable connection control, concurrency management, keepalive heartbeats, and automatic reconnection on failure
    - Comprehensive unit and integration tests to ensure quality

## Quick Start

### 1. Download the Client

Go to [Releases](https://github.com/zema1/suo5/releases) and download the binary for your platform:

- `suo5-gui-*` — Graphical interface version (recommended)
- `suo5-cli-*` — Command-line version

Supported platforms: Windows, macOS (Intel/Apple Silicon), Linux

### 2. Deploy the Server-Side Script

Upload the appropriate server-side file from the [assets](./assets/) directory to the target server and confirm it executes correctly.

For Java targets, it is recommended to use the [MemshellParty](https://github.com/ReaJason/MemShellParty) project to generate and inject a memory shell.

### 3. Connect to the Server

Suo5 has been heavily optimized for `auto` mode (the default). In most cases you do not need complex parameter configuration — simply use `-t` to specify the server URL, and the client will automatically detect the supported communication mode and start the local proxy:

```bash
$ ./suo5 -t http://target.com/suo5.jsp
...
[INFO] 14:28 connecting to target http://target.com/suo5.jsp
[INFO] 14:28 preferred connection mode: half
[INFO] 14:28 handshake success, using session id 05q21upecl90yccl
[INFO] 14:28 suo5 is going to work on half mode
[INFO] 14:28 starting tunnel at 127.0.0.1:1111
[INFO] 14:28 creating a test connection to the remote target
[INFO] 14:28 start connection to 127.0.0.1:0
[INFO] 14:28 successfully connected to 127.0.0.1:0
[INFO] 14:28 connection closed, 127.0.0.1:0
[INFO] 14:28 congratulations! everything works fine
```

After a successful connection, a SOCKS5 proxy service will be started locally at `127.0.0.1:1111`. Traffic routed through this proxy will be forwarded out through the remote server.

```
curl -x socks5h://127.0.0.1:1111 http://internal.target.com
```

For real engagements it is recommended to pair this with [Proxifier](https://www.proxifier.com/) to route specific application traffic through the proxy.

## Client

The GUI version is built on [Wails](https://github.com/wailsapp/wails) and supports Windows, macOS, and Linux. It has been heavily optimized for everyday use, with a clean and easy-to-understand interface. Most users are recommended to use this version.

> This implementation depends on the system's Webview framework. Windows 11 and macOS include this component by default; on other systems a prompt will appear asking you to allow the download and installation — the GUI cannot function without it.

<img src="tests/img/gui.jpg" style="max-width: 800px;"  alt="gui.jpg"/>

The CLI version is suitable for users who prefer command-line operation or need to run the tool on a server.

```bash
$ ./suo5 -h

USAGE:
   suo5 [global options] command [command options]

GLOBAL OPTIONS:
   --config value, -c value                                               the filepath for json config file
   --target value, -t value                                               the remote server url, ex: http://localhost:8080/suo5.jsp
   --listen value, -l value                                               listen address of socks5 server (default: "127.0.0.1:1111")
   --method value, -m value                                               http request method (default: "POST")
   --redirect value, -r value                                             redirect to the url if host not matched, used to bypass load balance
   --auth value                                                           socks5 creds, username:password, leave empty to auto generate
   --mode value                                                           connection mode, choices are auto, full, half, classic (default: "auto")
   --header value, -H value [ --header value, -H value ]                  use extra header, ex -H 'Cookie: abc'
   --ua value                                                             shortcut to set the request User-Agent
   --timeout value                                                        request timeout in seconds (default: 5)
   --max-body-size value, -S value                                        request max body size (default: 524288)
   --retry value                                                          request retry (default: 1)
   --classic-poll-qps value, --qps value                                  request poll qps, only used in classic mode (default: 6)
   --classic-poll-interval value, --qi value                              request poll interval in milliseconds, only used in classic mode (default: 200)
   --proxy value [ --proxy value ]                                        set upstream proxy, support socks5/http(s), eg: socks5://127.0.0.1:7890
   --debug, -d                                                            debug the traffic, print more details (default: false)
   --no-heartbeat, --nh                                                   disable heartbeat to the remote server which will send data every 5s (default: false)
   --no-gzip, --ng                                                        disable gzip compression, which will improve compatibility with some old servers (default: false)
   --jar                                                                  enable cookiejar (default: false)
   --no-browser-headers, --nb                                             disable browser headers, which will not send Accept, Accept-Encoding, etc. (default: false)
   --exclude-domain value, -E value [ --exclude-domain value, -E value ]  exclude certain domain name for proxy, ex -E 'portswigger.net'
   --exclude-domain-file value, --ef value                                exclude certain domains for proxy in a file, one domain per line
   --forward value, -f value                                              forward target address, enable forward mode when specified
   --help, -h                                                             show help
   --version, -v                                                          print the version
```

## Transport Mode Comparison

Suo5 provides four transport modes to accommodate different network environments and middleware restrictions:

|    Mode    | Mechanism                                          | Latency | Throughput | Use Case                                          |
|:----------:|:--------------------------------------------------|:-------:|:----------:|:--------------------------------------------------|
| **Auto**   | Automatically detects and selects the best mode   |    -    |     -      | Default recommendation, suitable for most cases  |
| **Full**   | Bidirectional Chunked-Encoding, single-connection | Minimal |  Maximum   | Direct connections or simple reverse proxies, best performance |
| **Half**   | Persistent downstream + short-lived upstream      |   Low   |    High    | Nginx reverse proxy, some WAF scenarios           |
| **Classic**| Short connections + polling for both directions   | Medium  |   Medium   | Multi-layer reverse proxy, strict long-connection-restricted environments |

## Usage Guide

For clarity, all examples in the guide use the CLI version; the GUI version has identical functionality and is even easier to use.

### Basic Usage

```bash
# Automatically detect the best transport mode
./suo5 -t https://target.com/suo5.jsp

# Specify HTTP request method as GET (default is POST)
./suo5 -m GET -t https://target.com/suo5.jsp

# Change the SOCKS5 listen address and port, and set authentication.
# Default listen: 127.0.0.1:1111, no authentication
./suo5 -t https://target.com/suo5.jsp -l 0.0.0.0:7788 --auth user:pass123

# Set an upstream proxy
# Important! Only classic (short-connection) mode supports packet capture in Burp;
# other modes use long connections which cause Burp to malfunction
./suo5 -t https://target.com/suo5.jsp --proxy socks5://127.0.0.1:7890
./suo5 -t https://target.com/suo5.jsp --proxy http://127.0.0.1:8080
```

### Load-Balancing Scenarios

When the target uses load balancing, deploy the server-side script on all backend nodes and specify a redirect URL:

```bash
./suo5 -t https://target.com/suo5.jsp -r http://172.0.3.2/suo5.jsp
```

How it works: the client checks whether the IP in the `-r` URL matches a network interface IP on the server; if not, it forwards the request to that URL.

### Domain Filtering

Prevent specific domains from going through the proxy:

```bash
# Specify domains directly
./suo5 -t https://target.com/suo5.jsp -E example.com -E google.com

# Use a domain list file (one domain per line)
./suo5 -t https://target.com/suo5.jsp -ef ./excludes.txt
```

> **Note**: Make sure proxy requests contain domain names rather than IPs. Use the `socks5h://` protocol to have DNS resolution happen on the proxy side:
> ```bash
> curl -x socks5h://127.0.0.1:1111 https://example.com
> ```

### Port Forwarding Mode

Forward a TCP port directly (non-SOCKS5 mode):

```bash
# Forward local port 1111 to MySQL on the target's internal network
./suo5 -t https://target.com/suo5.jsp -f 172.16.0.10:3306
```

### Enabling Cookie Jar

Maintain session cookies — some server-side scripts may require this:

```bash
./suo5 -t https://target.com/suo5.jsp --jar
```

### Using a Configuration File

Parameters can be managed via a JSON configuration file. The GUI and CLI share the same configuration format:

```json
{
  "method": "POST",
  "listen": "127.0.0.1:1111",
  "target": "https://target.com/suo5.jsp",
  "no_auth": true,
  "username": "",
  "password": "",
  "mode": "auto",
  "buffer_size": 327680,
  "timeout": 10,
  "debug": false,
  "upstream_proxy": "",
  "redirect_url": "",
  "raw_header": [
    "User-Agent: Mozilla/5.0 (Linux; Android 6.0; Nexus 5 Build/MRA58N) AppleWebKit/537.36"
  ],
  "disable_heartbeat": false,
  "disable_gzip": false,
  "disable_cookiejar": true,
  "exclude_domain": null
}
```

Using the configuration file:

```bash
# Load config in CLI
./suo5 -c config.json

# GUI can import/export config through the interface
```

## FAQ

**Q: Password / Authentication**

The `--auth` parameter sets authentication for the **local SOCKS5 proxy**, in `username:password` format. This prevents unauthorized use of the local proxy and has nothing to do with the server-side script.

```bash
# Set SOCKS5 authentication
./suo5 -t https://target.com/suo5.jsp --auth admin:P@ssw0rd

# Include credentials when using the proxy
curl -x socks5h://admin:P@ssw0rd@127.0.0.1:1111 http://internal.com
```

The server-side scripts do not include built-in password protection. To protect the server side, it is recommended to:

- Rename the server-side file and change its path
- Implement access control using the rules built into your memory shell loader

**Q: How do I capture traffic in Burp for debugging?**

Only **classic (short-connection) mode** supports packet capture in Burp; the long connections used by other modes prevent Burp from processing them correctly:

```bash
./suo5 -t https://target.com/suo5.jsp --mode classic --proxy http://127.0.0.1:8080
```

**Q: How do I choose a transport mode?**

The default `auto` mode is recommended — the client will automatically detect the best mode. If auto-detection is inaccurate, you can specify manually:

- Direct connection or simple reverse proxy → `--mode full`
- Nginx reverse proxy → `--mode half`
- Multi-layer reverse proxy / CDN / strict environment → `--mode classic`

## Reference Projects

- [Chunk-Proxy](https://github.com/BeichenDream/Chunk-Proxy)
- [Neo-reGeorg](https://github.com/L-codes/Neo-reGeorg)
