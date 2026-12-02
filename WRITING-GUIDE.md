# คู่มือเขียนบล็อก Walkthrough

## 1. ดูผลลัพธ์ก่อน (preview ในเครื่อง)

เปิดเทอร์มินัลใหม่ (เพื่อให้ PATH ของ Hugo อัปเดต) แล้วรัน:

```
hugo server -D
```

- `-D` = แสดง draft ด้วย (ถ้าไม่ใส่จะเห็นแต่โพสต์ที่ `draft: false`)
- เปิดเบราว์เซอร์ไปที่ `http://localhost:1313/`
- แก้ไฟล์ markdown แล้ว save → หน้าเว็บ reload อัตโนมัติ ไม่ต้อง restart server
- หยุด server ด้วย `Ctrl+C` ในเทอร์มินัลนั้น

## 2. เริ่มเขียนโพสต์ใหม่

### 2.1 สร้างไฟล์จาก archetype

```
hugo new posts/<ชื่อ-box>.md
```

เช่น `hugo new posts/htb-blue.md` → ได้ไฟล์ `content/posts/htb-blue.md` พร้อมโครงเทมเพลตจาก `archetypes/posts.md` ให้อัตโนมัติ

### 2.2 แก้ front matter ด้านบนไฟล์

- `title`, `date` — ใส่ให้ถูก
- `categories` — เช่น `["HackTheBox"]` หรือ `["TryHackMe"]`
- `tags` — technique ที่ใช้ เช่น `["windows", "smb", "eternalblue"]`
- `draft: true` — ตอนเขียนยังไม่จบให้คงเป็น `true` (ไม่โชว์ตอน build จริง แต่เห็นได้ใน preview ด้วย `-D`) พอพร้อม publish ค่อยเปลี่ยนเป็น `false`

### 2.3 แก้กล่องข้อมูล box ด้านบน

```
{{< boxinfo platform="HackTheBox" os="Linux" difficulty="Easy" ip="10.10.11.x" points="20" release="2026-01-01" >}}
```

### 2.4 เขียนเนื้อหาแต่ละ section

ตามโครงที่มีอยู่แล้ว: Overview → Recon → Foothold → Privilege Escalation → Lessons Learned
ใส่คำสั่งและผลลัพธ์ในกล่องโค้ด:

```bash
nmap -sC -sV -oA scans/initial <IP>
```

### 2.5 ซ่อน flag ด้วย spoiler (คลิกเพื่อเปิด)

```
{{< spoiler title="User Flag" >}}
cat /home/user/user.txt
{{< /spoiler >}}
```

### 2.6 เพิ่มรูปภาพ

เก็บไฟล์รูปไว้ที่ `static/images/<box-name>/` แล้วอ้างอิงใน markdown:

```
![คำอธิบายรูป](/images/<box-name>/screenshot1.png)
```

## 3. Publish ขึ้นเว็บจริง

เปลี่ยน `draft: false` ในไฟล์โพสต์ แล้ว:

```
git add content/posts/<ไฟล์>.md
git commit -m "Add writeup: <box name>"
git push
```

push แล้ว GitHub Actions จะ build + deploy ขึ้น `https://pawutj.github.io/` ให้อัตโนมัติ

## 4. สไตล์การเขียน: ห้าม wall of text

เป้าหมายคือให้คนอ่านสแกนได้เร็วแบบโพสต์บน Medium ไม่ใช่พารากราฟยาวๆ ต่อกัน

- **ขึ้นหัวข้อย่อยถี่ๆ** — ทุก 2-3 ประเด็นให้ใส่ `###` หรือ `####` คั่น ไม่ปล่อยให้เนื้อหาไหลต่อกันเป็นหน้ากระดาษ
- **ใช้ `- ` นำประโยคเสมอ** — เขียนเป็น bullet list แทนพารากราฟ แม้จะเป็นการอธิบายขั้นตอนหรือเหตุผลก็ตาม
- **1 bullet = 1 ความคิดเดียว** — ประโยคสั้น ไม่เกิน 1-2 บรรทัด ถ้ายาวเกินให้ตัดเป็นหลาย bullet
- **bold คำสำคัญ** — ใช้ `**...**` เน้นคำ/เทคนิคหลักในแต่ละ bullet ให้คนสแกนจับประเด็นได้ไว

ตัวอย่างการแปลงพารากราฟให้เป็นสไตล์นี้:

ก่อน (wall of text):
```
พบว่า port 445 เปิดอยู่และรองรับ SMB เวอร์ชันเก่าที่มีช่องโหว่ จึงลองใช้ exploit ที่เกี่ยวข้องกับ EternalBlue และพบว่าเครื่องเป้าหมายไม่ได้แพตช์ จึงสามารถรันโค้ดได้จากระยะไกลและได้ shell กลับมาที่เครื่องเรา
```

หลัง (bullet style):
```
- **port 445 (SMB)** เปิดอยู่ และใช้เวอร์ชันเก่าที่มีช่องโหว่
- ลองยิง **EternalBlue exploit** เพราะตรงกับ version ที่ nmap scan เจอ
- เครื่องเป้าหมาย **ไม่ได้แพตช์** → รันโค้ดได้จากระยะไกล
- ได้ **reverse shell** กลับมาที่เครื่องเรา
```
