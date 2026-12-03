#set document(title: "TD3 IoT - Exercises 5 to 7", author: "Mohamed Benalia")
#set sub(typographic: false, size: 0.75em)
#set super(typographic: false, size: 0.75em)
#set page(paper: "a4", margin: (x: 2.5cm, top: 2.4cm, bottom: 2.2cm), numbering: "1")
#set text(font: "New Computer Modern", size: 11pt, lang: "en")
#set par(justify: true, first-line-indent: 0pt, spacing: 0.9em)
#set heading(numbering: (..n) => "Exercise " + str(n.pos().first() + 4) + ".")
#show heading.where(level: 1): it => {
  v(1.2em)
  text(13.5pt, weight: "bold", it)
  v(0.3em)
}
#let qn(l, t) = [#v(0.6em) *#l)* #h(2pt) #text(style: "italic", fill: luma(60), t) #v(0.2em)]
#set table(stroke: none, inset: (x: 6pt, y: 5pt))
#let rule-table(cols, ..cells) = table(columns: cols,
  table.hline(stroke: 1pt), ..cells, table.hline(stroke: 1pt))

#align(center)[
  #text(10pt)[USTHB, Computer Science Department #h(1fr) 5#super[th] Year Software Engineering, 2026/2027]
  #v(-4pt) #line(length: 100%, stroke: 0.5pt) #v(10pt)
  #text(17pt, weight: "bold")[Internet of Things: Tutorial 3] \
  #v(3pt)
  #text(12pt)[Answers to Exercises 5, 6 and 7] \
  #v(8pt)
  #text(11pt)[Prepared by *Mohamed Benalia* #h(2em) Instructor: Ameur Imane]
  #v(6pt) #line(length: 60%, stroke: 0.4pt)
]

= Network and transport layers for the IoT

#qn("a", "Why IPv6 rather than IPv4 with NAT?")

The first reason is scale. IPv4 offers $2^32$ addresses (about 4.3 billion), which is fewer than the number of connected objects already deployed, and the regional registries have no free IPv4 blocks left. IPv6 offers $2^128$ addresses, enough to give a unique public address to every sensor, actuator and gateway, with room to spare.

NAT only hides this shortage, and it does so at a price:

- *Loss of end-to-end connectivity.* Devices behind a NAT cannot be contacted from outside. In the IoT, the cloud often needs to reach the device (send a command, read a value, push an update). With NAT this requires extra mechanisms (port mapping, NAT traversal, relay servers).
- *Keep-alive traffic.* To keep its NAT entry open, a device has to transmit periodically even when it has nothing to say. This consumes energy on battery-powered nodes.
- *Stateful bottleneck.* The NAT device must keep a translation table for every flow. Large deployments overload it, and it becomes a single point of failure.
- *Complexity for peer-to-peer and multicast* scenarios.

IPv6 also brings features that suit IoT deployments: stateless autoconfiguration (SLAAC), so a node builds its own address from its interface identifier; a simplified fixed-size header; native multicast for group communication; and Neighbor Discovery instead of ARP.

#qn("b", "IPv6 over IEEE 802.15.4 and the role of 6LoWPAN.")

Three properties of IEEE 802.15.4 conflict with IPv6:

+ *Frame size.* The maximum PHY frame is 127 bytes. After the MAC header (up to 25 bytes) and optional link security (up to 21 bytes), only about 81 bytes remain. IPv6, on the other hand, requires a minimum link MTU of 1280 bytes.
+ *Header weight.* The IPv6 header is 40 bytes. With an 8-byte UDP header, 48 of the 81 bytes would be spent on headers, leaving roughly 33 bytes for the application.
+ *Addressing.* 802.15.4 uses 16-bit short or 64-bit extended MAC addresses, while IPv6 uses 128-bit addresses.

*6LoWPAN* (RFC 4944, updated by RFC 6282) is an adaptation layer placed between the 802.15.4 link layer and the IPv6 network layer. Its functions are:

- *Header compression (IPHC and NHC).* Fields that are constant or deducible from the link layer are elided. The interface identifier part of the IPv6 address is derived from the MAC address, so it does not need to be sent. In the best case the IPv6 header is reduced from 40 bytes to 2 bytes, and the UDP header from 8 to 4 bytes (or 2 bytes for ports in the compressed range 0xF0B0 to 0xF0BF).
- *Fragmentation and reassembly.* An IPv6 packet larger than a frame is cut into fragments carrying a datagram tag, the total datagram size and an offset. The receiver reassembles the packet before passing it to IPv6. This satisfies the 1280-byte MTU requirement.
- *Mesh addressing.* A mesh header can carry the original source and final destination link addresses for multi-hop forwarding below IP ("mesh-under").
- *Address autoconfiguration* from EUI-64 or short addresses.

Thanks to 6LoWPAN, low-power wireless nodes become ordinary IPv6 hosts that can be addressed directly from the Internet.

#qn("c", "Periodic measurement every 10 s over an unstable wireless link.")

*1. Choice.* UDP.

*2. Justification.*

_Reliability._ Each measurement is quickly replaced by the next one. Losing one sample out of many has little impact, and a late value is worth less than a fresh one. On an unstable link, TCP behaves badly: packet losses trigger retransmission timeouts and reduce the congestion window, which delays all following data (head-of-line blocking). The connection may even be reset and need a new handshake.

_Overhead._ TCP needs a 3-way handshake, a 20-byte minimum header, acknowledgements and connection teardown. UDP needs only an 8-byte header. For a measurement of 4 to 10 bytes, TCP control traffic can be several times larger than the data.

_Energy._ The radio is the most power-hungry component of a sensor node. Fewer and shorter packets mean less time with the radio on. With UDP the node wakes up, sends one datagram and sleeps again.

*3. Application protocol.* CoAP over UDP. Routine readings are sent as Non-confirmable messages. A client can also use the CoAP *Observe* option to receive every new value automatically. LwM2M, built on CoAP, is suitable if device management is also needed.

#qn("d", "Comparison of TCP and UDP.")

#rule-table((auto, 1fr, 1fr),
  [*Criterion*], [*TCP*], [*UDP*], table.hline(stroke: 0.5pt),
  [Connection establishment], [Required: SYN, SYN-ACK, ACK. Connection closed with FIN exchange.], [None. Each datagram is independent.],
  [Reliability], [Acknowledgements, timers and retransmissions guarantee delivery.], [No guarantee. Lost datagrams are not recovered.],
  [Data ordering], [Sequence numbers ensure in-order delivery of a byte stream.], [Messages may arrive out of order. No reordering.],
  [Communication overhead], [High: 20 to 60-byte header, control segments, state per connection.], [Low: 8-byte header, no control segments, stateless.],
  [Typical IoT applications], [MQTT telemetry, REST APIs over HTTP, firmware download, AMQP integration.], [CoAP, MQTT-SN, DNS, NTP, voice/video streaming, multicast discovery.],
)

#qn("e", "Emergency notifications that must not be lost.")

Plain UDP is not acceptable on its own, since it provides no acknowledgement and no retransmission. Two options exist:

- *Keep UDP, add reliability at the application layer.* CoAP already offers this: an emergency is sent as a *Confirmable (CON)* message. The receiver returns an ACK with the same Message ID. Without ACK, the sender retransmits after a random timeout between 2 and 3 s, doubling the timeout each time, up to 4 retransmissions. Message IDs let the receiver discard duplicates. Additional measures: application-level confirmation, sequence numbers to detect gaps, sending the alert to two gateways, and DTLS for security.
- *Switch to TCP for critical traffic,* for example MQTT with QoS 1 (at least once) or QoS 2 (exactly once), with a persistent session so the broker stores the alert if the receiver is offline.

A sound design mixes both: periodic data on UDP/CoAP NON, alerts on CoAP CON or MQTT QoS 2.

#qn("f", "Importance of reducing communication overhead.")

Constrained devices have little energy (small batteries, energy harvesting), little memory (tens of kilobytes of RAM) and slow processors. Among all their activities, radio communication costs the most energy: transmitting a single bit can consume as much energy as executing thousands of instructions. Therefore every header byte, handshake and acknowledgement directly shortens battery life.

Low-power networks also have little capacity: IEEE 802.15.4 offers 250 kbit/s shared among all nodes, and LoRaWAN offers between about 0.3 and 50 kbit/s with regulatory duty-cycle limits (often 1%). Large headers reduce the useful throughput, force fragmentation (and each lost fragment loses the whole packet), and increase collisions on the shared channel. Finally, on cellular IoT plans, transmitted bytes are billed, so overhead also increases operating cost.

= Application-layer protocols

#qn("a", "Real-time bidirectional web dashboard.")

*WebSocket.* The communication model is a persistent, full-duplex channel opened by an HTTP Upgrade request. After the handshake, the per-message overhead is a small frame header (2 to 14 bytes), the server can push data without being asked, and latency is very low because no new connection or polling is needed. Reliability comes from the underlying TCP connection. It is the standard way to get live, two-way communication in a web browser.

#qn("b", "Occasional resource request from a constrained device over UDP.")

*CoAP.* It follows the request/response model of REST (GET, POST, PUT, DELETE on URIs) but with a 4-byte binary header and UDP transport. No connection is kept open, which is ideal for occasional exchanges. Optional reliability (CON/ACK) and block-wise transfer for larger resources are available.

#qn("c", "Mobile robot with distributed components, no central server, strict QoS.")

*DDS.* DDS implements a decentralized, data-centric publish/subscribe model. Participants find each other with automatic discovery (RTPS protocol), and data flows directly between them without a broker, so there is no single point of failure and latency is low. Its QoS policies (reliability, deadline, durability, latency budget, liveliness, history) give the strict guarantees required by a real-time robotic system.

#qn("d", "Hundreds of sensors to a central dashboard, lightweight.")

*MQTT.* The publish/subscribe model through a broker decouples the many sensors from the dashboard. The protocol is lightweight (2-byte fixed header), runs over TCP, and offers QoS 0, 1 or 2 depending on the importance of each measurement. A single broker can serve thousands of clients.

#qn("e", "Role of the MQTT broker.")

The broker is the intermediary through which all messages pass. Its tasks are: accepting and authenticating client connections, managing subscriptions, routing each published message to the subscribers whose topic filters match, applying the requested QoS, storing retained messages and the messages of persistent sessions, and publishing the *Last Will and Testament* when a client disconnects abnormally.

The communication process is as follows.

+ The publisher and the subscriber each connect to the broker (`CONNECT`, answered by `CONNACK`).
+ The subscriber declares its interest with `SUBSCRIBE` on a topic filter, for example `greenhouse/+/humidity`. The broker answers `SUBACK`.
+ The publisher sends `PUBLISH` with a topic (`greenhouse/zone3/humidity`) and a payload (`61`).
+ The broker looks up all matching subscriptions and sends a `PUBLISH` to each subscriber.
+ For QoS 1 the receiver answers `PUBACK`. For QoS 2 a 4-step exchange (`PUBREC`, `PUBREL`, `PUBCOMP`) guarantees exactly-once delivery.

The publisher does not know who receives the message, and the subscriber does not know who produced it.

#qn("f", "MQTT topic structure for a 4-floor building.")

Structure: `smartbuilding/floor-<n>/room-<id>/<measurement>`

#rule-table((auto, 1fr),
  [*Topic*], [*Meaning*], table.hline(stroke: 0.5pt),
  [`smartbuilding/floor-1/room-12/temperature`], [Temperature of room 12, floor 1],
  [`smartbuilding/floor-3/room-31/occupancy`], [Presence sensor, room 31],
  [`smartbuilding/floor-4/room-45/co2`], [CO#sub[2] level, room 45],
  [`smartbuilding/floor-2/+/temperature`], [Subscription: all temperatures of floor 2],
  [`smartbuilding/#`], [Subscription: every message of the building],
)

#qn("g", "Main characteristics and typical applications.")

#rule-table((auto, 1fr, 1fr),
  [*Protocol*], [*Main characteristic*], [*Typical application*], table.hline(stroke: 0.5pt),
  [HTTP], [Synchronous request/response, text-based, stateless REST over TCP.], [Cloud REST APIs, web portals, device provisioning.],
  [CoAP], [Lightweight RESTful protocol over UDP for constrained nodes, with Observe.], [Battery sensors on 6LoWPAN, smart metering, LwM2M.],
  [MQTT], [Broker-based publish/subscribe, minimal header, QoS 0/1/2.], [Telemetry collection, home automation, fleet tracking.],
  [WebSocket], [Persistent bidirectional channel, server push.], [Live dashboards, browser control panels.],
  [XMPP], [Extensible XML streams with presence and instant messaging.], [Device presence and chat-style control, social IoT.],
  [DDS], [Brokerless real-time data bus with fine-grained QoS.], [Robots, autonomous vehicles, defence and medical systems.],
  [AMQP], [Reliable queued messaging with exchanges, routing and transactions.], [Enterprise and cloud backends, financial systems, IoT data ingestion.],
)

#qn("h", "HTTP for 500 battery-powered sensors.")

HTTP works but is a poor fit here:

- Each message carries verbose text headers (often 200 to 800 bytes) to deliver a few bytes of data.
- Each exchange may need a TCP handshake, and in practice a TLS handshake, which multiplies round trips and radio-on time.
- The model is client-initiated: the server cannot send a command or configuration to the sensor unless the sensor polls, which wastes energy.
- 500 sensors polling or reconnecting frequently create a heavy, bursty load on the server.
- Together these effects shorten battery life considerably.

*More suitable alternative:* MQTT, which keeps one lightweight connection per sensor, sends 2-byte headers, lets the cloud push commands, and provides QoS levels. For extremely constrained sensors on a UDP network, CoAP is the alternative of choice, since it keeps REST semantics with a much smaller footprint.

= IoT architecture and communication models

#qn("a", "Functional blocks of a typical IoT architecture.")

- *Device block:* the physical things with sensing, actuation, processing and an interface. It produces data and executes commands.
- *Communication block:* the protocols at all levels (link, network, transport, application) that carry data between devices, gateways and servers.
- *Services block:* functions such as device discovery, device control, data publishing, data storage and analytics.
- *Management block:* governance of the whole system: registration, configuration, monitoring, software updates.
- *Security block:* authentication, authorization, confidentiality, integrity and privacy of messages and data.
- *Application block:* the interface for users, for example a web dashboard or a mobile app, that presents information and lets them control the system.

In practice, a *gateway* often groups part of the communication and service blocks at the edge, between devices and the cloud.

#qn("b", "Request/Response versus Publish/Subscribe.")

#rule-table((auto, 1fr, 1fr),
  [], [*Request/Response*], [*Publish/Subscribe*], table.hline(stroke: 0.5pt),
  [Advantage], [Direct and intuitive. The client gets an immediate answer to its request.], [Producers and consumers are decoupled. One-to-many delivery. Easy to add new consumers.],
  [Limitation], [Client must poll to detect changes. Each client must know the server. Does not scale well for many-to-many.], [Requires a broker, a single point of failure and an extra hop. No end-to-end answer.],
  [IoT example], [A smart lock queried via a REST API: `GET /lock/state`.], [Air quality sensors publishing to MQTT, read by a dashboard and an alert service.],
)

#qn("c", "Why is REST stateless?")

In REST, the server does not keep any information about the client between requests. Every request is self-contained: it includes the target URI, the HTTP method, the data and the authentication token. The server can process it without remembering previous interactions.

#qn("d", "Consequence for the server.")

The server does not need to keep session tables, so it uses less memory and its design is simpler. Requests can be distributed to any replica by a load balancer, which allows horizontal scaling. A crash of one replica loses no session. On the other hand, the client carries the state, and every request is a little bigger because the context is repeated.

#qn("e", "Device-to-Device, Device-to-Gateway, Device-to-Cloud.")

- *Device-to-Device:* two or more devices communicate directly, without a server in between, using short-range protocols such as Bluetooth, Zigbee or Z-Wave. Example: interconnected smoke detectors that all sound when one detects smoke.
- *Device-to-Gateway:* the device sends data to an intermediate gateway (hub, router or smartphone app). The gateway translates protocols, may filter or process data, and forwards it to the cloud. Example: a BLE glucose monitor sending data to a smartphone, which uploads it to a health platform.
- *Device-to-Cloud:* the device has its own IP connectivity and talks directly to a cloud service. Example: a Wi-Fi smart thermostat connected to the manufacturer's cloud.

#qn("f", "Smart building with 200 sensors.")

The *publish/subscribe* model is recommended. The 200 sensors publish their measurements to a broker, and the building management application subscribes to the relevant topics. Sensors only need to know the broker address. The application receives all data through a single connection and never contacts the sensors one by one. Adding a sensor or a new consumer (energy optimizer, alarm service, data archive) requires no change to the others.

The proposed protocol is *MQTT*, with a topic hierarchy per floor and room (see Exercise 6.f), QoS 1 for important measurements and retained messages so that the application gets the last value immediately after starting. Non-IP sensors (Zigbee, BLE) connect through one gateway per floor that publishes to the broker.

#qn("g", "Separating application logic from communication.")

Separation of concerns makes each part independent. The application code works on data and services through an abstraction (API, middleware, data model) and does not depend on how the data travels. Consequences:

- *Maintainability:* replacing HTTP by MQTT, or Wi-Fi by LoRaWAN, does not require rewriting the business logic. Bugs are isolated in one layer.
- *Scalability:* the communication infrastructure (brokers, gateways) and the application servers can be scaled separately, according to their own load.
- *Interoperability:* heterogeneous devices and protocols can be integrated behind the same interface.
- *Evolution:* new applications can be built on the existing data flows, and new devices can be added without touching the applications.
