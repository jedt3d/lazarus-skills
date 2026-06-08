# Skill: Modular Architecture in Object Pascal / สถาปัตยกรรมแบบโมดูลในอ็อบเจกต์ปาสคาล

**Description / คำอธิบาย**: Designing highly modular Pascal applications using the native unit system and Lazarus packages (.lpk) to manage dependencies and avoid circular references. / การออกแบบระบบโมดูลาร์ในภาษาปาสคาลด้วย Unit System และการสร้าง Lazarus Packages (.lpk) ในการบริหารความขึ้นต่อกันและเลี่ยงปัญหาอ้างอิงวนลูป (Circular Dependency)

---

## Purpose / วัตถุประสงค์
To organize large codebases into distinct, isolated modules (packages and units), managing dependency directions, and resolving standard Pascal circular reference issues compile-time.

เพื่อสร้างสถาปัตยกรรมซอฟต์แวร์ขนาดใหญ่ที่แยกส่วนออกจากกันอย่างอิสระ ควบคุมทิศทางของความขึ้นต่อกัน (Dependency) และรู้วิธีแก้ไขปัญหาการ uses วนลูป (Circular Unit Dependency) ในปาสคาลได้ขณะคอมไพล์

## When to Use / ควรใช้เมื่อใด
- When planning the structure of a multi-module Lazarus desktop application.
- When creating reusable libraries or components shared across multiple projects.
- When facing compile-time errors like `Circular unit reference between UnitA and UnitB`.
- เมื่อเริ่มวางแผนจัดโครงสร้างแอปพลิเคชัน Lazarus ขนาดใหญ่ที่มีความซับซ้อนสูง
- เมื่อต้องการแยกโค้ดบางส่วนเป็นห้องสมุดหรือไลบรารีเพื่อใช้ข้ามโปรเจกต์
- เมื่อพบปัญหาคอมไพล์ไม่ผ่านจากข้อผิดพลาด `Circular unit reference between UnitA and UnitB`

---

## Procedure / ขั้นตอนการปฏิบัติ

### 1. Structure of a Unit / โครงสร้างที่ถูกต้องของ Unit
Understand the separation between the public contract (`interface`) and implementation details (`implementation`).

```pascal
unit uModuleA;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils; // Only place public API dependencies here

type
  TModuleAHelper = class
  public
    class procedure DoHelp;
  end;

implementation

uses
  uModuleB; // Private dependency. ModuleB can uses ModuleA in its implementation without causing a circular error!

class procedure TModuleAHelper.DoHelp;
begin
  // Implementation code calls ModuleB functions if needed
end;

end.
```

### 2. How to Resolve Circular References / วิธีแก้ปัญหา uses วนลูป
If Unit A needs to know types from Unit B, and Unit B needs types from Unit A:

- **Rule 1**: Move the dependent unit names from the `interface` section `uses` clause to the `implementation` section `uses` clause.
- **Rule 2**: Declare a shared interface/base class in a third unit (e.g. `uCommonTypes`) that both Unit A and Unit B can depend on.

- **กฎข้อที่ 1**: ย้ายชื่อยูนิตที่ใช้มาไว้ใน uses ของแผนก `implementation` แทนแผนก `interface` หากเป็นไปได้
- **กฎข้อที่ 2**: ดึงโครงสร้างหรือ Interface ที่ใช้ร่วมกันออกมาไว้ในยูนิตที่สาม (เช่น `uCommonTypes` หรือ `uInterfaces`) แล้วให้ทั้งสองยูนิตใช้ยูนิตที่สามนี้ร่วมกัน

```mermaid
graph TD
    A[uUnitA] -->|Uses in Interface| C(uInterfaces)
    B[uUnitB] -->|Uses in Interface| C
    A -.->|Uses in Implementation| B
```

### 3. Creating a Lazarus Package (.lpk) / การสร้างแพ็กเกจ (.lpk)
For reusable libraries or components, compile them as a Lazarus package instead of copy-pasting units:

1. In Lazarus IDE, select **Package -> New Package**.
2. Save the package with a `.lpk` extension (e.g., `MyCommonLib.lpk`).
3. Add your units to the package.
4. Specify compiler paths (where unit files `.ppu` will be generated).
5. In your main project, go to **Project -> Project Options -> Requirements** and add the package as a dependency.

1. เปิด IDE เลือกเมนู **Package -> New Package**
2. บันทึกและตั้งชื่อแพ็กเกจด้วยนามสกุล `.lpk` (เช่น `MyCommonLib.lpk`)
3. เพิ่มยูนิตที่เกี่ยวข้องเข้ามาในแพ็กเกจ
4. ระบุที่อยู่ผลลัพธ์ของไฟล์ที่คอมไพล์แล้ว (.ppu)
5. ในโปรเจกต์หลักของคุณ ไปที่ **Project -> Project Options -> Requirements** จากนั้นเพิ่มชื่อแพ็กเกจเป็น Dependency

---

## Constraints / ข้อจำกัด
- **Strict Dependency Tree**: Dependencies must form a Directed Acyclic Graph (DAG). Avoid circular dependencies in the interface sections.
- **Project Options Unit Path**: Never list paths of package units directly in the search path of the main project. Doing so causes double-compilation of units and leads to confusing `Unit X was compiled with a different version of Unit Y` errors. Use **Requirements** instead.
- **ห้ามใส่ Unit Path ของ Package ตรงๆ ในโปรเจกต์**: ห้ามนำเอาที่อยู่ของยูนิตต่างๆ ใน Package ไปกรอกไว้ใน Search Path ของโปรเจกต์หลัก ให้แอดแพ็กเกจผ่านแถบ Requirements เท่านั้น ไม่เช่นนั้น FPC จะคอมไพล์ซ้ำซ้อนจนเกิดปัญหาเวอร์ชันไม่ตรงกัน

## Expected Output / ผลลัพธ์ที่คาดหวัง
A clean, modular project structure where modules compile incrementally, circular dependency errors are resolved, and libraries are shared via clean package declarations.

---

## Prompting Guidelines / แนวทางการตั้งคำถาม (Gemini/Anti-Gravity)
Use this prompt to resolve circular dependencies:
```text
Analyze these two Pascal units [Unit A] and [Unit B] which have a circular reference error (circular uses).
Show how to refactor them by moving shared types or declaring interfaces in a third unit, or shifting units from the interface uses to the implementation uses section.
```

## Gemini Model Recommendation / คำแนะนำโมเดล Gemini
- **Gemini 1.5 Pro / Gemini 2.0 Pro**: Crucial for mapping dependencies across multiple files and resolving compiler circular uses errors.
- **Gemini 1.5 Flash / Gemini 2.0 Flash**: Good for generating simple package configuration scripts (.lpk) or unit uses boilerplates.

## Verification & Test Cases / วิธีตรวจสอบและกรณีทดสอบ
1. Compile the refactored units using `lazbuild` to verify that the compiler circular dependency error is resolved.
2. Verify package structure compile order in the Lazarus Project Inspector.
