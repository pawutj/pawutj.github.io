---
title: "Htb Active"
date: 2026-12-02T02:50:55+07:00
draft: true
author: "pawutj"
categories: ["HackTheBox"]
tags: ["linux", "nmap"]
cover:
  image: ""
  alt: ""
  caption: ""
---

{{< boxinfo platform="HackTheBox" os="Linux" difficulty="Easy" ip="10.10.11.0" points="20" release="2026-01-01" >}}



## Recon

### nmap

```bash
nmap -sC -sV -T4 10.129.55.206 -vv
```

```text
PORT      STATE SERVICE       REASON          VERSION
53/tcp    open  domain        syn-ack ttl 127 Microsoft DNS 6.1.7601 (1DB15D39) (Windows Server 2008 R2 SP1)
| dns-nsid:
|_  bind.version: Microsoft DNS 6.1.7601 (1DB15D39)
88/tcp    open  kerberos-sec  syn-ack ttl 127 Microsoft Windows Kerberos (server time: 2026-10-15 18:15:34Z)
135/tcp   open  msrpc         syn-ack ttl 127 Microsoft Windows RPC
139/tcp   open  netbios-ssn   syn-ack ttl 127 Microsoft Windows netbios-ssn
389/tcp   open  ldap          syn-ack ttl 127 Microsoft Windows Active Directory LDAP (Domain: active.htb, Site: Default-First-Site-Name)
445/tcp   open  microsoft-ds? syn-ack ttl 127
464/tcp   open  kpasswd5?     syn-ack ttl 127
593/tcp   open  ncacn_http    syn-ack ttl 127 Microsoft Windows RPC over HTTP 1.0
636/tcp   open  tcpwrapped    syn-ack ttl 127
3268/tcp  open  ldap          syn-ack ttl 127 Microsoft Windows Active Directory LDAP (Domain: active.htb, Site: Default-First-Site-Name)
3269/tcp  open  tcpwrapped    syn-ack ttl 127
49152/tcp open  msrpc         syn-ack ttl 127 Microsoft Windows RPC
49153/tcp open  msrpc         syn-ack ttl 127 Microsoft Windows RPC
49154/tcp open  msrpc         syn-ack ttl 127 Microsoft Windows RPC
49155/tcp open  msrpc         syn-ack ttl 127 Microsoft Windows RPC
49157/tcp open  ncacn_http    syn-ack ttl 127 Microsoft Windows RPC over HTTP 1.0
49158/tcp open  msrpc         syn-ack ttl 127 Microsoft Windows RPC
49165/tcp open  msrpc         syn-ack ttl 127 Microsoft Windows RPC
Service Info: Host: DC; OS: Windows; CPE: cpe:/o:microsoft:windows_server_2008:r2:sp1, cpe:/o:microsoft:windows

Host script results:
| smb2-time:
|   date: 2026-10-15T18:16:31
|_  start_date: 2026-10-15T18:09:35
| smb2-security-mode:
|   2.1:
|_    Message signing enabled and required
| p2p-conficker:
|   Checking for Conficker.C or higher...
|   Check 1 (port 59249/tcp): CLEAN (Couldn't connect)
|   Check 2 (port 58763/tcp): CLEAN (Couldn't connect)
|   Check 3 (udp 32395/udp): CLEAN (Timeout)
|   Check 4 (port 52302/udp): CLEAN (Failed to receive data)
|_  0/4 checks are positive: Host is CLEAN or ports are blocked
|_clock-skew: -1m07s

NSE: Script Post-scanning.
```
- domain `active.htb`
- มี `LDAP`, `SMB`
- `smb2-security-mode` : `Message signing enabled and required` เบื้องต้นคือ `SMB relay` ไม่ได้  

### enum4linux 

- เพราะ `Enum` มีหลาย `Channel` (`SMB`, `LDAP`, `RPC`, etc.) เจ้าของบทความจึงเลือกใช้  `enum4linux` ที่เป็น Tool ที่สามารถ `Enum` ได้หลายๆ Channel พร้อมกันครับ
- หลายคนใช้ `enum4linux -a` เพื่อ `Enum` ทั้งหมดเลย แต่เจ้าของบทความคิดว่า `Log` จะยาวมาก เลยเลือกที่จะ `Enum` ไปทีละหมวดครับ (`-U`, -`S`,etc.)
- ต่อให้เราไม่มี `credential` เลย เราสามารถลอง `Enum` ด้วย `Anonymous` ได้นะครับ มีความเป็นไปได้ว่า ทาง Server อาจจะ `misconfig` ให้เข้าถึงข้อมูลบางอย่าง โดยไม่ต้องมี `credential` 
```bash
enum4linux -U  10.129.55.206
```
- `-U` เป็นการ `Enum` รายชื่อ `user` อย่างไรก็ตาม เราไม่ได้รายชื่อ `user` มา
- ซึ่งไม่ใช่เรื่องผิดปกติอะไร `Windows` มักตั้ง default ให้ `Anonymous` ไม่สามารถเข้าถึง `user` ได้ครับ
```bash
enum4linux -S  10.129.55.206
```
```text
        Sharename       Type      Comment
        ---------       ----      -------
        ADMIN$          Disk      Remote Admin
        C$              Disk      Default share
        IPC$            IPC       Remote IPC
        NETLOGON        Disk      Logon server share
        Replication     Disk
        SYSVOL          Disk      Logon server share
        Users           Disk
Reconnecting with SMB1 for workgroup listing.
Unable to connect with SMB1 -- no workgroup available

[+] Attempting to map shares on 10.129.55.206

//10.129.55.206/ADMIN$        Mapping: DENIED Listing: N/A Writing: N/A
//10.129.55.206/C$            Mapping: DENIED Listing: N/A Writing: N/A
//10.129.55.206/IPC$          Mapping: OK Listing: DENIED Writing: N/A
//10.129.55.206/NETLOGON      Mapping: DENIED Listing: N/A Writing: N/A
//10.129.55.206/Replication   Mapping: OK Listing: OK Writing: N/A
//10.129.55.206/SYSVOL        Mapping: DENIED Listing: N/A Writing: N/A
//10.129.55.206/Users         Mapping: DENIED Listing: N/A Writing: N/A
enum4linux complete on Thu Oct 15 14:22:43 2026
```



## Foothold

- ช่องโหว่ที่เจอ: `<ใส่ชื่อช่องโหว่/เทคนิค>`
- จุดที่เจอ: `<service/path ที่เกี่ยวข้อง>`
- ขั้นตอน exploit:
  - `<ก่อนอื่นทำอะไร>`
  - `<ตามด้วยอะไร>`
  - `<ได้ shell ตอนไหน>`

```bash
# exploit commands here
```

{{< spoiler title="User Flag" >}}
```text
cat /home/<user>/user.txt
```
{{< /spoiler >}}

## Privilege Escalation

- enumeration ที่ลองก่อน: `<sudo -l / SUID / cron / scheduled task ฯลฯ>`
- สิ่งที่เจอว่าผิดปกติ: `<finding>`
- ขั้นตอน escalate:
  - `<step 1>`
  - `<step 2>`
  - ได้ root/SYSTEM ตอนไหน: `<step สุดท้าย>`

```bash
# privesc commands here
```

{{< spoiler title="Root Flag" >}}
```text
cat /root/root.txt
```
{{< /spoiler >}}

## Lessons Learned

- **เทคนิค/เครื่องมือ** ที่ได้ใช้: `<...>`
- **สิ่งที่พลาดไปก่อน** และกว่าจะเจอทางแก้: `<...>`
- **concept** ที่ควรจำไว้ใช้กับ box อื่น: `<...>`
