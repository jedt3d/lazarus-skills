# Lazarus & Free Pascal Skills Library (ห้องสมุดทักษะ Lazarus & Free Pascal)

ยินดีต้อนรับสู่คลังความรู้สำหรับ **Lazarus IDE และ Free Pascal Compiler (FPC)** บนระบบปฏิบัติการ Windows ซึ่งดัดแปลงมาจากโครงสร้างของ `TRAE-Skills-main.original` เพื่อเพิ่มขีดความสามารถและสร้างมาตรฐานในการพัฒนาซอฟต์แวร์ระดับมืออาชีพ

Welcome to the **Lazarus IDE & Free Pascal Compiler (FPC)** skills library for Windows, adapted from `TRAE-Skills-main.original` to standardize and elevate native desktop software development.

---

## 📍 สารบัญทักษะ / Skill Catalog

### 🤖 AI Engineering (วิศวกรรมปัญญาประดิษฐ์)
* [AI API Integration / การเชื่อมต่อบริการ AI](file:///c:/Users/sjedt/LazarusFPC/lazarus-skills/ai_engineering/AI_API_Integration.md) - การเรียกใช้งานโมเดลภาษาขนาดใหญ่ (LLM) ด้วย HTTP Client และ JSON Parser ใน FPC

### 🏗️ Architecture (สถาปัตยกรรมซอฟต์แวร์)
* [Clean Architecture / สถาปัตยกรรมแบบคลีน](file:///c:/Users/sjedt/LazarusFPC/lazarus-skills/architecture/Clean_Architecture_Pascal.md) - การแยก Layer และสร้าง Dependency Injection ในภาษา Object Pascal
* [Design Patterns / ดีไซน์แพทเทิร์น](file:///c:/Users/sjedt/LazarusFPC/lazarus-skills/architecture/Design_Patterns_Pascal.md) - การประยุกต์ใช้แนวคิด GoF Patterns เช่น Singleton, Observer, Strategy ใน FPC
* [Modular Architecture / สถาปัตยกรรมแบบโมดูล](file:///c:/Users/sjedt/LazarusFPC/lazarus-skills/architecture/Modular_Architecture_Pascal.md) - การบริหารจัดการความขึ้นต่อกัน (Dependency) ระหว่าง Units และ Packages (.lpk)
* [SOLID Design Principles / หลักการออกแบบ SOLID](file:///c:/Users/sjedt/LazarusFPC/lazarus-skills/architecture/SOLID_Design_Pascal.md) - การเขียนโค้ดแยกส่วนกันอย่างชัดเจน ยืดหยุ่น และทดสอบง่ายด้วย interfaces
* [Domain-Driven Design / การออกแบบโดยขับเคลื่อนด้วยโดเมน](file:///c:/Users/sjedt/LazarusFPC/lazarus-skills/architecture/Domain_Driven_Design_Pascal.md) - การวางโครงสร้างโปรแกรมอิงตามโดเมนธุรกิจและการทำ Value Objects แบบประหยัดแรมด้วย records
* [MVC & MVVM / รูปแบบ MVC และ MVVM](file:///c:/Users/sjedt/LazarusFPC/lazarus-skills/architecture/MVC_MVVM_Pascal.md) - วิธีแยกตรรกะและโครงสร้างส่วนติดต่อผู้ใช้ออกจากหน้า GUI หลัก

### 💻 Backend (การพัฒนาส่วนควบคุมระบบและฐานข้อมูล)
* [Database Integration (SQLdb) / การเชื่อมต่อฐานข้อมูล](file:///c:/Users/sjedt/LazarusFPC/lazarus-skills/backend/Database_Integration_SQLdb.md) - การทำงานร่วมกับ SQLite และ RDBMS ผ่านคอมโพเนนต์ SQLdb
* [Windows Services (Daemon) / การพัฒนาวินโดวส์เซอร์วิส](file:///c:/Users/sjedt/LazarusFPC/lazarus-skills/backend/Windows_Services_Daemon.md) - การเขียนโปรแกรมทำงานเบื้องหลัง (Service) บน Windows
* [REST API Server / การสร้าง REST API](file:///c:/Users/sjedt/LazarusFPC/lazarus-skills/backend/REST_API_Server.md) - การใช้ fpWeb ในการพัฒนาเว็บเซิร์ฟเวอร์แบบ RESTful
* [Object-Relational Mapping (ORM) / การทำ ORM](file:///c:/Users/sjedt/LazarusFPC/lazarus-skills/backend/ORM_mORMot_Pascal.md) - การจำลองตารางฐานข้อมูลและบันทึกอ็อบเจกต์ผ่าน RTTI โดยไม่ใช้ SQL บรรทัดคำสั่ง
* [SOA & SOAP-to-REST / สถาปัตยกรรมแบบบริการและการย้ายระบบ](file:///c:/Users/sjedt/LazarusFPC/lazarus-skills/backend/SOA_REST_Migration.md) - การย้ายระบบสื่อสารจาก SOAP XML ขนาดใหญ่ มาใช้ REST JSON API บนระบบ SOA

### 📊 Report / รายงานการประเมิน
* [Skills Assessment & Optimization Report / รายงานการประเมินและการปรับปรุงทักษะ](file:///c:/Users/sjedt/LazarusFPC/lazarus-skills/skills-reports.html) - รายงานอธิบายคุณลักษณะการประยุกต์ใช้งาน การตั้งคำถามนำร่อง และการประเมินประสิทธิภาพของแต่ละสกิล (Token, Speed, Accuracy) แบบละเอียด


### 🖥️ Frontend (การพัฒนาส่วนติดต่อผู้ใช้งานเดสก์ท็อป - LCL)
* [LCL Fundamentals / พื้นฐาน Lazarus Component Library](file:///c:/Users/sjedt/LazarusFPC/lazarus-skills/frontend/LCL_Fundamentals.md) - โครงสร้าง Form, Application Lifecycle และการจัดการ High-DPI (Scaling)
* [Custom Component Development / การพัฒนาคอมโพเนนต์ขึ้นใช้เอง](file:///c:/Users/sjedt/LazarusFPC/lazarus-skills/frontend/Custom_Component_Development.md) - วิธีสร้างแพ็กเกจ (.lpk), ลงทะเบียนคอมโพเนนต์ และติดตั้งเข้าสู่ IDE
* [Responsive Desktop UI / การออกแบบ UI ที่ยืดหยุ่น](file:///c:/Users/sjedt/LazarusFPC/lazarus-skills/frontend/Responsive_Desktop_UI.md) - การใช้ Anchors, Alignments และ Layout managers เพื่อรองรับหน้าจอทุกขนาด
* [Lazarus Layout Management / การจัดการเลย์เอาต์หน้าจอใน Lazarus](file:///c:/Users/sjedt/LazarusFPC/lazarus-skills/frontend/Lazarus_Layout_Management.md) - การออกแบบตัวจัดการเลย์เอาต์ การแก้ปัญหาการจัดขนาดหน้าจอวนซ้ำ และการซิงค์ไฟล์คู่ออกแบบ .pas/.lfm

### 📦 Code Management (การบริหารจัดการโค้ด)
* [Debugging & Diagnostics / การดีบักและตรวจวิเคราะห์](file:///c:/Users/sjedt/LazarusFPC/lazarus-skills/code_management/Debugging_Diagnostics_GDB_FpDebug.md) - การใช้ FpDebug, GDB, การดักจับหน่วยความจำรั่วไหลด้วย heaptrc
* [Optimization & Performance / การปรับแต่งประสิทธิภาพ](file:///c:/Users/sjedt/LazarusFPC/lazarus-skills/code_management/Optimization_Performance_FPC.md) - การตั้งค่าคอมไพเลอร์, การจัดสรรหน่วยความจำ และโครงสร้างข้อมูลประสิทธิภาพสูง
* [Refactoring Pascal Code / การรีแฟกเตอร์โค้ดปาสคาล](file:///c:/Users/sjedt/LazarusFPC/lazarus-skills/code_management/Refactoring_Pascal_Code.md) - เครื่องมือ CodeTools ใน Lazarus IDE สำหรับแก้ไขโครงสร้างโค้ดอย่างปลอดภัย
* [Legacy Code Migration / การย้ายระบบโค้ดดั้งเดิม](file:///c:/Users/sjedt/LazarusFPC/lazarus-skills/code_management/Legacy_Code_Migration.md) - การย้ายโค้ดจาก Delphi VCL หรือ Turbo Pascal มาสู่ Lazarus LCL บน FPC

### 🔧 DevOps (การนำส่งซอฟต์แวร์และคอมไพล์อัตโนมัติ)
* [Build Automation (lazbuild) / การคอมไพล์อัตโนมัติ](file:///c:/Users/sjedt/LazarusFPC/lazarus-skills/devops/Build_Automation_Lazbuild.md) - การทำระบบคอมไพล์แบบบรรทัดคำสั่งด้วย lazbuild.exe สำหรับ CI/CD

### 📝 Documentation (การทำเอกสารประกอบ)
* [API Documenting (FPDoc) / การสร้างเอกสารด้วย FPDoc](file:///c:/Users/sjedt/LazarusFPC/lazarus-skills/documentation/Documenting_FPDoc.md) - การใช้งาน fpdoc และการสร้างเอกสารช่วยเหลือในรูปแบบ HTML/CHM

### 🛡️ Security (ความปลอดภัย)
* [Secure Coding / การเขียนโค้ดอย่างปลอดภัย](file:///c:/Users/sjedt/LazarusFPC/lazarus-skills/security/Secure_Coding_Pascal.md) - การป้องกัน Buffer Overflow, Input Validation และการใช้ Windows Data Protection API (DPAPI)

### 🧪 Testing (การทดสอบ)
* [Unit Testing (FPCUnit) / การทำยูนิตเทส](file:///c:/Users/sjedt/LazarusFPC/lazarus-skills/testing/Unit_Testing_FPCUnit.md) - การเขียนชุดทดสอบด้วย FPCUnit Framework และการรันผลผ่าน GUI/Console
