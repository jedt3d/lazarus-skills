# Skill: Unit Testing (FPCUnit) / การทำยูนิตเทสด้วย FPCUnit

**Description / คำอธิบาย**: Designing and executing automated unit tests in Free Pascal using the FPCUnit testing framework and running tests via console or GUI runners. / การออกแบบและเขียนโปรแกรมชุดทดสอบความถูกต้องของซอร์สโค้ดในระดับยูนิต (Unit Test) ด้วยโครงสร้าง FPCUnit และควบคุมการทดสอบผ่านทางหน้าต่าง GUI หรือทาง Console

---

## Purpose / วัตถุประสงค์
To master unit testing using FPCUnit (the native testing framework of Free Pascal, modeled after JUnit/DUnit). This covers creating test cases, executing assertions, managing setup/teardown phases, and configuring runners for automation.

เพื่อศึกษาวิธีเขียนยูนิตเทสผ่านเครื่องมือมาตรฐาน FPCUnit เรียนรู้การตั้งค่าคลาสทดสอบ (`TTestCase`) การสืบทอดเมธอดใช้งาน ค้นหาสิ่งผิดปกติด้วยการใช้ assertions และสร้างตัวรันผลเพื่อใช้งานร่วมกับระบบทดสอบอัตโนมัติ

## When to Use / ควรใช้เมื่อใด
- When practicing Test-Driven Development (TDD) in Pascal.
- When validating math libraries, algorithms, utility units, and business logic before production compile.
- When configuring regression testing pipelines in a continuous integration environment.
- เมื่อต้องการเขียนโปรแกรมแบบ Test-Driven Development (TDD) ด้วยภาษาปาสคาล
- เมื่อต้องการทดสอบความถูกต้องของคลาสคำนวณ ตรรกะงานระบบ หรือคลาสคำสั่งหลักก่อนนำไปใช้
- เมื่อจัดตั้งขั้นตอนตรวจสอบย้อนกลับ (Regression Testing) ในระบบ CI/CD

---

## Procedure / ขั้นตอนการปฏิบัติ

### 1. Create a Test Project / การสร้างโปรแกรมทดสอบ
Lazarus has a built-in project wizard for tests:
1. Go to **File -> New**.
2. Select **Project -> FPCUnit Test Application**.
3. Choose either **GUI** (opens a form listing tests in a tree view) or **Console** (runs silently, outputs results to console).
4. Save the project inside a separate tests folder.

1. ไปที่เมนู **File -> New**
2. เลือก **Project -> FPCUnit Test Application**
3. เลือกรูปแบบ: **GUI** (แสดงผลผ่านปุ่มกดต้นไม้สีเขียว/แดง) หรือ **Console** (เหมาะสำหรับ CI/CD รันแสดงทาง Command Prompt)

### 2. Implement the Test Case Class / การสืบทอดคลาสเขียนโค้ดทดสอบ
Write a unit file (`uMyTests.pas`) with test procedures:

```pascal
unit uMyTests;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry; // testregistry is required to register cases

type
  // Inherit from TTestCase
  TMathTests = class(TTestCase)
  protected
    // Runs before EACH test method
    procedure SetUp; override;
    // Runs after EACH test method
    procedure TearDown; override;
  published
    // Every method in published section is automatically run as a test
    procedure TestAddition;
    procedure TestDivisionByZero;
  end;

implementation

procedure TMathTests.SetUp;
begin
  // Initialize test data or mock connections
end;

procedure TMathTests.TearDown;
begin
  // Free variables or cleanup files
end;

procedure TMathTests.TestAddition;
var
  sum: Integer;
begin
  sum := 10 + 5;
  // Assert statements to validate expectation
  AssertEquals('Simple addition test', 15, sum);
end;

procedure TMathTests.TestDivisionByZero;
var
  dividend, divisor, resultVal: Double;
begin
  dividend := 10.0;
  divisor := 0.0;
  
  // AssertException allows validating that code throws correct exceptions
  try
    if divisor = 0.0 then
      raise EZeroDivide.Create('Division by zero');
    resultVal := dividend / divisor;
    Fail('Expected EZeroDivide exception but none was raised');
  except
    on E: EZeroDivide do
      AssertEquals('Correct exception message', 'Division by zero', E.Message);
  end;
end;

initialization
  // Register the test class with the framework
  RegisterTest(TMathTests);
end.
```

### 3. Running GUI Test Runner / เปิดทดสอบผ่านหน้าจอ GUI
If you created a GUI test application, running the project (F9) opens a window:
- Click the **Run** button (green play icon).
- Successful tests show green checks. Failed tests turn red, displaying failure details and source line locations.

เมื่อสั่งรัน (F9) หน้าต่างตัวทดสอบ GUI จะแสดงขึ้นมา:
- กดปุ่ม **Run** เพื่อรันชุดทดสอบทั้งหมด
- หากการทดสอบผ่านจะเปลี่ยนเป็นสีเขียว (Green Bar) หากล้มเหลวจะแสดงกากบาทสีแดงพร้อมระบุบรรทัดที่เกิดข้อผิดพลาด

### 4. Running Console Test Runner (for CI/CD) / รันผลผ่านคอนโซล
If you created a Console test application, you can run it via cmd to print results and output exit codes for pipeline stages:

- **Command execution**:
  ```cmd
  MyTestApp.exe --format=plain
  ```
- **Output sample**:
  ```
  FPCUnit Version 0.2
  Running MathTests
  .
  Time: 00:00:00.010
  OK: 2 tests run
  ```

---

## Constraints / ข้อจำกัด
- **Published Section**: Test methods must be declared in the `published` section of the `TTestCase` descendant class. Methods in `private`, `protected`, or `public` sections will be ignored by the test runner registry.
- **Exception handling**: Avoid wrapping test code in generic `try...except` blocks that swallow exceptions, as the test runner relies on unhandled exceptions to detect assertion failures.

## Expected Output / ผลลัพธ์ที่คาดหวัง
An organized testing suite where core units are verified automatically, showing clear green/red status indications, and integration paths for command-line CI runners.

---

## Prompting Guidelines / แนวทางการตั้งคำถาม (Gemini/Anti-Gravity)
Use this prompt to generate unit tests:
```text
Write an FPCUnit test case unit using {$mode objfpc}{$H+}.
Define a test class inheriting from TTestCase with Setup, TearDown, and test methods using assertions (AssertEquals, AssertNotNull).
```

## Gemini Model Recommendation / คำแนะนำโมเดล Gemini
- **Gemini 1.5 Flash / Gemini 2.0 Flash**: Ideal for generating routine unit tests, test structures, and simple assertions.
- **Gemini 1.5 Pro / Gemini 2.0 Pro**: Recommended for designing complex integration test frameworks or mocking network services.

## Verification & Test Cases / วิธีตรวจสอบและกรณีทดสอบ
1. Run the test suite via the Lazarus console test runner.
2. Verify that it outputs test status correctly, returning a non-zero exit code if any test fails.
