# Secure DNS Server and AdBlocking

Currently, there are numerous open-source solutions implementing DNS and encrypted DNS. Each software, even with active development and a large user base, implements different functionalities and protocols. The following table presents a few examples of such projects. If one software meets our requirements, we can use it directly; otherwise, we can combine multiple solutions to achieve the desired functionality.

Generally, each of these programs allows listening on a specific port, receiving queries, and then forwarding (relaying) them elsewhere. Forwarding can be done either to a locally running service or to an external one.

| Software         | Input              | Output             | Filtering Rules | Recursive Resolver |
|------------------|--------------------|--------------------|-----------------|--------------------|
| Pi-hole          | DNS                | DNS                | yes             | -                  |
| AdGuard Home     | DNS, DoT, DoH, DoQ | DNS, DoT, DoH      | yes             | -                  |
| AdGuard dnsproxy | DNS, DoT, DoH, DoQ | DNS, DoT, DoH, DoQ | -               | -                  |
| CoreDNS          | DNS, DoT, DoH, DoQ | DNS, DoT           | -               | with plugins       |
| Knot-resolver    | DNS, DoT, DoH      | DNS, DoT           | yes             | yes                |

This document provides use cases and configuration examples for each of the listed projects. Combining them to achieve the required functionality is up to you.

## Possible Use Cases

Here are three hypothetical use cases for demonstration purposes. In reality, many other scenarios can be considered.

### Internal Secure DNS

I want to deploy ad and tracker blocking on my local network and hide my DNS communication from my ISP.

```plaintext
      +---------+
      | Client  |
      +---------+
           │
           │ DNS Query
           ▼
+--------------------------+
| DNS LAN Filtering Server |
+--------------------------+
           │
           │ DoH/DoT/DoQ
           ▼
+---------------------+
| DNS Upstream Server |
+---------------------+
```

To achieve this functionality, we can use:

- Only AdGuard Home
- Only Knot-resolver
- A combination of Pi-hole with AdGuard dnsproxy/CoreDNS/Knot-resolver

### External Secure DNS

I want to deploy ad and tracker blocking on my VPS and hide my DNS communication universally from anywhere.

```plaintext
      +---------+
      | Client  |
      +---------+
           │
           │ DoT / DoH / DoQ Query
           ▼
+----------------------------------+
| DNS Public IP Filtering Server   |
+----------------------------------+
           │
           │ DoH/DoT/DoQ
           ▼
+---------------------+
| DNS Upstream Server |
+---------------------+
```

To achieve this functionality, we can use:

- Only AdGuard Home
- Only Knot-resolver
- A combination of Pi-hole with AdGuard dnsproxy/CoreDNS/Knot-resolver
- A combination of Knot-resolver and AdGuard dnsproxy/CoreDNS if DoQ support is needed

### External Secure DNS Without Upstream Server

I want to deploy ad and tracker blocking on my VPS, hide my DNS communication universally from anywhere, and avoid sending my DNS queries to a third-party service (e.g., Google, Cloudflare).

```plaintext
      +---------+
      | Client  |
      +---------+
           │
           │ DoT / DoH / DoQ Query
           ▼
+-----------------------------------------------+
| DNS Public IP Filtering and Recursive Resolver|
+-----------------------------------------------+
```

To achieve this functionality, we can use:

- Only Knot-resolver
- A combination of Knot-resolver and AdGuard dnsproxy/CoreDNS if DoQ support is needed
- A combination of Pi-hole and Knot-resolver with AdGuard dnsproxy/CoreDNS if DoQ support is needed


## AdGuard Home

[AdGuard Home](https://github.com/AdguardTeam/AdGuardHome) is a DNS-based ad and tracker blocking server. It supports all DNS encryption protocols and can be used as a standalone solution.

### Installation

For installation, follow the guide available [here](https://adguard-dns.io/kb/adguard-home/getting-started/). The initial configuration is done via a web interface on port 3000.

### AdGuard Home with Podman

AdGuard Home can be deployed in a containerized environment using Podman. The following command runs it in a container:

```
podman run --name adguardhome \
-p 80:80/tcp \
-p 443:443/tcp \
-p 443:443/udp \
-p 3000:3000/tcp \
-p 853:853/tcp \
-p 784:784/udp \
-p 853:853/udp \
-p 8853:8853/udp \
--rm \
-d adguard/adguardhome
```

## AdGuard dnsproxy

[AdGuard dnsproxy](https://github.com/AdguardTeam/dnsproxy) is a lightweight DNS proxy supporting various encrypted DNS protocols. It does not include filtering but works well in combination with other solutions like Pi-hole.

### Installing AdGuard dnsproxy

AdGuard dnsproxy is written in Go, so having Go installed is a prerequisite.

```
git clone https://github.com/AdguardTeam/dnsproxy.git
cd dnsproxy
make build
```

### Using AdGuard dnsproxy

An example of running a server (`-l` for listening) and forwarding requests (`-u` for upstream). The upstream server can be DNS, DoT, DoH, or DoQ, depending on the specified URL. More configuration options are available [here](https://github.com/AdguardTeam/dnsproxy).

```
# DoH server example
./dnsproxy -l <IP_LISTEN> --https-port=443 --tls-crt=example.crt --tls-key=example.key -u <UPSTREAM_DNS_SERVER>

# Similar for DoT with --tls-port and DoQ with --quic-port
```

## Pi-hole

[Pi-hole](https://github.com/pi-hole/pi-hole) is a popular DNS-based ad-blocking solution. It does not support encrypted DNS natively, so it needs to be paired with AdGuard dnsproxy, CoreDNS, or Knot-resolver.

```
git clone --depth 1 https://github.com/pi-hole/pi-hole.git pihole
cd pihole/automated\ install/

# Double-check the source and content of the installation script before installation
sudo bash basic-install.sh
```

A configuration wizard will follow in the terminal.

### Pi-hole Podman
Another way to run Pi-hole is in a containerized form, for example, using Podman. You can use the following example. A link to the Git repository is [here](https://github.com/pi-hole/docker-pi-hole).

```
podman run --name=pihole \
-e TZ=Europe/Prague \
-e FTLCONF_webserver_api_password=admin \
-p 80:80/tcp \
-p 53:53/tcp \
-p 53:53/udp \
--rm \
pihole/pihole
```

## CoreDNS

The [CoreDNS](https://github.com/coredns/coredns) is a flexible DNS server written in Go. It supports DNS encryption through plugins but lacks built-in filtering capabilities, making it ideal to use alongside Pi-hole.

### CoreDNS Installation

CoreDNS is written in Go, so having Go support installed is a prerequisite.

```
# Clone CoreDNS
git clone https://github.com/coredns/coredns
cd coredns

# Tidy modules
go mod tidy

# Compile
go build
```

### CoreDNS Configuration

We will configure CoreDNS as a relay supporting DNS resolution via DoT, DoH, and DoQ. The server will accept requests using these protocols and then forward them to the `8.8.8.8` server on port `53`. This endpoint can be replaced with your own server running locally, such as Pi-hole, AdGuard Home, or any other DNS server. Some of these servers already support DoH or DoT natively, so you may be able to skip CoreDNS if their functionality is sufficient for your needs.

To configure this behavior, create a `corefile` where you can inspire with following configuration.

```
# DNS endpoint
. {
    bind <INTERFACE>
    forward . <IP_DNS_SERVER>:<PORT> {
        prefer_udp
    }
}

# DoT endpoint
tls://. {
    bind <INTERFACE>
    tls cert.pem key.pem
    forward . <IP_DNS_SERVER>:<PORT> {
        prefer_udp
    }
}

# DoH endpoint
https://. {
    bind <INTERFACE>
    tls cert.pem privkey.pem
    forward . <IP_DNS_SERVER>:<PORT> {
        prefer_udp
    }
}

# QUIC endpoint
quic://. {
    bind <INTERFACE>
    tls cert.pem key.pem
    forward . <IP_DNS_SERVER>:<PORT> {
        prefer_udp
    }
}
```

The `IP_DNS_SERVER` can be set to an upstream DNS server or a local DNS server like Pi-hole running on `localhost:port`. The `INTERFACE` should be set to a WAN interface that you want to expose.

Additionally, you can add another block to create a local endpoint through which encrypted DNS queries can be sent to the upstream DNS server using DoT. This can be useful for configuring a filtering server like Pi-hole, where this endpoint can be set as the upstream server.

```
. {
    bind lo
    forward . tls://<DoT_SERVER_IP> {
       tls_servername <DoT_SERVER_DOMAIN_NAME>
       health_check 5s
    }
}
```

For `DoT_SERVER_IP`, you can use `9.9.9.9` and for the domain, `dns.quad9.net`.

### Running CoreDNS

To start CoreDNS with the previously created `corefile`:

```
sudo ./coredns -conf corefile
```

## Knot Resolver

[Knot Resolver](https://www.knot-resolver.cz) is an advanced recursive DNS resolver developed by CZ.NIC. It provides high performance and supports encrypted DNS protocols, making it a great choice for standalone or combined use cases. Its configuration is somewhat more complex, primarily utilizing the Lua scripting language.


### Knot Resolver Installation

You can follow the well-structured documentation [here](https://knot-resolver.readthedocs.io/en/stable/index.html) for installation. Knot Resolver provides pre-built packages that can be installed via Linux package managers.

### Knot Resolver Configuration

The resolver configuration is done in Lua. The following configuration snippet shows a basic setup for a DNS server that accepts DNS, DoT, and DoH queries and forwards them to the Quad9 server using DoT. The configuration also supports blocklists in RPZ format. You can find many blocklists on the internet, commercial and free (one example of blocklists you can find in this git [repo](https://github.com/hagezi/dns-blocklists)). To enable this functionality, replace the existing configuration in `/etc/knot-resolver/kresd.conf` and start the service.

```
net.listen('0.0.0.0', 53, { kind = 'dns' })
net.listen('0.0.0.0', 853, { kind = 'tls' })
net.listen('0.0.0.0', 443, { kind = 'doh2' })

-- Specify path to TLS certificates - if not provided, self-signed certificates are used
net.tls("/mnt/fullchain.pem", "/mnt/privkey.pem")

cache.size = 100 * MB

-- Apply RPZ for all clients, default rule is DENY
policy.add(policy.rpz(policy.DENY, '/mnt/popupads.txt'))

-- Forward DNS queries over DoT to the specified DoT server
policy.TLS_FORWARD({
    {'9.9.9.9', hostname='dns.quad9.net'}})
```

In this case, the requests are forwarded to the Quad9 upstream resolver using DoT. When removing last few lines refering to the forwarding policy will enable recursive resolver functionality instead of forwarding the queries to third party resolver.

### Knot Resolver Podman

Knot Resolver has a pre-built container image that can be used immediately and can be found [here](https://hub.docker.com/r/cznic/knot-resolver). For configuration, you can use the same `kresd.conf` file as above, but it needs to be mapped into the container, as shown in the following example.

```
podman run --name=knot \
-v $(pwd)/kresd.conf:/etc/knot-resolver/kresd.conf \
-v $(pwd)/data:/mnt \
-p 53:53 \
-p 443:443 \
-p 853:853 \
--rm \
-Pit \
cznic/knot-resolver
```
The documentation say that it can be configured with `.yaml` file. However, the `.yaml` configuration did not have any effect on the resolver configuration running in the container. But, the configuration with `kresd.conf` works.


## Firewall Configuration

To allow external access, firewall rules need to be adjusted. Here’s how to enable specific services in `firewalld`:

```
sudo firewall-cmd --zone=public --add-port=53/udp # DNS
sudo firewall-cmd --zone=public --add-port=853/tcp # DoT
sudo firewall-cmd --zone=public --add-port=853/udp # DoQ
sudo firewall-cmd --zone=public --add-service=https # DoH
```

This setting will not persist after a reboot unless the `--permanent` flag is added.

## Functionality Testing

To verify that the server is functioning correctly, we can use the `dig` tool, which supports DoT and DoH queries in newer versions.

Query using DoT:

```
dig +tls @<IP_DOT_ENDPOINT> fit.vutbr.cz
```

Query using DoH:

```
dig +https @<IP_DOH_ENDPOINT> fit.vutbr.cz
```

## Configuring DoH Secure DNS in a Browser

The setting for DoH in browsers is often labeled as "Secure DNS." For example, in Firefox, navigate to `about:preferences#privacy`.

Here, you can enable DoH with stricter protection and specify a custom DoH server.

```
https://<domain>:<port>/dns-query
```

