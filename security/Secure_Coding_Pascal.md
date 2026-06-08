# Skill: Secure Coding / การเขียนโค้ดอย่างปลอดภัย

**Description / คำอธิบาย**: Enforcing memory safety, bounds checking, preventing SQL injection, and encrypting sensitive user credentials on Windows using the DPAPI (Data Protection API). / การเพิ่มความปลอดภัยในการจัดการหน่วยความจำ การตรวจสอบขอบเขตข้อมูล ป้องกันช่องโหว่ SQL Injection และการเข้ารหัสลับรหัสผ่าน/ข้อมูลสำคัญบนระบบ Windows ด้วยฟังก์ชัน DPAPI

---

## Purpose / วัตถุประสงค์
To write highly secure Object Pascal programs on Windows by leveraging compiler security switches, validating user input bounds, avoiding SQL Injection, and protecting secrets in memory and local storage.

เพื่อพัฒนาซอฟต์แวร์ภาษาปาสคาลที่ปราศจากช่องโหว่ทางระบบความปลอดภัย ป้องกันปัญหาเขียนทับบัฟเฟอร์ในแรม ปิดช่องโหว่การถูกเจาะฐานข้อมูล และรู้วิธีเก็บรักษาคีย์หรือความลับของผู้ใช้ในระดับ OS บนวินโดวส์

## When to Use / ควรใช้เมื่อใด
- When building network-connected desktop clients or service processes.
- When saving sensitive database connection strings, passwords, or user API keys locally on Windows.
- When writing files or network parsers that deal with untrusted raw byte buffers.
- เมื่อสร้างแอปพลิเคชันที่ต่อเน็ตเวิร์กหรือทำงานบนระบบคลาวด์ร่วมกับผู้อื่น
- เมื่อต้องการบันทึกรหัสผ่าน คอนเนกชันสตริงของฐานข้อมูล หรือ API Key ลงเครื่องอย่างปลอดภัย
- เมื่อเขียนฟังก์ชันแปลงไฟล์หรืออ่านแพ็กเก็ตเน็ตเวิร์กที่เป็นไบต์ดิบ (Raw Bytes)

---

## Procedure / ขั้นตอนการปฏิบัติ

### 1. Enable Compiler Bounds and Overflow Checking / เปิดโหมดการตรวจขอบเขตตัวแปร
Pascal is structurally safer than C/C++ but compile-time switches are required to catch out-of-bounds array access and integer overflows at runtime:
1. Go to **Project -> Project Options -> Compiler Options -> Code Generation**.
2. Check these options under **Checks**:
   - **Range checking** (`-Cr`): Raises an exception if an array index is out of bounds.
   - **Overflow checking** (`-Co`): Raises an exception if a mathematical operation overflows integer limits.
   - **Stack checking** (`-Cs`): Detects stack overflow errors.

1. ไปที่เมนู **Code Generation** ในตัวเลือกคอมไพเลอร์
2. เปิดใช้งานการตรวจสอบในกลุ่ม **Checks** ได้แก่ Range Checking (`-Cr`) และ Overflow Checking (`-Co`) เพื่อให้คอมไพเลอร์สร้างตัวเช็คระบบ RAM ล้น

### 2. Mitigating Buffer Overflow in Raw Operations / ป้องกันบัฟเฟอร์ล้น
Avoid using dangerous legacy memory copy methods (like `Move`) without checking lengths.

- **Anti-pattern**: Unchecked memory copying.
  ```pascal
  // Dangerous: if SourceBuffer size exceeds Destiny size, memory corruption occurs
  procedure FillData(SourceBuffer: Pointer; SourceSize: Integer);
  var
    Destiny: array[0..31] of Byte;
  begin
    Move(SourceBuffer^, Destiny, SourceSize); // Stack Buffer Overflow!
  end;
  ```

- **Optimized approach**: Validate bounds before modifying memory.
  ```pascal
  procedure FillDataSafe(SourceBuffer: Pointer; SourceSize: Integer);
  var
    Destiny: array[0..31] of Byte;
  begin
    if (SourceBuffer = nil) or (SourceSize <= 0) then Exit;
    if SourceSize > SizeOf(Destiny) then
      raise Exception.Create('Input size exceeds buffer allocation!');
      
    Move(SourceBuffer^, Destiny, SourceSize); // Secure copy
  end;
  ```

### 3. Preventing SQL Injection / การปิดช่องโหว่ SQL Injection
Never concatenate input values directly into SQL strings. Always use parameterized queries. (See [Database Integration with SQLdb](file:///c:/Users/sjedt/LazarusFPC/lazarus-skills/backend/Database_Integration_SQLdb.md) for detail).

ห้ามประกอบสตริง SQL เข้ากับตัวแปรตรงๆ ให้ระบุคิวรีแบบใช้ `:parameter` เสมอ

### 4. Protecting Secrets on Windows (DPAPI) / ป้องกันความลับด้วย Windows DPAPI
Do not store plain passwords or secrets in `.ini` files or the Windows Registry. Use the Windows DPAPI to encrypt data so that it can only be decrypted by the Windows user account that encrypted it.

ห้ามเก็บรหัสผ่านเป็นข้อความธรรมดา ให้ใช้ฟังก์ชันของวินโดวส์ (CryptProtectData) ในการเข้ารหัสล็อกคีย์ไว้กับบัญชีผู้ใช้ Windows:

```pascal
unit uWindowsSecurity;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Windows;

// Decrypts bytes using Windows DPAPI
function ProtectData(const AData: string): string;
function UnprotectData(const AProtectedData: string): string;

implementation

type
  // Define DPAPI structures from Win32 API
  DATA_BLOB = record
    cbData: DWORD;
    pbData: PByte;
  end;
  PDATA_BLOB = ^DATA_BLOB;

// Load functions dynamically from crypt32.dll
function CryptProtectData(pDataIn: PDATA_BLOB; szDataDescr: LPCWSTR;
  pOptionalEntropy: PDATA_BLOB; pvReserved: Pointer;
  pPromptStruct: Pointer; dwFlags: DWORD; pDataOut: PDATA_BLOB): BOOL; stdcall; external 'crypt32.dll';

function CryptUnprotectData(pDataIn: PDATA_BLOB; ppszDataDescr: PLPWSTR;
  pOptionalEntropy: PDATA_BLOB; pvReserved: Pointer;
  pPromptStruct: Pointer; dwFlags: DWORD; pDataOut: PDATA_BLOB): BOOL; stdcall; external 'crypt32.dll';

function ProtectData(const AData: string): string;
var
  DataIn, DataOut: DATA_BLOB;
begin
  Result := '';
  if AData = '' then Exit;
  
  DataIn.cbData := Length(AData);
  DataIn.pbData := @AData[1];
  
  if CryptProtectData(@DataIn, nil, nil, nil, nil, 0, @DataOut) then
  begin
    SetLength(Result, DataOut.cbData);
    Move(DataOut.pbData^, Result[1], DataOut.cbData);
    LocalFree(HLOCAL(DataOut.pbData));
  end;
end;

function UnprotectData(const AProtectedData: string): string;
var
  DataIn, DataOut: DATA_BLOB;
begin
  Result := '';
  if AProtectedData = '' then Exit;
  
  DataIn.cbData := Length(AProtectedData);
  DataIn.pbData := @AProtectedData[1];
  
  if CryptUnprotectData(@DataIn, nil, nil, nil, nil, 0, @DataOut) then
  begin
    SetLength(Result, DataOut.cbData);
    Move(DataOut.pbData^, Result[1], DataOut.cbData);
    LocalFree(HLOCAL(DataOut.pbData));
  end;
end;

end.
```

---

## Constraints / ข้อจำกัด
- **Windows Only**: Windows DPAPI is not cross-platform. CryptProtectData requires the application to run under the Windows OS.
- **Reference checking Overhead**: Range checking slows down CPU execution speed slightly. It is highly recommended to enable checks during development and testing, and compile final optimized release builds with range checks off only after thorough unit testing.

## Expected Output / ผลลัพธ์ที่คาดหวัง
A highly secure Windows Object Pascal application protected against memory overflows, bounds violations, SQL injection, and with encrypted storage credentials.

---

## Prompting Guidelines / แนวทางการตั้งคำถาม (Gemini/Anti-Gravity)
Use this prompt to write secure code:
```text
Write a secure Object Pascal function that encrypts sensitive user data on Windows using CryptProtectData (DPAPI).
Ensure that:
1. Memory buffers containing keys are zeroed out after use using FillChar.
2. String parameters are handled securely to prevent buffer overflows.
```

## Gemini Model Recommendation / คำแนะนำโมเดล Gemini
- **Gemini 1.5 Pro / Gemini 2.0 Pro**: Highly recommended. Security engineering requires deep reasoning to prevent subtle bugs in memory cleanups and crypto algorithms.
- **Gemini 1.5 Flash / Gemini 2.0 Flash**: Use for generating basic string sanitizers or input validation checks.

## Verification & Test Cases / วิธีตรวจสอบและกรณีทดสอบ
1. Run a test where sensitive strings are encrypted and then decrypted. Assert that they match.
2. Verify that the memory buffer containing the key is overwritten (using FillChar) immediately after calling DPAPI.
