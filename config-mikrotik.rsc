# 2026-12-16 13:15:21 by RouterOS 7.22
# software id = G00H-TBEI
#
# model = RB941-2nD
# serial number = 661606321E07
/interface wireless
set [ find default-name=wlan1 ] ssid=MikroTik
/interface wireless security-profiles
set [ find default=yes ] supplicant-identity=MikroTik
/ip pool
add name=dhcp_pool0 ranges=10.10.10.2-10.10.10.254
/queue tree
add max-limit=10M name=Total-Download parent=global
/queue type
add kind=pcq name=pcq-down pcq-classifier=dst-address
/queue tree
add max-limit=10M name=Limit-Klien-PCQ packet-mark=pkt-klien parent=\
    Total-Download queue=pcq-down
/ip address
add address=10.10.10.1/24 comment=LAN-Klien interface=ether3 network=\
    10.10.10.0
add address=192.168.10.2/24 interface=ether1 network=192.168.10.0
add address=192.168.20.2/24 comment=WAN2-Bacup interface=ether2 network=\
    192.168.20.0
/ip dhcp-client
add interface=ether1 name=client1
/ip dhcp-server
add address-pool=dhcp_pool0 disabled=yes interface=ether3 name=dhcp1
/ip dhcp-server network
add address=10.10.10.0/24 gateway=10.10.10.1
/ip dns
set allow-remote-requests=yes servers=8.8.8.8,1.1.1.1
/ip firewall mangle
add action=mark-packet chain=forward connection-mark=con-klien \
    new-packet-mark=pkt-klien passthrough=no
add action=mark-connection chain=forward new-connection-mark=con-klien \
    src-address=10.10.10.0/24
/ip firewall nat
add action=masquerade chain=srcnat out-interface=ether2
add action=masquerade chain=srcnat out-interface=ether1 src-address=\
    10.10.10.0/24
/ip route
add disabled=no dst-address=8.8.4.4/32 gateway=192.168.10.1 routing-table=\
    main scope=10
add check-gateway=ping disabled=no distance=1 dst-address=0.0.0.0/0 gateway=\
    8.8.4.4 routing-table=main target-scope=11
add disabled=no distance=2 dst-address=0.0.0.0/0 gateway=192.168.20.1 \
    routing-table=main scope=30 target-scope=10
/system clock
set time-zone-name=Asia/Jakarta