# DHCP SPOOFING

## Goal

The Dynamic Host Configuration Protocol (DHCP) is a standardized network
protocol used on Internet Protocol (IP) networks. The DHCP protocol is
controlled by a DHCP server that dynamically distributes network
configuration parameters, such as IP addresses, for interfaces and
services. A router or a residential gateway can be enabled to act as a
DHCP server. A DHCP server enables computers to request IP addresses and
networking parameters automatically, reducing the need for a network
administrator or a user to configure these settings manually. In the
absence of a DHCP server, each computer or another device (e.g., a
printer) on the network needs to be statically (i.e., manually) assigned
an IP address.

The goal of this scenario is to illustrate how DHCP might be compromised
by performing Denial of Service attack on DHCP pool. If DHCP server runs
out of pool addresses, then no new user can be enrolled in the network.

DHCP Snooping is a general countermeasure against various DHCP exploits
such as DHCP DoS on the pool, or fake DHCP servers.

## Topology

<img src="./02_dhcp/media/image1.png"
style="width:5.0625in;height:3.33333in" />

## Scenario

1.  Setup *Router* as legitimate DHCP server

2.  Test DHCP on *VPC\_Victim1*

3.  Perform DoS on DHCP address pool

4.  Spoof fake DHCP server into network

5.  Deploy DHCP Snooping

6.  Verify DHCP Snooping functionality

### Setup *Router* as DHCP server

1.  Please skip the initial wizard, you are going to configure
    everything manually

<img src="./02_dhcp/media/image2.png"
style="width:6.88542in;height:1.85417in" />

1.  Enter global configuration

Router&gt; enable

Router# configure terminal

1.  Configure IP address on interface e0/0

Router(config)# interface e0/0

Router(config-if)# ip address 192.168.1.1 255.255.255.0

Router(config-if)# no shutdown

Router(config-if)# end

Router(config)# show ip interface brief

<img src="./02_dhcp/media/image3.png"
style="width:7.26806in;height:1.98889in" />

1.  Create a DHCP Pool

Router# configure terminal

Router(config)# ip dhcp pool MYPOOL

Router(dhcp-config)# network 192.168.1.0 /24

Router(dhcp-config)# default-router 192.168.1.1

Router(dhcp-config)# dns-server 8.8.8.8

Router(dhcp-pool)# exit

Router(config)# ip dhcp exclude-address 192.168.1.1 192.168.1.99

1.  Enable DHCP debug logging

Router(config)# end

Router# debug ip dhcp server events

### Test connectivity on *VPC\_Victim1*

1.  *VPC\_Victim1* does not have any address assigned yet,

> VPCS&gt; **show**

<img src="./02_dhcp/media/image4.png"
style="width:6.88542in;height:1.6875in" />

1.  Ask for DHCP lease, issue command **ip dhcp**

> VPCS&gt; **ip dhcp**

<img src="./02_dhcp/media/image5.png"
style="width:6.8982in;height:0.35065in" />

<img src="./02_dhcp/media/image5.png"
style="width:6.88542in;height:0.51389in" />  
<img src="./02_dhcp/media/image6.png"
style="width:6.88542in;height:1.03472in" />

1.  Address is assigned, you can see packet exchange in Router’s console
    window

<img src="./02_dhcp/media/image7.png"
style="width:7.26806in;height:2.61042in" />

<img src="./02_dhcp/media/image8.png"
style="width:3.89583in;height:2.27083in"
alt="http://www.keyboardbanger.com/wp-content/uploads/2015/10/dhcp-messages1.png" />

1.  Moreover, *Router* bound MAC address to assigned IP address of
    client *VPC\_Victim1*

<img src="./02_dhcp/media/image9.png"
style="width:6.71875in;height:1.52083in" />

1.  Host is able to reach default gateway

VPCS&gt; ping 192.168.1.1

<img src="./02_dhcp/media/image10.png"
style="width:6.88542in;height:2.35417in" />

VPCS&gt; show ip

<img src="./02_dhcp/media/image11.png"
style="width:6.88542in;height:2.85417in" />

### Perform Discover DoS attack on *Linux\_Attacker* and deplete DHCP server’s pool

1.  Turn on *Linux\_Attacker*

2.  Log in to operating system by typing username “root”, password
    “toor”. Use either GUI, or CLI (by pressing Ctrl+Alt+F1)

3.  Open terminal

4.  Check the DHCP and IP connectivity with the *Router*

root@kali:~# ip a

root@kali:~# ping 192.168.1.1

<img src="./02_dhcp/media/image12.png"
style="width:7.26042in;height:5.40625in" />

<img src="./02_dhcp/media/image13.png"
style="width:7.26806in;height:3.37209in" />

1.  Launch Yersinia application by typing **yersinia –G** (for GUI)

<img src="./02_dhcp/media/image14.png"
style="width:7.26042in;height:2.38542in" />

1.  Close the warning message (move around window in order to reach OK
    button focus).

2.  Change tab to “DHCP” and push “Launch attack” button.

3.  Choose “sending DISCOVER packets” in dialog window

<img src="./02_dhcp/media/image15.png"
style="width:7.26806in;height:5.35417in" />

1.  Click “OK”, which starts the attack where *Linux\_Attacker* will
    spoof DHCP Discover messages to the network

<!-- -->

1.  Launch Yersinia application by typing **yersinia –I** (for CLI)

<img src="./02_dhcp/media/image16.png"
style="width:7.26806in;height:2.2905in" />

1.  Default yersinia interface is eth0

<img src="./02_dhcp/media/image17.png"
style="width:7.26806in;height:0.60475in" />

1.  Type **g** and choose DHCP tab

<img src="./02_dhcp/media/image18.png"
style="width:7.26806in;height:1.6164in" />

1.  Type **x** to open available attacks dialog. Choose “sending
    DISCOVER packets” by typing **1**.

<img src="./02_dhcp/media/image19.png"
style="width:7.26806in;height:1.91872in" />

1.  This starts the attack where *Linux\_Attacker* will spoof DHCP
    Discover messages to the network

2.  Router’s console is overloaded with debug messages, stop logging by
    typing blindly to console **undebug all**

<img src="./02_dhcp/media/image20.png"
style="width:6.88542in;height:4.35417in" />

1.  Observe how *Router*’s assignment pool is depleted (all addresses
    assigned)

Router# show ip dhcp binding

<img src="./02_dhcp/media/image21.png"
style="width:6.88542in;height:4.52083in" />

1.  Because there are no addresses left in the pool, *VPC\_Victim2* is
    unable to obtain any address.

VPCS&gt; show

VPCS&gt; ip dhcp

<img src="./02_dhcp/media/image22.png"
style="width:6.88542in;height:4.1875in" />

1.  Cancel attack on *Linux\_Attacker* by:

    1.  pushing “List attacks” button and hitting “Cancel all attacks”
        for GUI

<img src="./02_dhcp/media/image23.png"
style="width:7.26042in;height:3.04167in" />

1.  typing **K** and confirming cancel with **Y** for CLI

<img src="./02_dhcp/media/image24.png"
style="width:7.26806in;height:0.80208in" />

1.  Nevertheless, *VPC\_Victim1* with already assigned address is able
    to reach *Router*

<img src="./02_dhcp/media/image25.png"
style="width:6.88542in;height:2.52083in" />

### Establish fake DHCP server on *Linux\_Attacker*

1.  Switch back to GUI if necessary (by typing Ctrl+Alt+F7). Launch
    Ettercap tool on *Linux\_Attacker*, click on “Applications”, chose
    “09 – Sniffing & Spoofing“.

<img src="./02_dhcp/media/image26.png"
style="width:7.26806in;height:3.08333in" />

1.  Initiate unified sniffing from network interface card by pressing
    Ctrl+U

<img src="./02_dhcp/media/image27.png"
style="width:7.26806in;height:1.76042in" />

1.  Pick eth0 interface and click “OK”

<img src="./02_dhcp/media/image28.png"
style="width:7.26806in;height:3.19792in" />

1.  From the selection of “Mitm” attacks, choose “DHCP Spoofing”

<img src="./02_dhcp/media/image29.png"
style="width:7.26806in;height:2.30208in" />

1.  Configure fake DHCP server (by specifying pool 192.168.1.10-20,
    subnet mask 255.255.255.0 and DNS server as attacker’s IP address
    192.168.1.101, default gateway is automatically *Linux\_Attacker*)
    and initiate attack by pressing “OK” button

<img src="./02_dhcp/media/image30.png"
style="width:7.26806in;height:3.4375in" />

1.  Ask for address lease on *VPC\_Victim2*

VPCS&gt; ip dhcp

VPCS&gt; show ip

<img src="./02_dhcp/media/image31.png"
style="width:6.2351in;height:2.88644in" />

1.  *VPC\_Victim2* is using illegitimate IP address. Moreover, it’s
    default gateway and DNS server is *Linux\_Attacker*. Hence,
    *Linux\_Attacker* effectively acts as man-in-the-middle for non-LAN
    traffic and DNS resolution

### Deploy DHCP snooping 

1.  Check CAM table of *Switch*, because employing PortSecurity would
    also help a lot for this type of attack

<img src="./02_dhcp/media/image32.png"
style="width:6.88542in;height:4.52083in" />

1.  Hence, deploy PortSecurity on client’s port allowing only single MAC
    address to be present and any other traffic would be blocked

Switch&gt; enable

Switch# configure enable

Switch(config)# interface range e0/1-3

Switch(config-if)# switchport mode access

Switch(config-if)# switchport port-security

Switch(config-if)# switchport port-security maximum 1

Switch(config-if)# switchport port-security violation restrict

Switch(config-if)# exit

Switch(config)# do show port-security

<img src="./02_dhcp/media/image33.png"
style="width:7.26806in;height:1.99514in" />

1.  Configure DHCP Snooping for all VLANs on the switch (which is
    currently just default VLAN 1)

Switch(config)# ip dhcp snooping

Switch(config)# ip dhcp snooping vlan 1-4094

1.  Mark *Switch* interface as trusted for DHCP snooping, which means
    that behind this port is DHCP router

Switch(config)# interface e0/0

Switch(config-if)# ip dhcp snooping trust

Switch(config-if)# ip dhcp snooping limit rate 5

1.  Verify configuration on *Switch*

Switch(config)# end

Switch# show ip dhcp snooping

<img src="./02_dhcp/media/image34.png"
style="width:6.88542in;height:4.02083in" />

1.  Configure DHCP Snooping on *Router*

Router# configure terminal

Router(config)# ip dhcp relay information trust-all

Router(config)# end

1.  Clear DHCP address bindings on *Router*

Router# clear ip dhcp bindings \*

Router# clear ip dhcp remembered bindings \*

Router# show ip dhcp bindings

<img src="./02_dhcp/media/image35.png"
style="width:6.88542in;height:1.52083in" />

### Verify DHCP snooping operation

1.  Renew IP address leases on *VPC\_Victim1*

<img src="./02_dhcp/media/image36.png"
style="width:6.88542in;height:1.1875in" />

1.  Perform attack on *Linux\_Attacker*

<img src="./02_dhcp/media/image37.png"
style="width:7.26806in;height:5.48958in" />

1.  PortSecurity protects *Switch* and *Router* against DoS.

<img src="./02_dhcp/media/image38.png"
style="width:7.26806in;height:1.99514in" />

1.  Cancel this attack and close Yersinia.

2.  Open Ettercap, switch to unified bridging (Ctrl+U) and setup spoof
    DHCP server functionality (“Mitm -&gt; DHCP Spoofing”)

<img src="./02_dhcp/media/image30.png"
style="width:7.26806in;height:3.4375in" />

1.  DHCP Snooping on *Switch* tracks DHCP messages and binding of
    addresses. Also DHCP Snooping discards traffic from illegitimate
    DHCP server on *Linux\_Attacker*, thus protecting others from its
    influence

<img src="./02_dhcp/media/image39.png"
style="width:7.26806in;height:1.53889in" />

1.  Apply for address lease on *VPC\_Victim2*

VPCS&gt; ip dhcp

<img src="./02_dhcp/media/image40.png"
style="width:6.88542in;height:1.02083in" />

1.  Check DHCP bindings on *Router*

<img src="./02_dhcp/media/image41.png"
style="width:6.88542in;height:1.85417in" />

1.  Check DHCP Snooping bindings on *Switch*

<img src="./02_dhcp/media/image42.png"
style="width:7.26806in;height:1.69097in" />
