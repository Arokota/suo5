# PHP

Environment requirement: PHP 5.6+

The table below lists the versions and modes confirmed to work in CI testing:

| Runtime Environment         | Auto-detect | Full-duplex | Half-duplex | Short-connection |
|:----------------------------|:-----------:|:-----------:|:-----------:|:----------------:|
| PHP-Nginx (5.6–8.4)         |      ✓      |      ✗      |      ✓      |        ✓         |
| PHP-Apache (5.6–8.4)        |      ✓      |      ✗      |      ✗      |        ✓         |

> Under Apache, it is currently not possible to support half-duplex because a streaming downstream channel cannot be established.

## Required Reading Before Use

Most PHP deployments run via FastCGI — for example, Nginx + PHP-FPM or Apache + mod_fcgid. FastCGI has a known issue: when a script finishes executing, it automatically cleans up all resources created during execution, including any sockets. For a proxy, however, remote sockets must not be forcibly closed.

To work around this, Suo5 keeps one Worker occupied per connection for the entire lifetime of that connection, releasing the Worker only when the connection closes. **While a Worker is occupied it cannot serve any other PHP request. This means that if the target has a small number of configured Workers and Suo5 holds many connections simultaneously, the target will become blocked and unresponsive until connections time out and release — so you must check the target's Worker count before deciding whether to use Suo5.**

When Workers are exhausted, PHP-FPM will log warnings similar to the following, at which point both Suo5 connections and normal requests will be blocked:

```log
WARNING: [pool www] server reached pm.max_children setting (5), consider raising it
```

This value is controlled by the `pm.max_children` setting in the PHP-FPM configuration file, for example in `/etc/php/7.4/fpm/pool.d/www.conf`:

```ini
; The number of child processes to be created when pm is set to 'static' and the
; maximum number of child processes when pm is set to 'dynamic' or 'ondemand'.
; This value sets the limit on the number of simultaneous requests that will be
; served. Equivalent to the ApacheMaxClients directive with mpm_prefork.
; Equivalent to the PHP_FCGI_CHILDREN environment variable in the original PHP
; CGI. The below defaults are based on a server without much resources. Don't
; forget to tweak pm.* to fit your needs.
; Note: Used when pm is set to 'static', 'dynamic' or 'ondemand'
; Note: This value is mandatory.
pm = dynamic
pm.max_children = 5
```

With such a small pool, the target is essentially unusable — the first four connections will be smooth, but the fifth will stall. In this situation, do not use Suo5. You can, of course, try manually editing the configuration to increase `pm.max_children` and then restarting PHP-FPM.
