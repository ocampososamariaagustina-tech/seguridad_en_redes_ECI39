# HTTP protected by TLS/SSL
**HTTP**, or **HyperText Transfer Protocol**, is the basic protocol used to transfer data across the World Wide Web and plays a central role in the way browsers and servers communicate. 
It operates on a client-server model in which a client sends an HTTP request to a server, and the server responds with an HTTP response containing the requested data or an error message if something goes wrong. 
Designed to be simple and stateless, HTTP treats each request as an independent transaction, which means that it does not inherently retain information about previous interactions, requiring additional protocols (e.g., JavaScript) or mechanisms (e.g., cookies) to maintain state (e.g., user authentication, recommendations). 

Over time, the protocol has evolved from its initial versions, HTTP/0.9 and HTTP/1.0, which provided very basic functionality, to HTTP/1.1, which introduced persistent connections, chunked transfer encoding, and better caching mechanisms, thereby improving efficiency and performance. 
More recently, HTTP/2 was introduced to further improve speed and resource utilization by allowing multiple requests to be multiplexed over a single connection, reducing latency through header compression and request prioritization, while maintaining compatibility with the semantics of HTTP/1.1. 

**TLS**, or **Transport Layer Security**, is a cryptographic protocol designed to provide secure communications over networks by ensuring privacy, integrity, and authenticity between two communicating endpoints, such as a Web server and a client browser. 
An evolution of its predecessor, Secure Sockets Layer (SSL), TLS establishes an encrypted connection through a multi-step handshake process that includes negotiating the protocol version and cipher suites, exchanging certificates for authentication, and securely generating session keys used to encrypt subsequent data transmission. 
This handshake not only verifies the identities of the parties involved, but also protects against eavesdropping, tampering, and end-to-end decryption attacks by ensuring that the data, even if intercepted, remains indecipherable to unauthorized parties. 

## Part 1: Decoding HTTPS
The goal of this exercise is to observe TLS message exchange. 
Application data protected by TLS cannot be read without the appropriate keys. 
During this exercise, you will collect such keys and use them later to unlock the content.

0. Optionally disable HTTP content caching (to force your browser to re-download previously visited web pages) and HTTP/2.0 (which may be the default for TLS connections on certain servers). For example, for Firefox this means going to the `about:config` web page and changing the `browser.cache.disk.enable` and `network.http.http2.enabled` parameters to `false`.
1. Configure your operating system to store TLS pre-master secrets in the file using `SSLKEYLOGFILE`. 
2. Open Wireshark and start sniffing on your primary Internet-facing interface.
3. Ping the server `www.example.com` and note the IP address of the server. Filter the current packet capture using this address (e.g. `ip.addr == 2.21.74.82`).
4. Visit HTTP://www.example.com, which is an HTTP-only version available on standard port 80.
5. Using the *Follow HTTP/TLS/TCP Stream* option in Wireshark, display the HTTP message exchange.

![HTTP only](./http-only.jpg)

6. Visit HTTPS://www.example.com, which is the HTTPS version available on the default port 443.
7.  Using the *Follow HTTP/TLS/TCP Stream* option in Wireshark, display the HTTPS message exchange and compare it with HTTP. You should not see any HTTPS inside.

![HTTPS Encrypted](./https-encrypted.jpg)

8. Navigate Wireshark to *Edit* --> *Preferences* and select *Protocols* --> *TLS* section where you will select `SSLKEYLOGFILE` file (preferably make a copy of this file to finalize its contents). This will decrypt the content of TLS sessions within Wireshark.
9. Repeat step 7. and observe the content of TLS session to `www.example.com`.

![HTTPS Decrypted](./https-decrypted.jpg)

### Bibliography
* Demonstrational PCAPng file https://git.fit.vutbr.cz/NESFIT/IBS-Project/src/branch/master/Exercises/01/https_www.example.com.pcapng with appropriate TLS keys https_www.example.com_keys.txt
* https://git.fit.vutbr.cz/NESFIT/IBS-Project/src/branch/master/Exercises/01/https://wiki.wireshark.org/TLS#tls-decryption

## Part 2: SSL/TLS Man-in-the-Middle Attack
Observe this video https://www.youtube.com/watch?v=kO2t3eZgG-8 and try to reproduce it using this repo https://github.com/nesfit/sslsplit_keylogger  