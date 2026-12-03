#set document(title: "TD3 IoT, Ex. 5-7", author: "Adel HadjArab")
#set sub(typographic: false, size: 0.75em)
#set super(typographic: false, size: 0.75em)
#let green = rgb("#1b6b4a")
#let light = rgb("#eaf4ef")
#set page(paper: "a4", margin: (x: 2cm, top: 2.6cm, bottom: 2cm),
  header: [
    #set text(8.5pt, fill: green)
    #grid(columns: (1fr, 1fr), [USTHB, Computer Science Dept., Module IoT], align(right)[Adel HadjArab, TD3])
    #v(-5pt) #line(length: 100%, stroke: 0.6pt + green)
  ],
  footer: context align(center, text(8.5pt, fill: luma(120), counter(page).display("1"))))
#set text(font: "Avenir Next", size: 10pt, lang: "en")
#set par(justify: false, leading: 0.6em)
#show raw: set text(font: "Menlo", size: 8.8pt)

#show heading.where(level: 1): it => block(width: 100%, fill: green, inset: 9pt, radius: 3pt, above: 1.4em, below: 1em,
  text(13pt, fill: white, weight: "bold", it.body))
#show heading.where(level: 2): it => block(above: 1.2em, below: 0.6em, text(10.5pt, fill: green, weight: "bold", it.body))

#let verdict(body) = block(fill: light, inset: 7pt, radius: 3pt, width: 100%, [#text(fill: green, weight: "bold")[Answer:] #body])
#set table(stroke: 0.5pt + rgb("#b9d3c6"), inset: 6pt, fill: (_, y) => if y == 0 { light })
#show table.cell.where(y: 0): set text(weight: "bold", fill: green)

#v(8pt)
#block(inset: (y: 6pt))[
  #text(22pt, weight: "bold", fill: green)[TD3: Exercises 5, 6, 7] \
  #text(11pt, fill: luma(80))[Internet protocols for constrained devices, IoT application protocols, IoT architecture] \
  #v(4pt)
  #text(10pt)[*Student:* Adel HadjArab #h(1.5em) *Level:* 5#super[th] year Software Engineering #h(1.5em) *Year:* 2026/2027 \ *Teacher:* Ameur Imane]
]

= Exercise 5: IPv6, 6LoWPAN, TCP vs UDP

== a) IPv6 vs IPv4 + NAT

#verdict[IPv4 cannot address the IoT at scale, and NAT breaks the direct reachability that IoT devices need.]

#grid(columns: (1fr, 1fr), column-gutter: 12pt,
[
  *Problems with IPv4 + NAT*
  - Only $2^32 approx 4.3 times 10^9$ addresses, pool exhausted, while IoT devices number in the tens of billions.
  - Devices behind NAT have no public address: the cloud or another client cannot initiate a connection to them.
  - NAT entries time out, so the device must send keep-alives: extra radio activity, less battery.
  - The NAT box stores state for every flow: limited scalability and a single point of failure.
  - Traversal tricks (port forwarding, STUN/TURN, relays) add latency and cost.
],
[
  *What IPv6 brings*
  - $2^128$ addresses: one global address per object.
  - True end-to-end communication, no translation.
  - SLAAC: the node configures its own address, no DHCP server.
  - Fixed 40-byte header, extension headers only when needed, no fragmentation by routers.
  - Native multicast (group control, service discovery).
  - Neighbor Discovery, IPsec support.
])

== b) IPv6 over IEEE 802.15.4 and 6LoWPAN

#verdict[An IPv6 packet is too big for an 802.15.4 frame. 6LoWPAN is the adaptation layer that compresses and fragments IPv6 so it can travel over 802.15.4.]

*Why it does not fit:*
- 802.15.4 frame: *127 bytes* max. IPv6 minimum MTU: *1280 bytes*, so 10 times bigger.
- After MAC header (up to 25 B) and security (up to 21 B), about *81 B* remain. IPv6 header (40 B) + UDP (8 B) leave only *33 B* of payload.
- Address formats differ: 16/64-bit MAC addresses vs 128-bit IPv6 addresses.

*How 6LoWPAN fixes it:*
#table(columns: (auto, 1fr),
  [Mechanism], [What it does],
  [Header compression (IPHC, NHC)], [Removes redundant or deducible fields (version, traffic class, flow label, payload length, link-local prefix, interface ID derived from MAC). IPv6 header goes from 40 B to as little as 2 B. UDP header goes from 8 B to 4 B (or 2 B).],
  [Fragmentation / reassembly], [Splits a large IPv6 packet into several frames. First fragment header (FRAG1, 4 B) and next fragments (FRAGN, 5 B) carry size, tag and offset.],
  [Mesh addressing header], [Allows multi-hop forwarding at the link layer (mesh-under routing).],
  [Address autoconfiguration], [Builds the IPv6 interface ID from the 802.15.4 EUI-64 or 16-bit short address.],
)
6LoWPAN sits between the 802.15.4 MAC and the IPv6 layer. Above it, the stack is the normal IPv6 / UDP / CoAP stack. The border router translates between 6LoWPAN and normal IPv6.

== c) Sensor sending every 10 s on an unstable network

#verdict[*UDP*, with *CoAP* at the application layer.]

#table(columns: (auto, 1fr),
  [Criterion], [Why UDP wins here],
  [Reliability], [Data is periodic and redundant: a lost value is replaced 10 s later. TCP retransmissions would deliver stale data late, block newer data (head-of-line blocking) and, on a lossy link, treat losses as congestion and slow down.],
  [Overhead], [UDP: 8-byte header, nothing else. TCP: 20+ byte header, 3-way handshake, ACKs, 4-way close. For a 6-byte reading, TCP sends more control bytes than data.],
  [Energy], [Fewer packets means the radio sleeps longer. UDP is "send and sleep". TCP keeps the radio on for handshakes, ACKs and retransmissions.],
)
*Protocol:* CoAP (RFC 7252) with Non-confirmable messages. A server can also use CoAP *Observe* to get each new reading pushed automatically. Alternative over UDP: MQTT-SN.

== d) TCP vs UDP

#table(columns: (auto, 1fr, 1fr),
  [Criterion], [TCP], [UDP],
  [Connection establishment], [Yes: 3-way handshake, connection state on both sides.], [No: connectionless, send directly.],
  [Reliability], [Reliable: ACK + retransmission + checksum.], [Unreliable: no ACK, no retransmission (checksum only).],
  [Data ordering], [Guaranteed in-order byte stream.], [Not guaranteed, possible duplicates.],
  [Overhead], [High (20-60 B header, control segments, congestion control).], [Low (8 B header).],
  [Typical IoT apps], [MQTT, HTTP REST, OTA firmware updates, AMQP, XMPP.], [CoAP, MQTT-SN, DNS, NTP, live audio/video, multicast.],
)

== e) Emergency notifications

#verdict[Plain UDP: *no*. UDP + an application-level reliability mechanism: *yes*, it is acceptable.]

How to make UDP reliable:
+ *Acknowledgement:* the receiver confirms each alert. CoAP does it natively with *Confirmable (CON)* messages and ACKs.
+ *Retransmission with timeout and exponential back-off:* CoAP default: initial timeout 2 to 3 s, doubled each time, up to 4 retransmissions.
+ *Identifiers:* Message ID / sequence number to detect duplicates and missing alerts.
+ *End-to-end confirmation:* the application replies only after it has processed (not just received) the alert.
+ *Redundancy:* send to two gateways or over two technologies (for example LoRaWAN + cellular SMS).
+ *Security:* DTLS so the alert is authentic and cannot be forged.

If UDP is not mandatory, *MQTT QoS 2* over TCP (exactly once) is also a good choice for alerts.

== f) Why reduce overhead on constrained devices

- *Battery:* radio TX/RX is the biggest energy consumer. Each extra byte and each extra packet shortens the device's lifetime (often required to be several years).
- *Bandwidth:* low-power links are slow (802.15.4: 250 kbit/s; LoRaWAN: about 0.3 to 50 kbit/s) and some are legally duty-cycled (1%).
- *Frame size:* 127-byte frames (802.15.4) or about 51 to 242-byte payloads (LoRaWAN, depending on data rate): big headers leave little room for data and cause fragmentation.
- *Reliability:* more fragments means a higher chance of losing the whole packet.
- *Hardware:* KB of RAM and slow MCUs cannot parse verbose protocols.
- *Money:* cellular and satellite IoT plans charge per byte.

= Exercise 6: Application-layer protocols

== a) Web dashboard, low latency, bidirectional

#verdict[*WebSocket*.]
- _Model:_ persistent, full-duplex channel between browser and server after one HTTP Upgrade.
- _Overhead:_ 2 to 14 B per frame, no repeated HTTP headers, no polling.
- _Reliability:_ inherited from TCP.
- _Latency:_ very low: the server pushes each new value immediately.
- _Requirement:_ natively supported by all browsers (JavaScript `WebSocket` API).

== b) Constrained device, occasional request, low bandwidth, UDP

#verdict[*CoAP*.]
- _Model:_ request/response (REST: GET, PUT, POST, DELETE).
- _Overhead:_ 4-byte binary header, options encoded compactly.
- _Reliability:_ optional (CON/ACK) on top of UDP.
- _Latency:_ no connection setup, one round trip.
- _Requirement:_ designed for constrained nodes and lossy networks (RFC 7252).

== c) Mobile robot, no central server, strict QoS

#verdict[*DDS*.]
- _Model:_ decentralized, data-centric publish/subscribe, peer-to-peer, automatic discovery.
- _Overhead:_ moderate, but no broker hop.
- _Reliability:_ configurable per topic (best effort or reliable).
- _Latency:_ very low and bounded (deadline, latency budget QoS).
- _Requirement:_ no single point of failure, real-time QoS. Used in ROS 2, automotive and avionics.

== d) Hundreds of sensors to a dashboard, lightweight

#verdict[*MQTT*.]
- _Model:_ publish/subscribe through a broker.
- _Overhead:_ 2-byte minimum header, one persistent TCP connection per sensor.
- _Reliability:_ QoS 0, 1 or 2 chosen per message.
- _Latency:_ low, push-based.
- _Requirement:_ scales to many sensors, the dashboard subscribes once.

== e) The MQTT broker

The broker is the *central hub* of MQTT. It:
- accepts and authenticates connections,
- keeps the list of subscriptions,
- receives every `PUBLISH` and forwards it to all subscribers with a matching topic filter,
- manages QoS handshakes, retained messages, persistent sessions and Last Will messages.

#let nd(t) = box(fill: light, stroke: green, inset: 7pt, radius: 3pt, t)
#align(center, grid(columns: 5, column-gutter: 8pt, align: center + horizon,
  nd[*Publisher* \ soil sensor],
  [`PUBLISH` \ #sym.arrow.r],
  box(fill: green, inset: 10pt, radius: 3pt, text(fill: white)[*BROKER*]),
  [#sym.arrow.tr \ #v(10pt) #sym.arrow.br],
  stack(spacing: 8pt, nd[*Subscriber 1*: dashboard], nd[*Subscriber 2*: irrigation service]),
))
#v(4pt)
*Process:*
+ `CONNECT` / `CONNACK`: each client opens a session with the broker.
+ `SUBSCRIBE farm/+/moisture` / `SUBACK`: subscribers register their interest.
+ `PUBLISH farm/field2/moisture "34"`: the sensor publishes, without knowing who listens.
+ The broker matches the topic and forwards the message to Subscriber 1 and Subscriber 2.
+ QoS 1: `PUBACK`. QoS 2: `PUBREC` -> `PUBREL` -> `PUBCOMP`.
+ If a client disconnects abnormally, the broker publishes its *Last Will* message.

== f) MQTT topics for a 4-floor building

Pattern: `hq/F<floor>/R<room>/<device>/<measure>`

```
hq/F1/R103/sensor/temperature
hq/F2/R210/sensor/co2
hq/F3/R301/sensor/occupancy
hq/F4/R412/hvac/setpoint        (command topic)
hq/F2/+/sensor/temperature      (all temperatures, floor 2)
hq/#                            (whole building)
```
Rules followed: general to specific, no leading `/`, no spaces, lowercase measures, separate topics for data and commands.

== g) Protocol summary

#table(columns: (auto, 1fr, 1fr),
  [Protocol], [Main characteristic], [Typical application],
  [HTTP], [REST request/response, text, over TCP, stateless.], [Cloud APIs, web apps, configuration of gateways.],
  [CoAP], [REST for constrained devices, binary, over UDP, Observe, multicast.], [6LoWPAN sensors, smart lighting, LwM2M device management.],
  [MQTT], [Lightweight pub/sub via broker, QoS 0/1/2, Last Will.], [Telemetry, smart home, connected vehicles.],
  [WebSocket], [Full-duplex persistent connection, server push.], [Real-time dashboards, browser-based control.],
  [XMPP], [XML streaming, presence, federation, extensible (XEPs).], [Instant messaging, presence of devices, smart appliances.],
  [DDS], [Brokerless data-centric pub/sub, real-time QoS.], [Robotics, autonomous cars, industrial control.],
  [AMQP], [Reliable message queuing, exchanges and routing, transactions.], [Enterprise integration, cloud backends, banking.],
)

== h) HTTP for 500 battery sensors

#table(columns: (auto, 1fr),
  [Limitation], [Effect],
  [Verbose text headers], [Hundreds of bytes for a few bytes of data: wasted bandwidth and energy.],
  [TCP + TLS handshakes], [Several round trips before sending data: latency and radio-on time.],
  [Request/response only], [The server cannot push commands: sensors must poll.],
  [Connection churn], [500 clients connecting repeatedly: high server load, peaks.],
  [Energy], [All of the above shortens battery life.],
)
#verdict[Use *MQTT* (persistent connection, 2-byte header, QoS, push commands, scales with a broker). If the sensors are very constrained or use a UDP network, use *CoAP*.]

= Exercise 7: IoT architecture and communication models

== a) Functional blocks

#align(center, grid(columns: 9, column-gutter: 4pt, align: horizon,
  ..("Devices", "Communication", "Gateway", "Services", "Application").map(b =>
    box(fill: light, stroke: green, inset: 6pt, radius: 3pt, text(9pt, weight: "bold", b))
  ).intersperse(sym.arrow.l.r)))
#align(center, box(width: 80%, fill: green, inset: 5pt, radius: 3pt, text(9pt, fill: white)[*Management* and *Security*: cross-cutting, applied to every block]))
#v(4pt)

#table(columns: (auto, 1fr),
  [Block], [Role],
  [Devices], [Sensors and actuators: sense the environment, act on it, run local firmware.],
  [Communication], [Carries data: physical/link (BLE, Zigbee, LoRa, Wi-Fi, cellular), network (IPv6, 6LoWPAN), application (MQTT, CoAP, HTTP).],
  [Gateway], [Aggregates devices, translates protocols, filters and processes data at the edge.],
  [Services], [Device discovery, data storage, processing, analytics, control rules.],
  [Application], [Dashboards, mobile apps, alerts: how users see and control the system.],
  [Management], [Provisioning, configuration, monitoring, firmware updates (OTA).],
  [Security], [Authentication, access control, encryption, integrity, privacy.],
)

== b) Request/Response vs Publish/Subscribe

#table(columns: (auto, 1fr, 1fr),
  [], [Request/Response], [Publish/Subscribe],
  [How], [Client asks, server answers (HTTP, CoAP).], [Publisher sends to a topic, broker delivers (MQTT, AMQP, DDS without broker).],
  [Advantage], [Simple, synchronous, immediate answer.], [Loose coupling, one-to-many, scalable, push.],
  [Limitation], [Polling for updates, tight coupling, poor for many-to-many.], [Broker = extra component and single point of failure. Publisher gets no reply from consumers.],
  [IoT example], [App reads `GET /meter/energy` from a smart meter.], [Vehicle fleet trackers publishing GPS positions to a tracking platform.],
)

== c) Why is REST stateless?

Because the server keeps *no client context* between two requests. Each request is complete on its own: URI, method, parameters and authentication (token). The server can answer it without remembering anything about earlier requests.

== d) Consequence for the server

- No session storage: simpler server, less memory.
- Any request can go to any server replica: *easy horizontal scaling* and load balancing.
- A crashed replica loses nothing: *better fault tolerance*.
- Responses can be *cached* by intermediaries.
- Trade-off: requests are larger (context repeated every time) and the client must keep its own state.

== e) Communication patterns

#table(columns: (auto, 1fr, 1fr),
  [Pattern], [Description], [Example],
  [Device-to-Device], [Direct link between devices, no intermediary, short range (BLE, Zigbee, Z-Wave, Thread).], [A motion sensor directly switching on a corridor light.],
  [Device-to-Gateway], [Device talks to a local gateway that translates protocols and forwards to the Internet.], [Zigbee door sensors to a home hub; smartwatch to smartphone.],
  [Device-to-Cloud], [Device connects directly to a cloud service over IP (Wi-Fi, Ethernet, 4G/5G, NB-IoT).], [A 4G-connected parking sensor reporting to a city platform.],
)

== f) Smart building with 200 sensors

#verdict[*Publish/Subscribe* with *MQTT*.]

- Each sensor publishes on its own topic (`hq/F2/R210/sensor/co2`). It only knows the broker.
- The building management application subscribes once with a wildcard (`hq/#`) and receives every measurement on one connection.
- No direct sensor-to-application link, no polling of 200 devices.
- Adding or removing sensors or consumers (alarm service, energy analytics) does not affect the others.
- QoS 1 for important values, retained messages for the latest state, Last Will to detect dead sensors.
- Non-IP sensors join through a per-floor gateway acting as an MQTT client.

== g) Separating application logic from communication

- *Loose coupling:* the application calls an abstraction (API, middleware); the protocol underneath can change (HTTP to MQTT, Wi-Fi to LoRaWAN) without touching business code.
- *Maintainability:* each layer is developed, tested and fixed on its own. A bug in communication does not require changing the logic.
- *Scalability:* brokers, gateways and application servers scale independently, each according to its own load.
- *Interoperability and reuse:* heterogeneous devices fit behind one interface; new applications reuse the same data streams.
