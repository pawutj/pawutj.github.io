---
title: "{{ replace .Name "-" " " | title }}"
date: {{ .Date }}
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

## Overview

Short summary of the box and the overall path: how the foothold is found, how the user and root flags are obtained, and anything notable about the machine.

## Recon

### nmap

```bash
nmap -sC -sV -oA scans/initial <IP>
```

```text
paste nmap output here
```

### Enumeration

Describe what each open service reveals (web app, directories, versions, etc).

## Foothold

Describe the vulnerability found and the exploitation steps to get an initial shell.

```bash
# exploit commands here
```

{{< spoiler title="User Flag" >}}
```text
cat /home/<user>/user.txt
```
{{< /spoiler >}}

## Privilege Escalation

Describe enumeration for privesc (sudo -l, SUID binaries, cron jobs, etc.) and the steps taken to escalate to root.

```bash
# privesc commands here
```

{{< spoiler title="Root Flag" >}}
```text
cat /root/root.txt
```
{{< /spoiler >}}

## Lessons Learned

Key takeaways from the box — techniques, tools, or concepts worth remembering.
