# Lab 3: Platform Designer

## Deliverables:

**[Demo Video](https://youtu.be/cV5NDo82Nw4)**

![Running C on the DE10](./assets/lab_3_1.png)

## Checklist:


Before powering on the DE10:

Is the `NFS` server active?

`systemctl status nfs-server.service`

Is the `TFTP` server active?

`systemctl status tftp-hpa.socket`

Is ethernet plugged in and set to 192.168.1.10?

`ip addr show`

Is USB plugged in above the Ethernet port?

`sudo dmesg -w`

## Quick Reference:

Set a static IP:
```bash
sudo ip addr flush dev enp42s0
sudo ip addr add 192.168.1.10/24 dev enp42s0
sudo ip link set enp42s0 up
```

Then check:
```bash
ip addr show enp42s0
# should show: `inet 192.168.1.10/24 scope global enp42s0`
```

---

List connected USB devices:
```bash
ls /dev/ttyUSB*
```

Or see a log of connections (USB, Ethernet, etc) with `dmesg`
```bash
sudo dmesg -w
```

Interact with USB0 device via `screen`:
```bash
#change "USB0" if needed!
sudo screen /dev/ttyUSB0 115200
```

---

Check tftp status:
```bash
systemctl list-unit-files | grep tftp
```

For more information on a process:
```bash
systemctl status tftp-hpa.socket
```

You can also open the journald in a new terminal:
```bash
sudo journalctl -u tftp-hpa.socket -f
```

If the tftp server closes instantly (e.g. the DE10 is timing out tftp transfer, and logs are showing the connection was open for <1s), force an open `tftp-hpa` process:
```bash
# (note the `--foreground` flag keeps the connection from closing) 
sudo /usr/bin/in.tftpd --foreground --listen --user nobody --address 0.0.0.0:69 --secure -vvv /srv/tftp &
```

---

Copy file a file to DE10
```bash
cp hello.c /srv/nfs/de10nano/ubuntu-rootfs/home/soc/
```

Compile and run on DE10
```bash
arm-linux-gnueabihf-gcc -o ~/hello ~/hello.c && ~/hello
```

