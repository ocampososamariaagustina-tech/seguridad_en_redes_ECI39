# CAM OVERFLOW ATTACK

## The Goal

A forwarding information base (FIB), also known as a forwarding table or
CAM table, is most commonly used in network bridging, routing, and
similar functions to find the proper interface to which the input
interface should forward a packet. It is a dynamic table that maps MAC
addresses to ports. It is the essential mechanism that separates network
switches from network hubs.

Attacker may spoof fake Ethernet frames and overload CAM table of
switch. Due to this, Switch performance rapidly decreases and switch may
start to flood some traffic as hub. Port-security which limits a number
of learned MAC addresses is the countermeasure against this type o
attack.

We will successfully test the attack first and then apply port-fast on
the switch and see how it works.

## Topology

<img src="./01_cam/media/image1.png"
style="width:3.99167in;height:3.975in" />

## Scenario

1.  Initial setup of topology on *Switch*

2.  Initial setup of topology on *VPC\_Victims*

3.  Perform CAM overflow attack

4.  Deploy PortSecurity

5.  Verify PortSecurity operation

### Initial setup of topology on Switch

1.  *Switch* port must be access port connecting end-hosts

> Switch&gt; **enable**
>
> Switch# **configure terminal**
>
> Switch(config)# **interface range e0/0-3**
>
> Switch(config-if)# **switchport mode access**

1.  Check the content of CAM table

> Switch(config-if)# **end**
>
> Switch# **show mac address-table**

<img src="./01_cam/media/image2.png"
style="width:6.3in;height:2.00139in" />

### Initial setup of topology on victims

1.  Assign IP address to *VPC\_Victim1*

> VPCS&gt; **ip 192.168.1.101/24 192.168.1.1**

1.  Assign IP address to *VPC\_Victim2*

> VPCS&gt; **ip 192.168.1.102/24 192.168.1.1**

1.  Try to ping between victims

> VPCS&gt; **ping 192.168.1.102**

<img src="./01_cam/media/image3.png"
style="width:6.3in;height:2.14583in" />

### Perform CAM Overflow attack 

1.  First logon on to attacker’s computer, username “root”, password
    “toor”

    1.  Use GUI

    2.  Alternatively, use CLI by pressing Ctrl+Alt+F1

2.  Open terminal

3.  Execute program **macof**

<img src="./01_cam/media/image4.png"
style="width:6.3in;height:4.1875in" />

<img src="./01_cam/media/image5.png"
style="width:6.3in;height:3.46111in" />

1.  Attacker’s computer starts to spoof nonsentic Ethernet frames to
    various addresses and *Switch*’s CPU overloads (you can issue any
    command on Switch)

<img src="./01_cam/media/image6.png"
style="width:6.3in;height:2.60417in" />

1.  Observe the ping time between victims increases

<img src="./01_cam/media/image7.png"
style="width:6.3in;height:2.60417in" />

> If you will keep attack running for a while, pings might even get lost

<img src="./01_cam/media/image8.png"
style="width:6.3in;height:2.89583in" />

1.  Cancel attack by typing Ctrl+C on attacker and show *Switch*’s CAM
    table

> Switch# **show mac address-table**

<img src="./01_cam/media/image9.png"
style="width:6.3in;height:2.60417in" />

<img src="./01_cam/media/image10.png"
style="width:6.3in;height:2.60417in" />

### Deploy portsecurity on *Switch* 

1.  Configure it on interfaces

> Switch(config)# **interface range e0/0-3**
>
> Switch(config-if)# **switchport port-security**
>
> Switch(config-if)# **switchport port-security violation shutdown**
>
> Switch(config-if)# **switchport port-security maximum 2**
>
> Switch(config-if)# **end**

1.  Clear currently full CAM table and verify

> Switch# **clear mac address-table dynamic**
>
> Switch# **show mac address-table**

<img src="./01_cam/media/image11.png"
style="width:6.3in;height:2.60417in" />

1.  Verify configuration

> Switch# **show port-security**

<img src="./01_cam/media/image12.png"
style="width:6.3in;height:2.60417in" />

**  
**

### Verify PORTSecurity operation

1.  Once again issue **macof** in attacker’s terminal

2.  Switch immediately shutsdown attacker’s port and attacker is
    isolated from the network. Observe syslog messages notifying about
    this event.

<img src="./01_cam/media/image13.png"
style="width:6.3in;height:2.60417in" />

1.  Number of port-security violation has increased

<img src="./01_cam/media/image14.png"
style="width:6.3in;height:2.75694in" />

1.  Traffic between victims flows uninterrupted

<img src="./01_cam/media/image15.png"
style="width:6.3in;height:2.60417in" />

1.  Port is in error-disabled mode and administrator must manually
    reenable interface in order to make it operational.

> Switch# **show interface status err-disable**
>
> Switch# **configure terminal**
>
> Switch(config)# **interface e0/0**
>
> Switch(config-if)# **shutdown**
>
> Switch(config-if)# **no shutdown**

<img src="./01_cam/media/image16.png"
style="width:6.3in;height:2.75694in" />
