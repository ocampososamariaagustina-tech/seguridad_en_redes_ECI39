# ARP MITM

## Goal

In computer networking, ARP spoofing, ARP cache poisoning, or ARP poison
routing, is a technique by which an attacker sends (spoofed) Address
Resolution Protocol (ARP) messages onto a local area network. Generally,
the aim is to associate the attacker's MAC address with the IP address
of another host, such as the default gateway, causing any traffic meant
for that IP address to be sent to the attacker instead. ARP spoofing may
allow an attacker to intercept data frames on a network, modify the
traffic, or stop all traffic. Often the attack is used as an opening for
other attacks, such as denial of service, a man in the middle, or
session hijacking attacks. The attack can only be used on networks that
use the Address Resolution Protocol, and is limited to local network
segments.

The goal of this scenario is to demonstrate, how to intercept client’s
traffic by poisoning its ARP cache. Last but not least, DHCP Snooping
together with Dynamic ARP Inspection will be deployed as an effective
countermeasure against this type of attack.

## Topology

<img src="./03_arp/media/image1.png"
style="width:4.5625in;height:3.19792in" />

## Scenario

1.  Setup *Router* as DHCP server

2.  Lease addresses for all clients

3.  Perform ARP cache poisoning

4.  Deploy Dynamic ARP Inspection

5.  Verify DAI operation

### Setup *Router* as DHCP server

1.  Enter global configuration

Router&gt; enable

Router# configure terminal

1.  Configure IP address on interface e0/0

Router(config)# interface e0/0

Router(config-if)# ip address 192.168.1.1 255.255.255.0

Router(config-if)# no shutdown

Router(config-if)# end

Router(config)# show ip interface brief

<img src="./03_arp/media/image2.png"
style="width:7.27083in;height:1.98958in" />

1.  Create a DHCP Pool

Router# configure terminal

Router(config)# ip dhcp pool MYPOOL

Router(dhcp-config)# network 192.168.1.0 /24

Router(dhcp-config)# default-router 192.168.1.1

Router(dhcp-config)# dns-server 8.8.8.8

Router(dhcp-pool)# exit

Router(config)# ip dhcp exclude-address 192.168.1.1 192.168.1.99

### LEASE addresses for all clients

1.  Ask for DHCP lease and verify connectivity to router on
    *VPC\_Victim1* and *VPC\_Victim2*

VPCS&gt; ip dhcp

VPCS&gt; show ip

VPCS&gt; ping 192.168.1.1

<img src="./03_arp/media/image3.png"
style="width:6.3in;height:4.13681in" />

1.  *Linux\_Attacker* should receive address automatically during
    operating system startup.

<img src="./03_arp/media/image4.png"
style="width:6.3in;height:2.83333in" />

1.  Otherwise, issue following command in terminal

root@kali:~# dhclient eth0

<img src="./03_arp/media/image5.png"
style="width:6.3in;height:3.0625in" />

1.  Start capturing on *VPC\_Victim2*’s interface eth0 by clicking on
    right mouse button in topology canvas

<img src="./03_arp/media/image6.png"
style="width:4.86458in;height:5.29167in" />

1.  Ping between *VPC\_Victim1*, *VPC\_Victim2* and *Router*. Observe
    subsequent ARP and ICMP message exchange

<img src="./03_arp/media/image7.png"
style="width:6.3in;height:4.25972in" />

1.  Check ARP cache on *VPC\_Victim2*

VPCS&gt; show arp

<img src="./03_arp/media/image8.png"
style="width:6.3in;height:2.76389in" />

### Perform ARP Cache poisoning and ARP MITM attack

1.  Launch Ettercap tool on *Linux\_Attacker*, click on “Applications”,
    chose “09 – Sniffing & Spoofing“

<img src="./03_arp/media/image9.png"
style="width:7.26042in;height:3.08333in" />

1.  Initiate unified sniffing from network interface card by pressing
    Ctrl+U

<img src="./03_arp/media/image10.png"
style="width:7.26042in;height:1.76042in" />

1.  Pick eth0 interface and click “OK”

<img src="./03_arp/media/image11.png"
style="width:7.26042in;height:3.19792in" />

1.  Scan network for present IPv4 devices by pressing Ctrl+S

<img src="./03_arp/media/image12.png"
style="width:6.3in;height:1.86458in" />

<img src="./03_arp/media/image13.png"
style="width:6.3in;height:1.3125in" />

1.  Display a host list, either by pressing Ctrl+H or using GUI option
    “Hosts -&gt; Hosts list”. Mark targets by assigning *VPC\_Victim1*
    *and VPC\_Victim2* to the group TARGET1 and Router to the group
    TARGET2

<img src="./03_arp/media/image14.png"
style="width:6.3in;height:3.875in" />

1.  Initiate ARP poisoning by choosing “Mitm -&gt; ARP poisoning” option

<img src="./03_arp/media/image15.png"
style="width:6.3in;height:2.07292in" />

1.  Select “Sniff remote connection” when you want to intercept also
    non-local communication and hit “OK”

<img src="./03_arp/media/image16.png"
style="width:6.3in;height:2.94792in" />

1.  Start packet capturing on *Linux\_Attacker*’s eth0 interface

<img src="./03_arp/media/image17.png"
style="width:5.88542in;height:4.21875in" />

1.  Try to ping from *VPC\_Victim2* to *Router*. Observe how ARP cache
    has changed

VPCS&gt; ping 192.168.1.1

VPCS&gt; show arp

<img src="./03_arp/media/image18.png"
style="width:6.3in;height:2.45903in" />

1.  You can see ICMP messages captured and intercepted by
    *Linux\_Attacker*

<img src="./03_arp/media/image19.png"
style="width:6.3in;height:4.25972in" />

1.  Stop the attack on *Linux\_Attacker*

<img src="./03_arp/media/image20.png"
style="width:6.3in;height:2.02083in" />

### Deploy Dynamic ARP Inspection

1.  Dynamic ARP Inspection (DAI) cooperates with DHCP Snooping, *Switch*
    leverages DHCP Snooping database for DAI functionality. Hence,
    configure DHCP Snooping first.

2.  Configure DHCP Snooping for all VLANs on the switch (which is
    currently just default VLAN 1)

Switch(config)# ip dhcp snooping

Switch(config)# ip dhcp snooping vlan 1

Switch(config)# interface e0/0

Switch(config-if)# ip dhcp snooping trust

Switch(config-if)# ip dhcp snooping limit rate 5

Switch(config)# end

Switch# show ip dhcp snooping

<img src="./03_arp/media/image21.png"
style="width:6.88542in;height:4.02083in" />

1.  Configure DHCP Snooping on *Router*

Router# configure terminal

Router(config)# ip dhcp relay information trust-all

Router(config)# end

1.  Renew IP addresses in order to populate DHCP Snooping database on
    *VPC\_Victims*

VPCS&gt; ip dhcp

1.  Renew IP address on Linux\_Attacker

root@kali:~# dhclient eth0

1.  Verify DHCP snooping database

Switch# show ip dhcp snooping binding

<img src="./03_arp/media/image22.png"
style="width:6.3in;height:1.49722in" />

1.  Configure Dynamic ARP Inspection on all VLANs (effectively just
    VLAN1 in this topology)

Switch(config)# ip arp inspection vlan 1

1.  Mark interface e0/0 on *Switch* towards *Router* as trusted for DAI

Switch(config)# interface e0/0

Switch(config-if)# ip arp inspection trust

Switch(config-if)# end

1.  Verify DAI configuration

Switch# show ip arp inspection vlan 1

Switch# show ip arp inspection interfaces

<img src="./03_arp/media/image23.png"
style="width:6.05208in;height:4.02083in" />

### VERIFY Dynamic ARP INspection operation

1.  Ping between VPC\_Victim1, VPC\_Victim2 and Router. Observe ARP
    cache

VPCS&gt; ping 192.168.1.1

VPCS&gt; show arp

<img src="./03_arp/media/image24.png"
style="width:6.3in;height:2.76389in" />

1.  Dynamic ARP Inspection discards malicious traffic and notifies
    administrator by Syslog message

<img src="./03_arp/media/image25.png"
style="width:6.13542in;height:4.02083in" />
