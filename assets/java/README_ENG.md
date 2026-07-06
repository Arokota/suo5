# Java

It is recommended to use the [MemshellParty](https://github.com/ReaJason/MemShellParty) project to generate and inject memory shells.

Environment requirement: Java 6 or later.

The table below lists the versions confirmed to work in CI testing. In practice, the vast majority of middleware is supported as long as it implements the Java Servlet specification.

| Middleware             | Auto-detect | Full-duplex | Half-duplex | Short-connection |
|:-----------------------|:-----------:|:-----------:|:-----------:|:----------------:|
| Tomcat (4.1–10)        |      ✓      |      ✓      |      ✓      |        ✓         |
| Jetty (9.4–11.0)       |      ✓      |      ✓      |      ✓      |        ✓         |
| Resin (3.1–4.0)        |      ✓      |      ✓      |      ✓      |        ✓         |
| JBoss (4–7, EAP-7)     |      ✓      |      ✓      |      ✓      |        ✓         |
| WebSphere              |      ✓      |      ✓      |      ✓      |        ✓         |
| WebLogic (10.3–14.1)   |      ✓      |      ✓      |      ✓      |        ✓         |
| TongWeb (6)            |      ✓      |      ✓      |      ✓      |        ✓         |

Middleware not currently planned for support:

- Netty
- Spring WebFlux

The main reasons are that these are relatively uncommon and require dedicated effort to adapt due to their non-standard programming models. If you believe support for these is important, please open an issue explaining your reasoning and it will be considered.
