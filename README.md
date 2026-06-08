# Lazarus & Free Pascal Skills Library (ห้องสมุดทักษะ Lazarus & Free Pascal)

ยินดีต้อนรับสู่คลังความรู้สำหรับ **Lazarus IDE และ Free Pascal Compiler (FPC)** บนระบบปฏิบัติการ Windows ซึ่งดัดแปลงมาจากโครงสร้างของ `TRAE-Skills-main.original` เพื่อเพิ่มขีดความสามารถและสร้างมาตรฐานในการพัฒนาซอฟต์แวร์ระดับมืออาชีพ

Welcome to the **Lazarus IDE & Free Pascal Compiler (FPC)** skills library for Windows, adapted from `TRAE-Skills-main.original` to standardize and elevate native desktop software development.

---

## macOS and Package Build Notes

These notes come from the local Lazarus 4.6/FPC 3.2.2 Apple Silicon setup used
to build and test `jgd_forms_layout`. Treat them as working compatibility notes,
not universal Lazarus rules.

### Local macOS baseline

- macOS Apple Silicon uses `aarch64-darwin` FPC units and the Cocoa LCL widgetset.
- This setup used FPC 3.2.2 configured against the Xcode macOS SDK at
  `/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk`.
- Keep Lazarus source and FPC source paths explicit in IDE settings instead of
  relying on system-wide installs.
- Linux desktop builds commonly use GTK2 or Qt5/Qt6 widgetsets; confirm system
  development packages before rebuilding Lazarus there.

### Cocoa linker issue on recent macOS/Xcode

On this setup, recent Apple linker behavior can break Cocoa LCL final linking.
The symptom can look like a component installation failure, but the component may
have compiled successfully. The later Lazarus IDE rebuild fails during the final
Cocoa link with an error like:

```text
ld: malformed method list atom ... cocoawsextctrls.o
```

For Lazarus 4.6/FPC 3.2.2 here, the working linker workaround was:

```text
-k-ld_classic
```

Use it in the right place for the thing being built:

- For rebuilding Lazarus after installing a design-time package, add the option
  to the active IDE build profile or run `lazbuild --build-ide=-k-ld_classic`.
- For this local IDE, the profiles in
  `/Users/worajedt/.lazarus/miscellaneousoptions.xml` were updated to include
  `-k-ld_classic`.
- For project builds, prefer a target-scoped FPC response file instead of a
  hard-coded global option:

```text
#ifdef darwin
-k-ld_classic
#endif
```

Reference that file from Lazarus project custom options, for example
`@../macos-linker.cfg`. This keeps the workaround active on macOS while Linux
and Windows builds ignore it.

Apple marks the classic linker as deprecated, so recheck this workaround after
macOS, Xcode, Lazarus, or FPC upgrades.

### JGD Forms Layout lessons

The `jgd_forms_layout` work exposed three separate problem classes:

- Component installation: register the package path used by the project you are
  actually building. Do not confuse a local working copy with a Git checkout; the
  package link and build outputs are separate.
- IDE rebuild: if the package compiles but the IDE does not relink, suspect the
  macOS Cocoa linker issue before changing component code.
- Example projects: build every `.lpi` under `ex_*`, then verify the executable
  exists under `lib/aarch64-darwin`. Building `ex_simple` does not prove the
  other examples were built.

When code signing Lazarus-generated `.app` bundles on macOS, check the bundle
main executable before signing. Lazarus creates
`Contents/MacOS/<AppName>` as a symlink to the outer executable. Apple's
`codesign` rejects a symlink as the main bundle executable. Replace the symlink
with a regular copy of the built executable, then sign and verify the bundle.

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
