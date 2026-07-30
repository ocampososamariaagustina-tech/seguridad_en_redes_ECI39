# Project

## Assignment

Design a small office/home network (SOHO) with a few essential services that would be adequately secured. This involves following individual tasks:

0a. Optionally deploy router with NAT 
0b. Optionally secure network (LAN and/or WLAN) 
1. Deploy reverse proxy 
2. Deploy DNS server with filtering functionality 
3. Deploy mail server with spam protection 
4. Deploy **at least three** useful web applications 
5. Deploy VPN server 
6. Deploy AAA server 
7. Secure deployed services 
8. Document and test deployment

This is the conceptual network topology, but deviations are allowed (e.g., such as IP addressing or the presence of services on dedicated/bundled equipment).

![Topologie](./IBS-project.png)

**You can decide how you want to build your SOHO** - physical, virtual or a combination.
If you use virtualisation, you can decide which technologies to use - containers (e.g. Docker, LXC, Podman) vs. VMs (e.g. Virtual Box, VMWare, Qemu).

**You are also free to choose the services** (i.e. which VPN implementation to use) **and how to configure them.** 
There are no hard and fast requirements, but the result of each task should be something you can use. 

That said, the following subsections should at least provide some guidance, especially when considering a fully virtual SOHO installation.

If you have problems with NATed IP connectivity due to not having public IP address, please, check following technologies:

* [Cloudflare Tunnel](https://developers.cloudflare.com/cloudflare-one/connections/connect-apps/)
* [NGROK](https://ngrok.com/docs/)
* [Tailscale Funnel](https://tailscale.com/kb/1223/funnel/)

### Ad deploying router
Use real-life physical router with management capabilities (e.g., ASUS, TPlink) or virtualized one.

Potential implementations:
* [OpenWRT](https://openwrt.org/docs/guide-user/virtualization/qemu) - Open source firmware for routers, runs in QEMU
* [Mikrotik CHR](https://help.mikrotik.com/docs/spaces/ROS/pages/18350234/Cloud+Hosted+Router+CHR) - Cloud Hosted Router (free tier limited to 1Mbit)
* [RaspAp](https://raspap.com/#quick) - Turn Raspberry Pi into a WiFi router with web UI
* [VyOS](https://vyos.io/) - Debian-based network OS with CLI configuration
* [pfSense](https://www.pfsense.org/) - FreeBSD-based firewall/router with web interface
* [OPNsense](https://opnsense.org/) - Fork of pfSense with modern UI

What could be checked:
* NAT with port-forwarding correctly working for exposed services.
* Internal hosts can access internet through router.

### Ad deploying reverse proxy
Potential technologies:
* Reverse proxy, 2025. Wikipedia. Online. Available from: https://en.wikipedia.org/w/index.php?title=Reverse_proxy&oldid=1276699736 [Accessed 27 February 2025]. 
* What is a reverse proxy? | Proxy servers explained, [no date]. Online. Available from: https://www.cloudflare.com/learning/cdn/glossary/reverse-proxy/ [Accessed 27 February 2025]. 

Potential implementations:
* [Nginx reverse proxy](https://docs.nginx.com/nginx/admin-guide/web-server/reverse-proxy/) - Industry standard, highly configurable
* [Caddy](https://caddyserver.com/docs/quick-starts/reverse-proxy) - Easiest setup, automatic HTTPS built-in
* [Traefik](https://doc.traefik.io/traefik/getting-started/quick-start/) - Cloud-native, best for Docker environments
* [Nginx Proxy Manager](https://nginxproxymanager.com/) - Web UI for Nginx, beginner-friendly
* [HAProxy](http://www.haproxy.org/) - High-performance load balancer and reverse proxy

Certificate management (for TLS/SSL):
* [Certbot](https://certbot.eff.org/) - Let's Encrypt client for certificates
* [acme.sh](https://github.com/acmesh-official/acme.sh) - Pure shell ACME client

What will be checked:
* Reverse proxy actually proxying traffic to web server with useful application and other services with web-based management.
* bonus = TLS/SSL leveraging Let's Encrypt for real domain rather than self-signed `mydomain.local`

### Ad deploying DNS server
Potential technologies:
* RFC 1035: Domain names - implementation and specification, 1987. Online. Request for Comments. Internet Engineering Task Force. [Accessed 27 February 2025]. 
* HOFFMAN, Paul E., 2023. RFC 9364: DNS Security Extensions (DNSSEC). Online. Request for Comments. Internet Engineering Task Force. [Accessed 27 February 2025]. 

Potential implementations:
* [AdGuard](https://adguard.com/)
* [PiHole](https://pi-hole.net/)
* [CoreDNS](https://coredns.io/)
* [Knot Resolver](https://www.knot-resolver.cz/)
* [BIND](https://www.isc.org/bind/)
* [Knot](https://www.knot-dns.cz/)

What will be checked:
* Zone/Config file containing configuration.
* Blacklisting of a random domain.
* Scrubbing of all DNS traffic from potential malware sites.
* Correct resolution of records on this authoritative server using `dig`.

### Ad deploying mail server
Potential technologies:
* CRISPIN, Mark, 2003. RFC 3501: INTERNET MESSAGE ACCESS PROTOCOL - VERSION 4rev1. Online. Request for Comments. Internet Engineering Task Force. [Accessed 27 February 2025]. 
* KITTERMAN, Scott, 2014. RFC 7208: Sender Policy Framework (SPF) for Authorizing Use of Domains in Email, Version 1. Online. Request for Comments. Internet Engineering Task Force. [Accessed 27 February 2025]. 
* KLENSIN, John C., 2008. RFC 5321: Simple Mail Transfer Protocol. Online. Request for Comments. Internet Engineering Task Force. [Accessed 27 February 2025]. 
* KUCHERAWY, Murray, CROCKER, Dave and HANSEN, Tony, 2011. RFC 6376: DomainKeys Identified Mail (DKIM) Signatures. Online. Request for Comments. Internet Engineering Task Force. [Accessed 27 February 2025]. 
* KUCHERAWY, Murray and ZWICKY, Elizabeth, 2015. RFC 7489: Domain-based Message Authentication, Reporting, and Conformance (DMARC). Online. Request for Comments. Internet Engineering Task Force. [Accessed 27 February 2025]. 

Potential implementations:
* [curated list](https://forwardemail.net/en/blog/open-source/linux-email-server)
* [Docker-Mailserver](https://docker-mailserver.github.io/docker-mailserver/latest/)
* [MeTA1](http://www.meta1.org/)
* [Mailu](https://mailu.io/2024.06/)
* [MailCow](https://mailcow.email/)

What will be checked:
* Mail client is able to send mail via this email through SMTP.
* Mail client is able to read mail via this email through IMAP.
* bonus = protect mail domain against rogue mail servers
* bonus = protect mail domain against spoofed emails
* bonus = obtain reports from other mail servers

### Ad deploying at least two useful web applications

| Open-Source Project | Project Link | Description |
|---|---|---|
| CryptPad | https://cryptpad.org | End-to-end encrypted collaboration suite (docs, spreadsheets, forms) |
| Lufi | https://framagit.org/fiat-tux/hat-softwares/lufi | E2E encrypted file sharing up to 5 GB |
| Element / Matrix | https://element.io | Encrypted chat via Matrix protocol |
| BigBlueButton | https://bigbluebutton.org | Video conferencing and e-learning without user tracking |
| Framadate | https://framadate.org | Scheduling helper, alternative to Doodle |
| SearXNG | https://github.com/searxng/searxng | Private search engine aggregating multiple sources |
| Vaultwarden | https://github.com/dani-garcia/vaultwarden | Password manager, compatible with Bitwarden apps |
| PrivateBin | https://privatebin.info | Encrypted text sharing with self-destruct after reading |
| Forgejo | https://forgejo.org | Git repository hosting, GitHub alternative |
| Shlink | https://shlink.io | URL shortener without user tracking |
| Mastodon | https://joinmastodon.org | Decentralized social network |
| HedgeDoc | https://hedgedoc.org | Collaborative Markdown editor |
| PeerTube | https://joinpeertube.org | Video sharing, YouTube alternative |
| Etherpad | https://etherpad.org | Collaborative plain-text editing |
| Nextcloud | https://nextcloud.com | Self-hosted file sync, sharing, and collaboration platform |
| Owncloud | https://owncloud.com | Self-hosted file sharing and sync, Nextcloud predecessor |
| Immich | https://immich.app | Google Photos alternative for self-hosted photo and video management |
| Jellyfin | https://jellyfin.org | Media server for movies, music, and TV shows, Plex alternative |
| Memos | https://usememos.com | Lightweight, Twitter-like note-taking and knowledge system |
| SiYuan | https://b3log.org/siyuan/en | Local-first knowledge management and note-taking system |
| Paperless-ngx | https://docs.paperless-ngx.com | Scan, index, and archive physical documents digitally |
| n8n | https://n8n.io | Workflow automation tool, Zapier/Make alternative |
| Activepieces | https://www.activepieces.com | No-code automation builder, open-source Zapier alternative |
| Coolify | https://coolify.io | Self-hosted PaaS to manage apps, DBs, and services, Heroku alternative |
| Uptime Kuma | https://github.com/louislam/uptime-kuma | Beautiful uptime monitoring and status page tool |
| Beszel | https://github.com/henrygd/beszel | Lightweight server monitoring with Docker stats and alerts |
| Dozzle | https://github.com/amir20/dozzle | Real-time Docker container log viewer |
| Linkwarden | https://github.com/linkwarden/linkwarden | Bookmark manager with page archiving so links never go dead |
| FreshRSS | https://freshrss.org | Self-hosted RSS feed aggregator, Google Reader alternative |
| Karakeep | https://github.com/karakeep-app/karakeep | Bookmark and read-it-later app with AI tagging |
| Wallos | https://github.com/ellite/Wallos | Personal subscription and expense tracker |
| Firefly III | https://firefly-iii.org | Full personal finance manager and budgeting tool |


### Ad deploying VPN server
Potential technologies:
* FRANKEL, Sheila and KRISHNAN, Suresh, 2011. RFC 6071: IP Security (IPsec) and Internet Key Exchange (IKE) Document Roadmap. Online. Request for Comments. Internet Engineering Task Force. [Accessed 27 February 2025]. 
* VALENCIA, Anew J., ZORN, Glen, PALTER, William, PALL, Gurdeep-Singh, TOWNSLEY, Mark and RUBENS, Allan, 1999. RFC 2661: Layer Two Tunneling Protocol “L2TP”. Online. Request for Comments. Internet Engineering Task Force. [Accessed 27 February 2025]. 

Potential implementations:
* [OpenVPN](https://openvpn.net/)
* [Wireguard](https://www.wireguard.com/)
* [HeadScale](https://headscale.net/stable/)
* [TailScale](https://tailscale.com/)
* [NetBird](https://netbird.io/)

What will be checked:
* Client will be able to connect to the VPN and reach the rest of SOHO as internal host.

### Ad deploying AAA server
Potential technologies:
* NELSON, David B. and DEKOK, Alan, 2007. RFC 5080: Common Remote Authentication Dial In User Service (RADIUS) Implementation Issues and Suggested Fixes. Online. Request for Comments. Internet Engineering Task Force. [Accessed 27 February 2025]. 
* RUBENS, Allan, RIGNEY, Carl, WILLENS, Steve and SIMPSON, William A., 2000. RFC 2865: Remote Authentication Dial In User Service (RADIUS). Online. Request for Comments. Internet Engineering Task Force. [Accessed 27 February 2025]. 
* SERMERSHEIM, Jim, 2006. RFC 4511: Lightweight Directory Access Protocol (LDAP): The Protocol. Online. Request for Comments. Internet Engineering Task Force. [Accessed 27 February 2025]. 
* HARDT, Dick, 2012. RFC 6749: The OAuth 2.0 Authorization Framework. Online. Request for Comments. Internet Engineering Task Force. [Accessed 27 February 2025]. 
* JONES, Michael B., BRADLEY, John and SAKIMURA, Nat, 2015. RFC 7519: JSON Web Token (JWT). Online. Request for Comments. Internet Engineering Task Force. [Accessed 27 February 2025]. 

Potential implementations:
* [OpenLDAP](https://www.openldap.org/)
* [FreeRADIUS](https://www.freeradius.org/rfc/)
* [Authentik](https://goauthentik.io/)

What will be checked:
* Some available service or network/remote access will be authenticated and authorized via AAA.

### Ad securing network
What could be checked:
* Router can be managed via SSH.
* WiFi uses safe password and suitable WPA version.

### Ad securing services
Potential technologies:
* [SSH key login explained](https://www.ssh.com/academy/ssh/public-key-authentication)

Potential implementations:
* [Fail2ban](https://github.com/fail2ban/fail2ban)

What will be checked:
* Remote management of services has decent level of anti-brute force protection and reasonable session timeouts.

### Ad documentation and testing
An important part of this project is to document the deployment process in a thorough report written in Markdown. 
An essential part of the submission will also be configurations of individual services or infrastructure elements that would be appropriately linked in the main report.

Your resulting lab must be tracked by Git in a **private repo**. 

THIS HOMEWORK IS TOTALLY OPTIONAL AND MOST LIKELY I WILL NOT HAVE A TIME TO REVIEW IT!
