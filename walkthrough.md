# Walkthrough: Lazarus & Free Pascal Windows Skills Library

สร้างและจัดระเบียบห้องสมุดทักษะ (Skills Library) สำหรับ Lazarus IDE และ Free Pascal Compiler บนแพลตฟอร์ม Windows ในโฟลเดอร์ `lazarus-skills` เพื่อเลียนแบบโครงสร้างและมาตรฐานของ `TRAE-Skills-main.original` พร้อมทั้งระบุหัวเรื่องแบบทวิภาษา (อังกฤษ-ไทย)

---

## 🛠️ การดำเนินการ / Implementation Details

เราได้สร้างทักษะทั้งหมด 19 ทักษะหลัก ครอบคลุมสถาปัตยกรรม, ส่วนติดต่อผู้ใช้ (LCL), ส่วนควบคุมระบบและฐานข้อมูล, การดีบักและปรับปรุงประสิทธิภาพ, การนำส่งอัตโนมัติ (CI/CD), ความปลอดภัย และการทดสอบยูนิต โดยแบ่งโครงสร้างโฟลเดอร์ให้สอดคล้องกับต้นฉบับ ดังนี้:

### 1. โครงสร้างโฟลเดอร์ / Folder Structure
```
lazarus-skills/
├── README.md                          # ดัชนีหลักอธิบายการใช้งาน (Bilingual)
├── metadata.json                      # เมทาดาตาแสดงรายชื่อทักษะและแท็กทั้งหมด
├── ai_engineering/
│   └── AI_API_Integration.md          # การเชื่อมต่อ OpenAI, Gemini, Ollama API
├── architecture/
│   ├── Clean_Architecture_Pascal.md   # คลีนอาร์คิเทกเจอร์ในภาษาปาสคาล
│   ├── Design_Patterns_Pascal.md      # ดีไซน์แพทเทิร์น GoF ใน Object Pascal
│   ├── Modular_Architecture_Pascal.md # ระบบยูนิต แพ็กเกจ และแก้ uses วนลูป
│   ├── SOLID_Design_Pascal.md         # หลักการออกแบบ SOLID ด้วย interfaces
│   ├── Domain_Driven_Design_Pascal.md # โครงสร้าง DDD และ Value Objects แบบ record
│   └── MVC_MVVM_Pascal.md             # ดีคัปปลิ้งโมเดลและตรรกะออกจาก Form
├── backend/
│   ├── Database_Integration_SQLdb.md  # ธุรกรรมและการใช้งาน SQLite/RDBMS ผ่าน SQLdb
│   ├── Windows_Services_Daemon.md     # พัฒนาวินโดวส์เซอร์วิสเบื้องหลังด้วย LazDaemon
│   ├── REST_API_Server.md             # สร้างเซิร์ฟเวอร์ด้วย fpWeb และ fpjson/jsonparser
│   ├── ORM_mORMot_Pascal.md           # การทำ ORM ผ่านระบบ RTTI ไม่ใช้ SQL
│   └── SOA_REST_Migration.md          # การย้ายจาก SOAP XML เป็น REST JSON API
├── code_management/
│   ├── Debugging_Diagnostics_GDB_FpDebug.md # ดีบักด้วย FpDebug และ heaptrc
│   ├── Optimization_Performance_FPC.md      # ปรับแต่งค่าคอมไพเลอร์และเขียนโค้ดเร็ว
│   ├── Refactoring_Pascal_Code.md           # ใช้ CodeTools ในการรีแฟกเตอร์
│   └── Legacy_Code_Migration.md             # ย้ายโค้ดเดลฟายเข้าสู่ LCL/FPC
├── devops/
│   └── Build_Automation_Lazbuild.md   # คอมไพล์โปรเจกต์อัตโนมัติด้วย lazbuild.exe
├── documentation/
│   └── Documenting_FPDoc.md           # การเขียนเอกสารประกอบด้วย fpdoc
├── frontend/
│   ├── LCL_Fundamentals.md            # พื้นฐาน LCL วงจรฟอร์ม และ High-DPI
│   ├── Custom_Component_Development.md # พัฒนาคอนโทรลไอคอนลากวางลง IDE
│   ├── Responsive_Desktop_UI.md       # เลย์เอาต์ยืดหยุ่นด้วย Align/Anchors/Panels
│   └── Lazarus_Layout_Management.md   # การออกแบบตัวจัดการเลย์เอาต์ ป้องกันวงจรคำนวณขนาดซ้ำซ้อน และไฟล์ .pas/.lfm
├── security/
│   └── Secure_Coding_Pascal.md        # ความปลอดภัย RAM และใช้ CryptProtectData (DPAPI)
└── testing/
    └── Unit_Testing_FPCUnit.md        # ยูนิตเทสด้วยคลาส TTestCase ของ FPCUnit
```

---

## 📌 จุดเด่นของผลลัพธ์ / Key Highlights

1. **Bilingual Headings / หัวเรื่องสองภาษา**: ทุกหัวเรื่องของเอกสารและดัชนีมีภาษาอังกฤษและภาษาไทยควบคู่กันเพื่อสรุปความเข้าใจของทักษะ (เช่น `# Skill: Clean Architecture in Object Pascal / คลีนอาร์คิเทกเจอร์ในอ็อบเจกต์ปาสคาล`)
2. **Windows Platform Focused / เน้นระบบปฏิบัติการ Windows**: ซอร์สโค้ดและไลบรารีทุกส่วนเน้นบนแพลตฟอร์ม Windows 64-bit/x64 เช่น การเรียกใช้งานไดนามิกลิงก์ไลบรารี (`crypt32.dll` สำหรับ DPAPI, `sqlite3.dll` สำหรับฐานข้อมูล) และการเรียกใช้คำสั่งดีบักเกอร์ FpDebug/heaptrc บน Windows
3. **Lazarus Ecosystem Aligned / ดัดแปลงเข้ากับ LCL/FPC**: แปลงแนวคิดสายเว็บและมือถือ (เช่น Frontend Error boundary, npm/Jest, CSS Grid) ให้สอดคล้องกับเครื่องมือเดสก์ท็อปปาสคาลจริง เช่น LCL Layout panels, FPCUnit, และ lazbuild
4. **Code Quality / ความถูกต้องของตัวอย่างโค้ด**: โค้ดตัวอย่างเขียนตามมาตรฐาน Object Pascal ปัจจุบัน (`{$mode objfpc}{$H+}`) ป้องกันบั๊ก Access Violation และการดูแลหน่วยความจำรั่วไหลด้วย `try...finally`
