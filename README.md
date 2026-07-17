# Ouster LiDAR Sensor Network Connection Guide

This guide describes how to configure your network interface to establish communication with Ouster LiDAR sensors (e.g., OS0, OS1, OS2) over a direct Ethernet connection on both **Windows** and **Linux**, and documents how this diagnostic task was resolved.

---

## 1. Network Architecture Overview

Ouster LiDAR sensors utilize the **IPv4 Link-Local (APIPA)** protocol (`169.254.0.0/16` range) by default when directly connected to a computer via an Ethernet cable without a DHCP server (e.g., a router or switch).

* **LiDAR Behavior:** In the absence of a DHCP server, the sensor assigns itself an address in the `169.254.x.x` subnet.
* **Computer Behavior:** If your computer's Ethernet port has a static IP address configured in a different range (such as `192.168.102.x`), the two devices will be on separate subnets and cannot communicate.
* **Resolution:** Your computer's Ethernet interface must be configured to have an IP address within the `169.254.x.x` subnet (with subnet mask `255.255.0.0`).

---

## 2. Windows Configuration

### Method A: Automated Script (Recommended)
We have generated a custom script in your directory to automate this.
1. Locate [SetupSensorNetwork.bat](file:///C:/Users/band01/.gemini/antigravity/scratch/SetupSensorNetwork.bat) (or run the shortcut in your open explorer window).
2. Right-click the file and select **Run as administrator**.
3. The script will automatically add a secondary link-local IP (`169.254.1.10`) to your interface, preserving your existing configuration, and launch the Ouster web dashboard.

### Method B: Manual PowerShell Command
Open an elevated **PowerShell (Admin)** window and run:
```powershell
New-NetIPAddress -InterfaceAlias "Ethernet" -IPAddress 169.254.1.10 -PrefixLength 16
```
*(This appends a secondary IP to your "Ethernet" interface, keeping your static IP active).*

### Method C: Windows GUI Configuration
1. Press `Win + R`, type `ncpa.cpl`, and hit **Enter**.
2. Right-click your **Ethernet** adapter and choose **Properties**.
3. Select **Internet Protocol Version 4 (TCP/IPv4)** and click **Properties**.
4. Click **Advanced...** under the IP Settings tab.
5. Click **Add...** under *IP Addresses* and enter:
   * **IP Address:** `169.254.1.10`
   * **Subnet Mask:** `255.255.0.0`
6. Click **OK** to save.

---

## 3. Linux Configuration

On Linux, you can configure link-local networking using either terminal utilities or NetworkManager.

### Method A: Terminal (iproute2)
1. Identify your Ethernet interface name (e.g., `eth0`, `enp3s0`):
   ```bash
   ip link show
   ```
2. Assign a link-local IP address to the interface:
   ```bash
   sudo ip addr add 169.254.1.10/16 dev <interface_name>
   ```
3. Bring the interface up (if not already active):
   ```bash
   sudo ip link set <interface_name> up
   ```

### Method B: NetworkManager Command Line (nmcli)
To configure the connection to automatically run in Link-Local (APIPA) mode:
```bash
# Modify existing connection
sudo nmcli connection modify <connection_name> ipv4.method link-local
sudo nmcli connection up <connection_name>
```

### Method C: NetworkManager GUI (Ubuntu/Debian/Fedora)
1. Open **Network Settings** and click the gear icon next to your Wired connection.
2. Navigate to the **IPv4** tab.
3. Change the IPv4 Method from *Automatic (DHCP)* to **Link-Local Only** (or *Shared to other computers*).
4. Click **Apply** and toggle the connection off and on.

---

## 4. How the Task Was Completed

Here is the step-by-step walkthrough of how we diagnosed and resolved the connection block:

```mermaid
graph TD
    A[Start Diagnostics] --> B[Run ipconfig /all]
    B --> C{Identify Ethernet Settings}
    C -->|Static IP 192.168.102.3| D[Check ARP Cache table via arp -a]
    D --> E{Detect APIPA IP 169.254.224.225}
    E -->|Lookup MAC bc-0f-a7| F[Confirm Ouster LiDAR Sensor]
    F --> G[Diagnose Subnet Mismatch]
    G --> H[Create Setup Scripts & Guide]
```

### Step 1: System Inspection
We ran `ipconfig /all` to query all host network adapters. We discovered that your wireless network was on the `192.168.1.x` subnet, but your physical network adapter (`Intel(R) Ethernet Connection I219-LM`) was hardcoded to a static IP address of **`192.168.102.3`** with no gateway.

### Step 2: Device Discovery (ARP Table Cache)
We queried the active network neighbor list using `arp -a`. We observed a dynamic entry communicating on the Ethernet adapter's interface:
* **IP Address:** `169.254.224.225`
* **MAC Address:** `bc-0f-a7-00-02-ce`

### Step 3: Manufacturer Verification
We performed a lookup on the MAC address Organizationally Unique Identifier (OUI) `bc-0f-a7`, which returned **Ouster**, confirming that an Ouster LiDAR sensor was connected and attempting to speak to the computer.

### Step 4: Automating the Remedy
Knowing the host security restrictions prevented us from directly modifying network configurations, we created:
* [SetupSensorNetwork.ps1](file:///C:/Users/band01/.gemini/antigravity/scratch/SetupSensorNetwork.ps1): Contains logic to verify the interface and add the secondary address.
* [SetupSensorNetwork.bat](file:///C:/Users/band01/.gemini/antigravity/scratch/SetupSensorNetwork.bat): Automates the run-as-administrator privilege request.
* We opened File Explorer directly to `C:\Users\band01\.gemini\antigravity\scratch` so you can launch the script with a double-click.
