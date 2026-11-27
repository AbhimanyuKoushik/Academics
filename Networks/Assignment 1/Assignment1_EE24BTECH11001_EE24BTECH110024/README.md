# CS3530: Socket Programming Assignment

## File Structure Overview

```text
.
├── certs/
│   ├── ca.key
│   ├── ca.pem
│   ├── ca.srl
│   ├── server.csr
│   ├── server.ext
│   ├── server.key
│   └── server.pem
├── imgs/
│   ├── ipv6_traffic.png
│   └── traffic.png
├── inc/
│   ├── client.hpp
│   ├── server.hpp
│   ├── socket.hpp
│   └── transport.hpp
├── pcap/
│   ├── ipv4_tls.pcapng 
│   ├── ipv6_tls_traffic.pcapng
│   ├── tcp_4_traffic.pcapng
│   └── tcp_6_traffic.pcapng
├── src/
│   ├── client/
│   │   ├── build/
│   │   │   ├── ca.pem
│   │   │   └── TCPClient
│   │   ├── Makefile
│   │   └── runClient.cpp
│   └── server/
│       ├── build/
│       │   ├── Server
│       │   ├── server.key
│       │   └── server.pem
│       ├── Makefile
│       └── runServer.cpp
└── README.md 

```

---

## Architecture & Implementation Details

### 1. Dynamic DNS Lookup & Address Resolution

To avoid hardcoding IP addresses and seamlessly support both IPv4 (`AF_INET`) and IPv6 (`AF_INET6`), the application uses POSIX `getaddrinfo()` to handle domain name resolution dynamically.

#### Implementation Flow

1. *`addrinfo` Configuration:* The `struct addrinfo` hints structure is initialized with:
* `ai_family`: set to `AF_INET` or `AF_INET6` based on the runtime configuration.
* `ai_socktype`: set to `SOCK_STREAM` for TCP stream sockets.
* `ai_flags`: set to `AI_PASSIVE` on the server side to bind to all local network interfaces, or left as default for client-side hostname queries.


2. *Resolution Call:* `getaddrinfo(hostname, port_str, &hints, &servinfo)` queries local or network nameservers (resolved via the system's `/etc/resolv.conf`).
3. *Socket Binding & Connection:* The client loops through the list of address structures returned by `getaddrinfo()` until `socket()` and `connect()` succeed. The server extracts the resolved socket parameters (`ai_family`, `ai_socktype`, `ai_protocol`) to bind to the port and start listening for connections.

---

### 2. TLS Encryption & Custom X.509 Certificate Generation

Because public Certificate Authorities like Let's Encrypt require publicly routable domain names, local network domains (`myserver.experiment`) can't get certificates from them. To work around this, I set up a custom internal Certificate Authority (CA) and generated a server public/private keypair using OpenSSL.

#### Certificate Generation Workflow & File Purposes

##### Step 1: Create the Root Certificate Authority (CA)

* *Generate CA Private Key (`ca.key`):*
```bash
openssl genrsa -out certs/ca.key 4096

```


* *Generate CA Self-Signed Root Certificate (`ca.pem`):*
```bash
openssl req -x509 -new -nodes -key certs/ca.key -sha256 -days 365 -out certs/ca.pem -subj "/C=US/ST=State/L=City/O=Development/OU=NetworkLab/CN=Local Root CA"

```


This is the public root certificate distributed to clients so they can verify the server's identity during TLS handshakes.

##### Step 2: Generate Server Keypair and Signing Request

* *Generate Server Private Key (`server.key`):*
```bash
openssl genrsa -out certs/server.key 2048

```


* *Generate Certificate Signing Request (`server.csr`):*
```bash
openssl req -new -key certs/server.key -out certs/server.csr -subj "/C=US/ST=State/L=City/O=Development/OU=ServerNode/CN=myserver.experiment"

```


This signing request contains the server's public key and identity fields, which get sent over to the CA for signing.

##### Step 3: Configure Extensions and Sign the Certificate

* *Create Subject Alternative Name (SAN) Extension File (`server.ext`):*
```ini
authorityKeyIdentifier=keyid,issuer
basicConstraints=CA:FALSE
keyUsage=digitalSignature,keyEncipherment
extendedKeyUsage=serverAuth
subjectAltName=DNS:myserver.experiment,IP:192.168.0.122

```


Modern TLS clients reject certificates that rely solely on the Common Name field, so the Subject Alternative Name (SAN) field is required. This file explicitly maps both `myserver.experiment` and `192.168.0.122` to the certificate.
* *Sign Server Certificate with CA (`server.pem` & `ca.srl`):*
```bash
openssl x509 -req -in certs/server.csr -CA certs/ca.pem -CAkey certs/ca.key -CAcreateserial -out certs/server.pem -days 365 -sha256 -extfile certs/server.ext

```


This command produces `server.pem` (the signed public certificate used by the server) and `ca.srl` (a serial number tracking file maintained by OpenSSL to give incrementing serial numbers to signed certificates).

#### Verification Load Implementation in Code

Standard applications usually call `SSL_CTX_set_default_verify_paths()` to check system-wide trust stores like `/etc/ssl/certs`. Since this setup uses a custom internal CA, the client explicitly loads `ca.pem` instead:

```cpp
if (SSL_CTX_load_verify_locations(ctx.get(), "ca.pem", nullptr) <= 0) {
    throw std::runtime_error("Failed to load CA root certificate");
}
SSL_CTX_set_verify(ctx.get(), SSL_VERIFY_PEER, nullptr);

```

---

## Network Topology & DNS Setup

The test environment routes traffic for local domains using an internal DNS nameserver running on a Pi-hole instance.

### Network Configuration Matrix

| Device / Role | Domain Name | IP Address | Subnet / Notes |
| --- | --- | --- | --- |
| Pi-hole Nameserver | `dns.experiment` | `192.168.0.83` | Authoritative Local DNS Server |
| Target Application Server | `myserver.experiment` | `192.168.0.122` | Hosts Server Binary (Ports 1234 / TCP/TLS) |

### Pi-hole Custom DNS Records Configuration

Added to the Pi-hole administration interface (or locally in `/etc/pihole/custom.list`):

```text
192.168.0.122 myserver.experiment

```

*Note:* Make sure the local router has its primary DNS set to `192.168.0.83` so devices on the network hit the Pi-hole for resolution.

---

## Build & Execution Guide

### Step 1: Building the Server

Navigate to the server directory and build the executable:

```bash
cd src/server
make

```

To execute the server on port 1234:

```bash
cd build
./Server 1234

```

---

### Step 2: Building the Client

Navigate to the client directory and compile:

```bash
cd src/client
make

```

To execute the client:

```bash
cd build
./TCPClient
```
---

## References
1. [Beej’s Guide to Network Programming](https://beej.us/guide/bgnet/pdf/bgnet_a4_c_2.pdf)
2. [OpenSSL TLS Client Docs](https://docs.openssl.org/3.3/man7/ossl-guide-tls-client-block/#creating-the-socket-and-bio)
3. [OpenSSL TLS Server Docs](https://docs.openssl.org/3.6/man7/ossl-guide-tls-server-block/)

