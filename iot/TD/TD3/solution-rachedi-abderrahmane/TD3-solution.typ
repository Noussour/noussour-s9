#set document(title: "TD3 IoT: Exercises 5, 6 and 7", author: "Abderrahmane Rachedi")
#set sub(typographic: false, size: 0.75em)
#set super(typographic: false, size: 0.75em)
#let wine = rgb("#7a1f2b")
#set page(paper: "a4", margin: (left: 2.4cm, right: 2.4cm, top: 2.3cm, bottom: 2.3cm),
  footer: context [
    #set text(8.5pt, fill: luma(110))
    #line(length: 100%, stroke: 0.4pt + luma(190))
    #v(-4pt)
    Abderrahmane Rachedi, TD3 IoT #h(1fr) page #counter(page).display() of #counter(page).final().first()
  ])
#set text(font: "Palatino", size: 10.8pt, lang: "en")
#set par(justify: true, leading: 0.65em, spacing: 0.85em)

#set heading(numbering: "1.1")
#counter(heading).update(4)
#show heading.where(level: 1): it => block(above: 1.6em, below: 1em)[
  #text(fill: wine, size: 15pt, weight: "bold")[#counter(heading).display("1") #h(6pt) #it.body]
]
#show heading.where(level: 2): it => block(above: 1.2em, below: 0.6em)[
  #text(fill: wine, size: 11pt, weight: "bold")[Question #numbering("a", counter(heading).get().last()). #h(3pt)] #text(size: 11pt, style: "italic", it.body)
]
#let short(body) = block(above: 0.6em, inset: (x: 8pt, y: 5pt), stroke: (left: 1.5pt + wine), text(size: 10pt)[*In short.* #body])
#set table(stroke: (x, y) => (bottom: 0.4pt + luma(170), top: if y == 0 { 1pt + wine }), inset: 6pt)
#show table.cell.where(y: 0): set text(fill: wine, weight: "bold")

// Cover block
#block(width: 100%, inset: (bottom: 8pt), stroke: (bottom: 1.2pt + wine))[
  #set text(9.5pt)
  University of Science and Technology Houari Boumediene (USTHB) #h(1fr) 2026/2027 \
  Computer Science Department, 5#super[th] Year Software Engineering #h(1fr) Module: IoT
]
#v(14pt)
#align(center)[
  #text(24pt, fill: wine)[Tutorial 3] \
  #v(2pt)
  #text(12.5pt, style: "italic")[Exercises 5, 6 and 7: networking, application protocols and architecture of the Internet of Things]
  #v(10pt)
  #grid(columns: 2, column-gutter: 30pt, align: left,
    [*Student* \ Abderrahmane Rachedi], [*Instructor* \ Ameur Imane])
]
#v(6pt)

= IPv6, 6LoWPAN and the transport layer

== Why does the IoT need IPv6 instead of IPv4 with NAT?

IPv4 was designed for a world of a few million computers. Its 32-bit address field gives about 4.3 billion addresses, and the last free blocks were distributed years ago. The Internet of Things, on the other hand, counts its devices in tens of billions: meters, cameras, wearables, industrial sensors, vehicles. IPv4 simply has not enough numbers for them.

NAT (Network Address Translation) lets many private devices share one public address, but it was a temporary fix, and it conflicts with the way the IoT works. A device behind NAT can open connections outward, but nobody outside can open a connection to it. In the IoT, the opposite direction is common: a platform wants to read a sensor, send a command to a valve, or push a firmware update. With NAT, the device has to keep a connection open permanently or send regular keep-alive messages so the translation entry does not expire. This means extra radio activity, which costs battery. The NAT box also holds state for every flow, which limits scalability and creates a single point of failure. Multicast and peer-to-peer communication become hard.

IPv6 removes these obstacles. With 128-bit addresses, every object can have its own global address and be reached end to end. Stateless autoconfiguration (SLAAC) lets a node build its address without a DHCP server. The header has a fixed length of 40 bytes and is simpler for routers to process. Multicast is native, and Neighbor Discovery replaces ARP and broadcasts.

#short[IPv4 lacks addresses; NAT breaks reachability and wastes energy; IPv6 gives every device a global, auto-configured address.]

== Why can a standard IPv6 packet not be sent directly over IEEE 802.15.4? What does 6LoWPAN do?

IEEE 802.15.4 is the low-power radio standard used by Zigbee, Thread and many sensor networks. Its frames are tiny: at most 127 bytes. Once the MAC header (up to 25 bytes) and the link-layer security fields (up to 21 bytes) are counted, only about 81 bytes remain for the upper layers. IPv6, on its side, requires every link to transport packets of at least 1280 bytes. Even a small packet is a problem: the IPv6 header (40 bytes) plus a UDP header (8 bytes) would consume 48 of the 81 bytes, leaving about 33 bytes for the actual data. A standard IPv6 packet is therefore too large and too wasteful for this link.

6LoWPAN (IPv6 over Low-Power Wireless Personal Area Networks, RFC 4944 and RFC 6282) solves the problem by adding an *adaptation layer* between the 802.15.4 link layer and IPv6. It does three things:

- *It compresses headers.* Many IPv6 fields carry information that the receiver can guess: the version is always 6, the payload length can be deduced from the frame length, the address prefix is often the link-local one, and the interface identifier can be rebuilt from the MAC address. With IPHC compression these fields are omitted, and the 40-byte header can drop to 2 bytes in the best case. Next-header compression (NHC) does the same for UDP, from 8 to 4 bytes or less.
- *It fragments and reassembles.* When a packet is larger than a frame, 6LoWPAN splits it into fragments. Each fragment carries the total size, a datagram tag and an offset, so the receiver can rebuild the original packet. This satisfies the 1280-byte MTU required by IPv6.
- *It supports multi-hop meshes,* through an optional mesh header that carries the originator and final destination link addresses.

At the edge of the 6LoWPAN network, a border router connects it to the ordinary IPv6 Internet.

#short[127-byte frames cannot carry 1280-byte IPv6 packets with 40-byte headers; 6LoWPAN compresses, fragments and routes so that tiny nodes speak real IPv6.]

== A sensor sends a measurement every 10 seconds over an unstable wireless network

*1. Transport protocol.* I would choose *UDP*.

*2. Justification.*

_Reliability._ Losing one measurement is acceptable because the data is periodic: a new value arrives ten seconds later and makes the lost one obsolete. TCP would insist on delivering the old value, retransmitting it and delaying the following ones. On an unstable link TCP also mistakes radio losses for congestion: it reduces its sending rate and waits for long timeouts. It may even lose the connection and need a new handshake. Its reliability therefore costs a lot and gives little benefit here.

_Communication overhead._ UDP adds an 8-byte header and nothing else. TCP adds at least 20 bytes per segment, plus the three-way handshake before sending, the acknowledgements, and the closing exchange. For a measurement of a few bytes, most of the traffic would be control information.

_Energy consumption._ In a wireless sensor, the radio consumes most of the energy. With UDP the sensor wakes up, transmits a single datagram and goes back to sleep. With TCP it must stay awake to exchange several control segments and wait for acknowledgements.

*3. Application protocol.* *CoAP* is designed to run over UDP on constrained devices. Measurements can be sent as Non-confirmable messages, or a server can register with the *Observe* option and get each new value. MQTT-SN is another UDP-compatible possibility.

#short[UDP + CoAP: losses are tolerable, overhead is minimal, the radio sleeps longer.]

== Comparison of TCP and UDP

#table(columns: (auto, 1fr, 1fr),
  [Criterion], [TCP], [UDP],
  [Connection establishment], [Connection-oriented. A three-way handshake (SYN, SYN-ACK, ACK) opens the connection, a FIN exchange closes it.], [Connectionless. The sender transmits at once, without preparation.],
  [Reliability], [Each segment is acknowledged. Lost segments are retransmitted. Flow and congestion control.], [No acknowledgement and no retransmission. Delivery is not guaranteed.],
  [Data ordering], [Data is delivered in the order it was sent, thanks to sequence numbers.], [Datagrams can arrive in any order, or twice. The application must handle it.],
  [Communication overhead], [Header of 20 to 60 bytes, control segments, per-connection state.], [Header of 8 bytes, no control segments, no state.],
  [Typical IoT applications], [MQTT, HTTP REST APIs, AMQP, XMPP, firmware updates, file transfer.], [CoAP, MQTT-SN, DNS, NTP, real-time audio and video, multicast discovery, periodic telemetry.],
)

== Emergency notifications: would you still choose UDP?

Not as it is. An emergency notification (fire, gas leak, patient in danger) must arrive, and plain UDP cannot guarantee that. However, UDP remains usable if the application adds what UDP lacks. This is the approach of CoAP:

- The alert is sent as a *Confirmable* message. The receiver must reply with an acknowledgement carrying the same Message ID.
- If no acknowledgement arrives in time (2 to 3 seconds by default), the sender *retransmits*, doubling the waiting time after each attempt (exponential back-off), up to four retransmissions.
- The *Message ID* lets the receiver ignore duplicates when an acknowledgement was lost.
- If retries fail, the device can switch to a *backup path* (another gateway, a cellular SMS) or raise a local alarm.
- *DTLS* protects the alert against forgery.

Another option is to move critical messages to TCP and use MQTT with QoS 1 (at least once) or QoS 2 (exactly once). Many systems combine both: regular data over lightweight UDP, alarms over a reliable channel.

#short[Plain UDP: no. UDP with acknowledgements, retransmissions and identifiers (CoAP CON): yes.]

== Why is reducing communication overhead important on constrained devices?

Constrained IoT devices often run for years on a small battery or on harvested energy. Their processors are slow and their memory is measured in kilobytes. The radio is by far their most expensive component: sending a single bit can consume as much energy as thousands of processor instructions. Each header byte, handshake or acknowledgement therefore reduces battery life.

Their networks are also limited. IEEE 802.15.4 offers 250 kbit/s shared by all nodes. LoRaWAN offers from a few hundred bits per second to some tens of kilobits per second, and regional rules limit each device to about 1% of air time. Large headers waste this capacity and cause fragmentation, and losing a single fragment means losing the whole packet. More traffic also means more collisions on the shared medium. Finally, on cellular or satellite subscriptions, every byte has a price.

#short[Less overhead means longer battery life, better use of scarce bandwidth, fewer losses and lower cost.]

= Application-layer protocols

== Live web dashboard, very low latency, bidirectional browser-server communication

*WebSocket* is the natural choice. After a single HTTP Upgrade request, the browser and the server keep one TCP connection open and can both send messages at any time (full-duplex). The server pushes each new sensor value immediately, so latency is minimal and no polling is needed. After the handshake, each message only carries a small frame header (2 to 14 bytes), and reliability comes from TCP. All browsers support WebSocket natively.

== Constrained device requesting a resource occasionally over UDP

*CoAP.* It applies the REST request/response model (GET, PUT, POST, DELETE on URIs) to constrained devices. Its binary header is only 4 bytes and it runs over UDP, so no connection has to be opened or kept alive between two occasional requests. If the response matters, the request is sent as Confirmable to get retransmission. CoAP is well adapted to low-bandwidth networks such as 6LoWPAN.

== Mobile robot, distributed components, no central server, strict QoS

*DDS (Data Distribution Service).* DDS builds a shared "data space" in which components publish and subscribe to typed topics. It has no broker: participants discover each other automatically and exchange data directly, so there is no central server and no single point of failure. DDS offers many QoS policies (reliability, deadline, latency budget, durability, history, liveliness, ownership) that give the strict real-time guarantees a robot needs. ROS 2 uses DDS for this reason.

== Hundreds of sensors sending to a central dashboard, lightweight

*MQTT.* Its publish/subscribe model through a broker fits a many-to-one data flow: sensors publish, the dashboard subscribes once, and the broker distributes. The fixed header is only 2 bytes and each sensor keeps one persistent connection. Three QoS levels allow a trade-off between reliability and cost. Common brokers can handle thousands of clients.

== Role of the MQTT broker and the publisher-broker-subscriber process

The broker is the intermediary that receives all messages and distributes them. It authenticates clients and checks their permissions, records subscriptions, compares the topic of each published message with the subscribers' filters, and forwards the message to each match. It also implements QoS acknowledgements, keeps *retained* messages (the last value of a topic, given to new subscribers immediately), stores messages for offline clients with persistent sessions, and publishes the *Last Will* of a client that disconnects abnormally. Thanks to the broker, publishers and subscribers do not know each other and do not need to be connected at the same time.

#align(center, table(columns: (auto, auto, 1fr), inset: 5pt, align: left,
  table.header([Direction], [Message], [Meaning]),
  [Subscriber #sym.arrow.r Broker], [`CONNECT`], [Subscriber opens a session, broker replies `CONNACK`.],
  [Subscriber #sym.arrow.r Broker], [`SUBSCRIBE`], [Filter `parking/+/spot/+/status`, broker replies `SUBACK`.],
  [Publisher #sym.arrow.r Broker], [`CONNECT`], [The parking sensor opens its session.],
  [Publisher #sym.arrow.r Broker], [`PUBLISH`], [Topic `parking/level2/spot/17/status`, payload `occupied`.],
  [Broker #sym.arrow.r Publisher], [`PUBACK`], [Only with QoS 1 (QoS 2 uses PUBREC, PUBREL, PUBCOMP).],
  [Broker #sym.arrow.r Subscriber], [`PUBLISH`], [Broker matches the filter and forwards the message.],
))

== MQTT topic structure for a building with four floors

I organize topics from the most general to the most specific level:
#align(center)[`tower / level / room / category / measurement`]

Examples:
- `tower/level1/office03/env/temperature`: temperature of office 03 on the first floor.
- `tower/level2/meeting01/env/co2`: CO#sub[2] concentration in a meeting room on the second floor.
- `tower/level3/lab02/presence/motion`: motion detector of a laboratory on the third floor.
- `tower/level4/office11/hvac/cmd`: command topic for the air conditioning of office 11.

Wildcards then give useful views: `tower/level3/#` for everything on the third floor, and `tower/+/+/env/temperature` for every temperature in the building.

== Main characteristics and typical applications

#table(columns: (auto, 1fr, 1fr),
  [Protocol], [Main characteristic], [Typical application],
  [HTTP], [Text-based request/response over TCP, the basis of REST web services.], [Cloud APIs, web interfaces, configuration of gateways.],
  [CoAP], [Compact RESTful protocol over UDP for constrained nodes, with Observe and multicast.], [Low-power sensors in 6LoWPAN networks, smart lighting, LwM2M.],
  [MQTT], [Lightweight publish/subscribe via a broker, with three QoS levels.], [Telemetry, home automation, remote monitoring of equipment.],
  [WebSocket], [Persistent full-duplex channel with server push.], [Live dashboards, real-time web control.],
  [XMPP], [Extensible XML messaging with presence and federation.], [Instant messaging, presence and remote control of devices.],
  [DDS], [Decentralized, real-time publish/subscribe with rich QoS, no broker.], [Robots, autonomous vehicles, air traffic control, industrial automation.],
  [AMQP], [Reliable enterprise messaging with queues, exchanges, routing and transactions.], [Backend integration, financial services, cloud ingestion pipelines.],
)

== HTTP between 500 battery-powered sensors and a cloud server

HTTP was designed for web browsers, not for sensors. Its first weakness is its size: each request carries text headers that often exceed several hundred bytes, while the measurement is only a few bytes. The second weakness is connection setup: every new exchange needs a TCP handshake, and with HTTPS a TLS handshake as well, each adding round trips during which the radio stays on. Third, HTTP is client-driven: the cloud cannot send an order or a configuration to a sensor unless the sensor asks, so sensors must poll regularly, which again consumes energy. Finally, 500 sensors connecting and disconnecting all the time create bursts of load on the server. The overall result is a much shorter battery life and an inefficient system.

A more suitable alternative is *MQTT*: each sensor keeps one lightweight session with a broker, publishes with a 2-byte header, chooses its QoS, and receives commands pushed by the cloud. If the sensors are extremely constrained or on a UDP-based network (6LoWPAN, NB-IoT with non-IP data), *CoAP* is a good alternative, because it keeps the REST style of HTTP with a fraction of its cost.

= IoT architecture and communication models

== Main functional blocks of a typical IoT architecture

A typical IoT system can be described by six functional blocks:

+ *Device:* the "things" themselves. Sensors capture physical quantities, actuators act on the environment, and a microcontroller runs the firmware.
+ *Communication:* all the protocols that move data, from the radio (BLE, Zigbee, LoRaWAN, Wi-Fi, cellular) through the network layer (IPv6, 6LoWPAN) to the application protocols (MQTT, CoAP, HTTP). Gateways belong here: they connect local networks to the Internet and translate protocols.
+ *Services:* the functions offered on top of the data: device discovery, device control, data storage, processing and analytics.
+ *Management:* the operation of the system: registering devices, configuring them, monitoring their health, updating their firmware.
+ *Security:* protection at every level: authentication, authorization, encryption, integrity, privacy.
+ *Application:* the part the user sees: dashboards, mobile apps, alerts and reports used to make decisions.

== Request/Response versus Publish/Subscribe

*Request/Response.* A client sends a request to a server and waits for its answer, as in HTTP or CoAP. _Advantage:_ it is simple and synchronous, and the client knows immediately whether the operation succeeded. _Limitation:_ the client must know the server and must poll it to detect changes, which does not scale well and wastes resources. _Example:_ a mobile app sends `GET /garage/door` to find out if the garage door is open.

*Publish/Subscribe.* Producers publish messages on topics, and an intermediary (the broker) delivers them to the consumers that subscribed, as in MQTT or AMQP. _Advantage:_ producers and consumers are decoupled in space and time, one message reaches many receivers, and new consumers are added without changing producers. _Limitation:_ the broker is an extra component that must be highly available, otherwise it becomes a single point of failure, and the publisher receives no direct reply from consumers. _Example:_ water level sensors along a river publish their readings, and both a flood warning service and a public map subscribe to them.

== Why is a REST API described as stateless?

Because the server does not remember anything about the client between two requests. Each request must contain everything needed to understand and process it: the resource identifier (URI), the method, the parameters and the credentials, such as an access token. No request relies on a session context stored on the server.

== Consequence of stateless communication for the server

The server does not have to store and synchronize sessions, so it is simpler and uses less memory. Since any server can process any request, requests can be spread over several instances by a load balancer, and instances can be added when load grows: the service scales horizontally. If an instance fails, no session is lost and another instance takes over. Responses can also be cached. The price is that each request is slightly larger, because the context is repeated each time, and the client is responsible for keeping its own state.

== Device-to-Device, Device-to-Gateway and Device-to-Cloud

- *Device-to-Device:* devices exchange data directly, without any intermediate server, usually over short-range protocols such as Bluetooth, Zigbee, Z-Wave or Thread. Example: a smart door lock that unlocks when it detects the owner's smartwatch nearby.
- *Device-to-Gateway:* devices communicate with a local gateway, which collects their data, translates protocols, may process the data and forwards it to the cloud. Example: LoRa sensors in a vineyard sending data to a LoRaWAN gateway connected to the Internet.
- *Device-to-Cloud:* the device connects directly to a cloud service over an IP network (Wi-Fi, Ethernet, 4G/5G, NB-IoT). Example: a connected electricity meter sending its consumption to the energy provider's platform over NB-IoT.

== Smart building with 200 sensors

I recommend the *publish/subscribe* model. Each of the 200 sensors publishes its measurements to a broker on a topic that describes its location and type (for example `tower/level2/meeting01/env/co2`). The building management application subscribes to the topics it needs, for instance `tower/#`, and receives every measurement through its single connection to the broker. No sensor needs to know the application, and the application never contacts the sensors one by one. New sensors and new consumers (energy optimization, security, archiving) can be added without modifying the existing ones.

The suitable protocol is *MQTT*: lightweight, designed for this pattern, with QoS levels, retained messages giving the latest state of each room, and the Last Will mechanism signalling sensors that go offline. Sensors using non-IP radios connect through a gateway on each floor, which publishes to the broker for them.

== Separating application logic from the communication layer

When the application logic is independent of the communication layer, the two can evolve separately. The application works through an abstraction (an API, a middleware or a common data model) and does not need to know whether data arrived by MQTT, CoAP or HTTP, or over Wi-Fi or LoRaWAN. This improves *maintainability*: changing a protocol or a radio technology does not require rewriting business rules, and faults are easier to locate and fix in a single layer. It also improves *scalability*: brokers and gateways can be scaled to handle more devices, while application servers are scaled according to user load, each independently. Finally, it improves interoperability and reuse: heterogeneous devices are integrated behind one interface, and new applications can use the existing data streams.
