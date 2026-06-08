# Skill: Legacy Code Migration / การย้ายระบบโค้ดดั้งเดิม

**Description / คำอธิบาย**: Migrating legacy Delphi VCL and Turbo Pascal code to modern Lazarus LCL and Free Pascal, using compatibility compiler directives and conversion tools. / การโอนย้ายซอร์สโค้ดจากระบบเก่าอย่าง Delphi VCL หรือ Turbo Pascal มายัง Lazarus LCL และ Free Pascal โดยอาศัยตัวช่วยแปลงโครงสร้างคำสั่ง (VCL-to-LCL Converter) และคำสั่งคอมไพเลอร์ควบคุมโหมดประยุกต์

---

## Purpose / วัตถุประสงค์
To port Delphi projects (`.dpr`, `.pas`, `.dfm`) to Free Pascal (`.lpr`, `.pas`, `.lfm`) using the automated conversion tools, adapting VCL-specific libraries to LCL, and configuring compiler compatibility modes.

เพื่อเรียนรู้วิธีการนำเข้าและย้ายซอร์สโค้ดโปรเจกต์เดิมของเดลฟายเข้าสู่ Lazarus ปรับแก้การเรียกใช้ฟังก์ชันเฉพาะทางของ VCL ให้สามารถรันร่วมกับ LCL และตั้งค่าชุดคอมไพเลอร์ให้รองรับไวยากรณ์แบบเดิมได้ราบรื่น

## When to Use / ควรใช้เมื่อใด
- When upgrading older Delphi desktop applications to run on modern Windows 64-bit platforms without purchasing Delphi licenses.
- When cross-compiling a Win32-only Delphi app to also support Linux/macOS using Lazarus's platform abstraction.
- เมื่อต้องการปรับปรุงระบบเดสก์ท็อปเก่าจาก Delphi VCL ให้สามารถคอมไพล์ทำงานได้บน Windows 64-bit และขยายผลใช้งานได้อย่างเสรี
- เมื่อต้องการย้ายโค้ดเพื่อเริ่มทำระบบครอสแพลตฟอร์ม (Cross-platform) สำหรับใช้งานบนระบบปฏิบัติการอื่นๆ

---

## Procedure / ขั้นตอนการปฏิบัติ

### 1. Using the Delphi Converter Tool / การใช้งานเครื่องมือแปลงโปรเจกต์
Lazarus IDE includes a converter tool to automate form file conversions:
1. In Lazarus, select **Tools -> Delphi Conversion -> Convert Delphi Project to Lazarus Project** (or **Convert Delphi Unit to Lazarus Unit**).
2. Select your Delphi `.dpr` or `.pas` file.
3. The converter will:
   - Convert `.dpr` program to `.lpr`.
   - Convert binary or text `.dfm` form designs to LCL text `.lfm` format.
   - Adjust standard unit names (e.g. `WinTypes`, `WinProcs` to `LCLIntf`, `LCLType`).
   - Add the `LCL` package dependency to the new `.lpi` project.

1. เข้าไปที่เมนู **Tools -> Delphi Conversion -> Convert Delphi Project to Lazarus Project**
2. เลือกไฟล์โปรเจกต์ต้นทางที่เป็น `.dpr`
3. ระบบจะสร้างโครงสร้างใหม่เพื่อแทนที่ระบบเดลฟายเดิม แปลงฟอร์มดีไซน์ `.dfm` เป็นรูปแบบหน้าจอของ Lazarus `.lfm` และเชื่อมความสัมพันธ์แพ็กเกจ LCL ให้อัตโนมัติ

### 2. Configure Delphi Compatibility Mode / การเปิดใช้โหมดความเข้ากันได้เดลฟาย
Free Pascal has a compiler directive to support Delphi syntax (such as class helpers, nested types, and generic syntax style):

At the top of your migrated unit, add:
```pascal
unit uMigratedData;

{$mode delphi}{$H+} // Set mode to delphi, and enable long string pointers

interface

uses
  SysUtils, Classes;
```

Alternatively, you can set the mode globally in **Project Options -> Compiler Options -> Parsing** by setting Syntax Mode to **Delphi**.

หรือระบุที่หัวยูนิตบรรทัดแรก: `{$mode delphi}{$H+}` เพื่อบอกคอมไพเลอร์ FPC ให้รันและเข้าใจชุดคำสั่งในรูปแบบไวยากรณ์แบบเดลฟายได้โดยตรง

### 3. Handling Platform-Specific APIs / การปรับแก้ API เฉพาะ Windows
Older Delphi code often calls the Win32 API directly using the `Windows` unit:

- **Anti-pattern**: Hardcoding Windows-only API calls.
  ```pascal
  uses Windows;
  
  procedure HideCaret(Wnd: HWND);
  begin
    Windows.HideCaret(Wnd); // Compiles on Windows only
  end;
  ```

- **Optimized approach**: Use `LCLIntf` and `LCLType` which abstract common GUI functions across Windows, macOS, and Linux:
  ```pascal
  uses LCLIntf, LCLType;
  
  procedure DisableInputCursor(Wnd: HWND);
  begin
    LCLIntf.HideCaret(Wnd); // Cross-platform compatible, works on Win32/64
  end;
  ```

If you must use Windows-specific APIs, wrap them inside compiler conditional blocks:
```pascal
{$IFDEF MSWINDOWS}
uses Windows, Registry;
{$ENDIF}
```

---

## Constraints / ข้อจำกัด
- **Third-Party Components**: The converter cannot convert closed-source Delphi third-party ActiveX or VCL components. You must find open-source equivalents in Lazarus CCR or Online Package Manager (e.g., swapping Indy, VirtualTreeView, or database connectors).
- **DFM Binary Format**: Older Delphi forms may be saved in binary DFM format. If the converter fails to read them, open the form in Delphi first, right-click, choose **View as Text**, and save before importing.

## Expected Output / ผลลัพธ์ที่คาดหวัง
A compiled Lazarus project that successfully builds the legacy application on Windows 64-bit with minimal code changes.

---

## Prompting Guidelines / แนวทางการตั้งคำถาม (Gemini/Anti-Gravity)
Use this prompt to migrate Delphi code to Lazarus:
```text
Translate the following Delphi VCL GUI code to Lazarus LCL.
Explain how to map Win32 message overrides (e.g. WM_PAINT) to cross-platform LCL handlers.
Provide compiler directives to support compilation in both Delphi and Free Pascal modes.
```

## Gemini Model Recommendation / คำแนะนำโมเดล Gemini
- **Gemini 1.5 Pro / Gemini 2.0 Pro**: Required to translate platform-specific Win32 VCL handles and map them to cross-platform LCL widgets.
- **Gemini 1.5 Flash / Gemini 2.0 Flash**: Suitable for mapping standard type changes and simple unit name renames (e.g., Winapi.Windows -> Windows).

## Verification & Test Cases / วิธีตรวจสอบและกรณีทดสอบ
1. Compile the migrated code using Lazarus IDE converter or manually command line.
2. Check that the visual controls paint correctly on Windows and event signals trigger properly.
