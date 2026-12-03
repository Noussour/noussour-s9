#set document(title: "TD3 IoT - Exercises 5, 6, 7", author: "Walid Bechar")
#set sub(typographic: false, size: 0.75em)
#set super(typographic: false, size: 0.75em)
#set page(paper: "a4", margin: (x: 2.2cm, y: 2.2cm),
  header: context if counter(page).get().first() > 1 [
    #set text(8.5pt, fill: luma(110))
    Walid Bechar #h(1fr) TD3 IoT, Exercises 5 to 7
    #v(-6pt) #line(length: 100%, stroke: 0.4pt + luma(180))
  ],
  numbering: "1 / 1")
#set text(font: "Charter", size: 10.5pt, lang: "en")
#set par(justify: true, leading: 0.62em)

#let navy = rgb("#1f3a5f")
#let ans(body) = block(width: 100%, inset: (left: 10pt, y: 6pt, right: 6pt),
  stroke: (left: 2.5pt + navy), fill: rgb("#f3f6fa"), body)
#let q(l, body) = block(above: 1.1em, below: 0.5em)[#text(fill: navy, weight: "bold")[#l)] #emph(body)]

#show heading.where(level: 1): it => block(above: 1.6em, below: 0.9em)[
  #text(15pt, fill: navy, weight: "bold", it.body)
  #v(-8pt) #line(length: 100%, stroke: 1pt + navy)]

#set table(stroke: 0.5pt + luma(170), inset: 6pt)
#show table.cell.where(y: 0): set text(weight: "bold", fill: white)

// Title block
#grid(columns: (1fr, 1fr),
  [*USTHB* / Computer Science Department \ Module: *IoT*],
  align(right)[5#super[th] Year Software Engineering \ 2026/2027, Ameur Imane])
#line(length: 100%, stroke: 0.8pt)
#v(4pt)
#align(center)[
  #text(20pt, weight: "bold", fill: navy)[TD3: Solutions to Exercises 5, 6 and 7] \
  #v(2pt)
  #text(11pt)[IPv6 and 6LoWPAN, application protocols, IoT architecture] \
  #v(6pt)
  #text(11pt)[Student: *Walid Bechar*]
]

= Exercise 5: IPv6, 6LoWPAN, TCP and UDP

#q("a")[Why does the IoT need IPv6 instead of IPv4 with NAT?]
#ans[
*Address space.* IPv4 uses 32-bit addresses, about 4.3 billion in total, and the public pool is already exhausted. The IoT targets tens of billions of devices. IPv6 uses 128-bit addresses ($2^128 approx 3.4 times 10^38$), so every sensor can get its own globally unique address.

*NAT breaks the end-to-end model.* Behind a NAT, a device has no public address. An outside client cannot open a connection to it (for example to read a sensor or command an actuator) unless the device first opens a connection outward. Workarounds (port forwarding, STUN, relays) add complexity and cost.

*NAT costs energy and state.* NAT mappings expire, so a device must send periodic keep-alive packets to stay reachable. On a battery-powered node this wastes radio time. The NAT box also keeps per-flow state, which becomes a bottleneck with thousands of devices.

*IPv6 features that suit the IoT:* stateless address autoconfiguration (SLAAC, no DHCP server needed), a fixed and simpler 40-byte header, native multicast (useful for group commands and discovery), Neighbor Discovery, and support for IPsec.
]

#q("b")[Why can a standard IPv6 packet not be sent directly in an IEEE 802.15.4 frame? Role of 6LoWPAN?]
#ans[
*Size mismatch.* IPv6 requires every link to carry packets of at least *1280 bytes* (minimum MTU). An IEEE 802.15.4 frame carries at most *127 bytes* at the physical layer. The budget shrinks quickly:

#align(center, table(columns: 2, align: (left, right), fill: (_, y) => if y == 0 { navy },
  [Item], [Bytes],
  [Maximum 802.15.4 frame], [127],
  [MAC header + FCS (worst case)], [−25],
  [Link-layer security (AES-CCM-128)], [−21],
  [Left for the network layer], [*81*],
  [IPv6 header], [−40],
  [UDP header], [−8],
  [Left for application data], [*33*],
))

So even when the packet fits, the IPv6 header alone uses half the frame. A 1280-byte packet does not fit at all.

*6LoWPAN* (IPv6 over Low-Power Wireless Personal Area Networks, RFC 4944 and RFC 6282) is an *adaptation layer* inserted between the 802.15.4 MAC and IPv6. It provides:
- *Header compression (IPHC/NHC):* fields that can be inferred (version, payload length, addresses derived from the MAC address, common hop limit values) are removed. The 40-byte IPv6 header can shrink to 2 or 3 bytes, and the UDP header from 8 to 4 bytes or less.
- *Fragmentation and reassembly:* packets larger than one frame are split into fragments (FRAG1 / FRAGN headers with datagram size, tag and offset) and rebuilt at the receiver.
- *Mesh addressing:* an optional header supports multi-hop forwarding at the link layer.

Result: constrained nodes become real IPv6 hosts, reachable end-to-end, without wasting their small frames.
]

#q("c")[Sensor sending one measurement every 10 s over an unstable wireless network.]
#ans[
+ *Choice: UDP.*
+ *Justification.*
  - _Reliability:_ a lost reading is not critical, because a fresh one arrives 10 s later. Retransmitting an old value is useless. On a lossy link, TCP interprets losses as congestion, shrinks its window and waits on timeouts, so data arrives late or the connection drops.
  - _Overhead:_ UDP has an 8-byte header and no handshake. TCP has a 20-byte (or more) header, a 3-way handshake, ACK segments and a 4-way close. For a payload of a few bytes, TCP control traffic is larger than the data itself.
  - _Energy:_ the radio is the main power consumer. Every extra packet (SYN, ACK, FIN, retransmission) keeps the radio on longer. UDP lets the node send one datagram and go back to sleep.
+ *Application protocol: CoAP* (Constrained Application Protocol, RFC 7252) over UDP, using *Non-confirmable* (NON) messages for routine readings. MQTT-SN is another option over UDP.
]

#q("d")[TCP vs UDP comparison.]
#ans[
#table(columns: (auto, 1fr, 1fr), fill: (_, y) => if y == 0 { navy },
  [Criterion], [TCP], [UDP],
  [Connection], [Connection-oriented: 3-way handshake (SYN, SYN-ACK, ACK) before data, explicit close.], [Connectionless: datagrams are sent immediately.],
  [Reliability], [Guaranteed: ACKs, retransmission, checksums.], [Best effort: no ACK, no retransmission. Losses are possible.],
  [Ordering], [Bytes delivered in order (sequence numbers).], [No ordering. Datagrams may arrive out of order or duplicated.],
  [Overhead], [Header 20 to 60 bytes, plus handshake and ACK traffic, plus flow and congestion control state.], [Header 8 bytes, no control traffic, almost no state.],
  [IoT uses], [MQTT, HTTP/REST, firmware updates (OTA), configuration, AMQP, XMPP.], [CoAP, MQTT-SN, DNS, periodic telemetry, real-time streams, multicast discovery.],
)
]

#q("e")[Emergency notifications: still UDP?]
#ans[
UDP alone is *not enough*, because it gives no delivery guarantee and an emergency alert must not be lost. UDP is still acceptable *if reliability is added above it*:
- *CoAP Confirmable (CON) messages:* the receiver must answer with an ACK. If no ACK arrives within `ACK_TIMEOUT` (2 s by default), the sender retransmits with exponential back-off, up to `MAX_RETRANSMIT` (4) times.
- *Message IDs / sequence numbers* to detect duplicates and lost messages.
- *Application-level acknowledgements* (the server confirms that the alert was processed, not only received).
- *Redundancy:* send the alert several times or over two paths (for example a second gateway or SMS).
- *DTLS* to secure the datagrams.

If the network allows it, another valid choice is TCP with *MQTT QoS 1 or 2*. Routine telemetry stays on cheap UDP, and only critical alerts pay for reliability.
]

#q("f")[Why is reducing communication overhead so important on constrained devices?]
#ans[
- *Energy:* transmitting or receiving costs far more than computing (sending one bit can cost as much as thousands of CPU instructions). Fewer bytes mean a longer battery life, which matters when nodes must last years.
- *Limited bandwidth:* 802.15.4 offers 250 kbit/s, and LoRaWAN only some hundred bits to a few kbit/s, often with a 1% duty-cycle limit. Header bytes take capacity away from useful data.
- *Small frames:* large headers cause fragmentation. Each extra fragment increases the chance that the whole packet is lost.
- *Shared medium:* more traffic means more collisions and retransmissions for all nodes.
- *Memory and CPU:* small RAM and slow microcontrollers cannot hold big buffers or parse verbose protocols.
- *Cost:* on cellular or satellite links, operators bill per byte.
]

= Exercise 6: Application-layer protocols

#q("a")[Web dashboard, continuous updates, very low latency, bidirectional browser-server.]
#ans[
*WebSocket.* After one HTTP Upgrade handshake, the browser and server keep a single persistent, full-duplex TCP connection. The server pushes new values as soon as they arrive (no polling), frames carry only 2 to 14 bytes of header, and latency is minimal. Browsers support it natively, unlike raw MQTT or DDS. (MQTT can even run over WebSocket when the dashboard subscribes to a broker.)
]

#q("b")[Constrained device, occasional resource request, low bandwidth, UDP.]
#ans[
*CoAP.* It is a RESTful request/response protocol designed for constrained nodes. It runs over UDP, has a 4-byte fixed binary header, uses GET/POST/PUT/DELETE like HTTP, and offers optional reliability with Confirmable messages. It fits occasional requests perfectly: no connection to open and keep alive.
]

#q("c")[Mobile robot, distributed components, no central server, strict QoS.]
#ans[
*DDS (Data Distribution Service).* DDS is brokerless: participants discover each other automatically and exchange data peer-to-peer in a data-centric publish/subscribe model. It offers more than 20 QoS policies (reliability, deadline, latency budget, durability, history, ownership), which suits real-time robotic systems. ROS 2 uses DDS as its middleware for this reason.
]

#q("d")[Hundreds of sensors to a central dashboard, lightweight, low overhead.]
#ans[
*MQTT.* Publish/subscribe through a broker, 2-byte minimum fixed header, one persistent TCP connection per sensor, three QoS levels (0, 1, 2). Sensors only publish, the dashboard subscribes once, and the broker handles fan-out. It scales well to hundreds or thousands of clients.
]

#q("e")[Role of the MQTT broker and communication process.]
#ans[
The *broker* is the central server that decouples publishers from subscribers. It authenticates clients, receives every published message, filters it by topic, and forwards it to all clients subscribed to a matching topic. It also handles QoS acknowledgements, retained messages, persistent sessions and the Last Will message. Publishers and subscribers never know each other's address (space decoupling) and do not need to be online at the same time (time decoupling).

#v(4pt)
#align(center, grid(columns: 5, column-gutter: 6pt, align: horizon,
  box(stroke: navy, inset: 8pt, radius: 3pt)[*Publisher* \ temp. sensor],
  [`PUBLISH` \ #sym.arrow.r],
  box(stroke: navy, fill: rgb("#e6edf6"), inset: 8pt, radius: 3pt)[*Broker* \ topic filter],
  [`PUBLISH` \ #sym.arrow.r],
  box(stroke: navy, inset: 8pt, radius: 3pt)[*Subscriber* \ dashboard],
))
#v(4pt)
+ Each client opens a TCP connection to the broker: `CONNECT` / `CONNACK`.
+ The subscriber sends `SUBSCRIBE` with a topic filter (for example `factory/+/temperature`) and receives `SUBACK`.
+ The publisher sends `PUBLISH` on a topic (for example `factory/line1/temperature`, payload `23.4`).
+ The broker matches the topic against all subscriptions and forwards the message to each matching subscriber.
+ Acknowledgements depend on QoS: none for QoS 0, `PUBACK` for QoS 1, `PUBREC`/`PUBREL`/`PUBCOMP` for QoS 2.
]

#q("f")[MQTT topic structure for a 4-floor building.]
#ans[
Hierarchy: `building/<floor>/<room>/<sensor_type>`

- `building/floor1/room101/temperature`
- `building/floor2/room204/humidity`
- `building/floor3/room305/co2`
- `building/floor4/room402/light/set` (command to an actuator)

Wildcards: `building/floor2/#` (everything on floor 2), `building/+/+/temperature` (all temperatures in the building).
]

#q("g")[Protocol comparison table.]
#ans[
#table(columns: (auto, 1fr, 1fr), fill: (_, y) => if y == 0 { navy },
  [Protocol], [Main characteristic], [Typical application],
  [HTTP], [Request/response over TCP, text headers, REST, universal.], [Web APIs, cloud integration, device configuration.],
  [CoAP], [REST over UDP, compact binary header, Observe option, multicast.], [Constrained sensors and actuators, smart lighting.],
  [MQTT], [Lightweight publish/subscribe with a broker, 3 QoS levels.], [Telemetry, smart home, remote monitoring.],
  [WebSocket], [Persistent full-duplex channel over one TCP connection.], [Real-time web dashboards, live notifications.],
  [XMPP], [XML messaging, presence, decentralized federated servers.], [Chat, presence-aware devices, smart home control.],
  [DDS], [Brokerless data-centric pub/sub, rich real-time QoS.], [Robotics (ROS 2), vehicles, avionics, industrial control.],
  [AMQP], [Enterprise message queuing, routing, reliable delivery, transactions.], [Backend integration, banking, cloud message pipelines.],
)
]

#q("h")[HTTP for 500 battery-powered sensors to a cloud server.]
#ans[
*Limitations:*
- *Heavy headers:* text headers of several hundred bytes for a payload of a few bytes.
- *Connection cost:* TCP handshake plus TLS handshake for each exchange (or keep-alive connections that keep the radio busy).
- *Pull model:* the server cannot push commands to the sensor. The sensor must poll, which wastes energy.
- *Energy:* longer radio-on time, so batteries drain fast.
- *Server load:* 500 clients opening and closing connections create many short-lived sessions and spikes.

*Alternative: MQTT* (over TCP with TLS) with one persistent session per sensor, a 2-byte header, QoS 1 for important data and push commands from the cloud. If the sensors are very constrained or on a UDP-based network, *CoAP* (or MQTT-SN through a gateway) is even lighter.
]

= Exercise 7: IoT architecture and communication models

#q("a")[Main functional blocks of a typical IoT architecture.]
#ans[
#table(columns: (auto, 1fr), fill: (_, y) => if y == 0 { navy },
  [Block], [Role],
  [Devices], [Sensors measure the physical world, actuators act on it, controlled by a microcontroller.],
  [Communication], [Network protocols that move data (BLE, Zigbee, Wi-Fi, LoRaWAN, cellular, IPv6/6LoWPAN, MQTT, CoAP).],
  [Gateway], [Bridges local networks and the Internet, translates protocols, filters and pre-processes data (edge).],
  [Services], [Device discovery, data storage, analytics, control, device modelling.],
  [Management], [Device provisioning, configuration, monitoring, firmware updates, fault handling.],
  [Security], [Authentication, authorization, encryption, integrity, privacy.],
  [Application], [User interface: dashboards, mobile apps, alerts, business decisions.],
)
]

#q("b")[Request/Response vs Publish/Subscribe.]
#ans[
#table(columns: (auto, 1fr, 1fr), fill: (_, y) => if y == 0 { navy },
  [], [Request/Response], [Publish/Subscribe],
  [Principle], [A client sends a request, the server returns a response (HTTP, CoAP).], [Publishers send to topics, a broker delivers to subscribers (MQTT, AMQP).],
  [Advantage], [Simple, synchronous, easy to debug. Good for reading or setting one resource.], [Decoupled in space and time. One message reaches many receivers. Scales well.],
  [Limitation], [Tight coupling. Polling needed for updates. Server must be reachable.], [Broker is a single point of failure. No direct confirmation that a consumer used the data.],
  [IoT example], [Mobile app reads the current state of a smart thermostat.], [Hundreds of temperature sensors feeding a monitoring dashboard.],
)
]

#q("c")[Why is a REST API stateless?]
#ans[
Each request carries *all the information needed* to process it: the resource URI, the method, the parameters and the credentials (for example a token). The server stores no session context between two requests. Request N does not depend on request N-1.
]

#q("d")[Consequence of statelessness for the server.]
#ans[
- The server *does not store client sessions*, so memory use stays low.
- *Horizontal scaling is easy:* any server instance behind a load balancer can handle any request.
- *Fault tolerance:* if one instance crashes, no session is lost.
- Responses can be *cached*.
- The cost: every request is larger (credentials and context repeated) and the client must manage its own state.
]

#q("e")[Device-to-Device, Device-to-Gateway, Device-to-Cloud.]
#ans[
+ *Device-to-Device:* devices talk directly to each other without an intermediary, usually over short-range links (BLE, Zigbee, Z-Wave). Example: a wireless switch turning on a smart bulb.
+ *Device-to-Gateway:* devices send data to a local gateway (or a smartphone) that translates protocols, aggregates data and forwards it to the Internet. Example: Zigbee sensors to a home hub, or a fitness bracelet to a phone.
+ *Device-to-Cloud:* the device connects directly to a cloud service over IP (Wi-Fi, Ethernet, 4G/5G). Example: a Wi-Fi security camera uploading video to its cloud.
]

#q("f")[Smart building, 200 sensors, application must not talk to each sensor directly.]
#ans[
*Recommended model: Publish/Subscribe* (with Device-to-Gateway where needed).

Each sensor publishes its measurements to a broker on a topic like `building/floor3/room305/co2`. The building management application subscribes once (for example `building/#`) and receives everything. Sensors and the application never address each other. New sensors are added without changing the application, and other consumers (alarm system, archive) can subscribe too.

*Protocol: MQTT* with a broker (Mosquitto, EMQX, HiveMQ). Sensors that are not IP-capable connect through a floor gateway, which publishes on their behalf (or uses MQTT-SN).
]

#q("g")[Why separate application logic from the communication layer?]
#ans[
- *Maintainability:* the protocol (MQTT, CoAP, HTTP) or the radio can change without rewriting the business logic, and the reverse. Each layer is tested and fixed independently.
- *Scalability:* the communication part (brokers, gateways) and the application part (analytics, storage) scale separately, according to their own load.
- *Interoperability:* a common abstraction (middleware, API, data model) hides heterogeneous devices and protocols.
- *Reuse and evolution:* the same application can serve new devices, and new applications can reuse the same data flow.
]
