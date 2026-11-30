# Project 4: Network Basics with Wireshark

**Goal:** Learn to read real network traffic, so that when a connection problem isn't obvious I can see what is actually happening on the wire. This builds on my [DNS troubleshooting](../01-windows-helpdesk-lab/dns-troubleshooting.md) scenario, where I diagnosed a broken DNS setting with `ipconfig`, `ping`, and `nslookup`.

**Tools:** Wireshark (free), Terminal on macOS

**How I captured:** I captured traffic on my Mac's Wi-Fi connection, not inside my lab VM, to avoid installing a packet-capture driver in the VM I use for break/fix practice.

**Privacy:** I only captured my own test traffic. Screenshots are cropped so that no IP addresses or hardware (MAC) addresses of my home network appear, and I did not save or publish the raw capture files.

---

## Capture 1: A DNS lookup

**What I did:** Started a capture, ran `nslookup example.org` in Terminal, stopped the capture, and filtered with `dns.qry.name == "example.org"`.

![DNS packets](screenshots/02a-dns-packet-list.png)
![DNS response details](screenshots/02b-dns-response-details.png)

**What I saw**
- A **query** (type A, meaning "give me the IPv4 address for this name") and a **response** with the same transaction ID, `0x8001`, so the response belongs to that query.
- Response flags: "Standard query response, **No error**." It returned 2 answers, two IP addresses for `example.org`.
- The reply arrived **21 ms** after the query.
- DNS runs over **UDP port 53**.
- The lookup used **IPv6** to reach my router, which matches what I found in my DNS scenario, where IPv6 bypassed a broken IPv4 DNS setting.

**Why it matters for helpdesk:** This is what a working lookup looks like. When `nslookup` shows "DNS request timed out," as it did in my DNS scenario, a capture would show queries going out with no response coming back.

## Capture 2: A ping (ICMP)

**What I did:** Ran `ping -c 4 8.8.8.8` in Terminal with a capture running, then filtered with `icmp`.

![ICMP packets](screenshots/03a-icmp-packet-list.png)
![ICMP echo request details](screenshots/03b-icmp-echo-details.png)
![Terminal ping output](screenshots/03c-terminal-ping.png)

**What I saw**
- **4 echo requests and 4 echo replies**, one pair per sequence number (0 to 3), all sharing the same identifier, with each reply pointing back to its request.
- Terminal reported **4 transmitted, 4 received, 0.0% loss**, with an average round trip of **22.0 ms** (min 19.3, max 24.4).
- Request packets left my Mac with a **TTL of 64**, and replies arrived with a **TTL of 112**. Every router on the path lowers the TTL by 1. If the server started at 128, which is common, that suggests about 16 hops. That starting value is my assumption, not something I verified.
- The ICMP request is **Type 8**, the reply is **Type 0**, and the checksum was marked correct.

**Why it matters for helpdesk:** `ping 8.8.8.8` tests basic connectivity by IP address, without needing DNS. Replies with normal times prove the connection works as far as that address.

## Capture 3: A TCP connection (the three-way handshake)

**What I did:** Ran `curl -s -o /dev/null http://example.com` with a capture running, then filtered with `tcp.port == 80`.

![TCP handshake packets](screenshots/04a-tcp-handshake-list.png)
![TCP SYN packet details](screenshots/04b-tcp-syn-details.png)

**What I saw**
- **Packet 38, SYN:** my Mac (random port `50553`) asks to open a connection to port `80`.
- **Packet 39, SYN-ACK:** the server agrees.
- **Packet 40, ACK:** my Mac confirms, and the connection is open. The handshake took about **21 ms**.
- **Packet 41, `GET / HTTP/1.1`:** the web request, sent right after. The server's reply started arriving in packet 43.
- This request used plain **HTTP on port 80**, which isn't encrypted. HTTPS on port 443 protects the content, which is why browsers push HTTPS.

**Why it matters for helpdesk:** If a handshake never completes, for example a SYN with no SYN-ACK, the problem is typically a firewall, a server that is down, or a blocked port, and not DNS or your own connection.

## What I learned
- How DNS, ICMP, and TCP show up as real packets, and how to filter a capture down to what matters.
- How to match the commands I use for troubleshooting (`nslookup`, `ping`) to what happens on the network.
- How to capture and share evidence without exposing private addresses.

## Not covered
I did not capture DHCP, because it requires disconnecting my Wi-Fi to renew the lease, and I did not capture inside the Windows VM.
