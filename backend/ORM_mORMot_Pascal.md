# Skill: Object-Relational Mapping (ORM) in Object Pascal / การทำ ORM ในภาษาอ็อบเจกต์ปาสคาล

**Description / คำอธิบาย**: Transitioning from manual SQL query operations (using SQLdb components) to Object-Relational Mapping (ORM) in Free Pascal and Lazarus. Mapping class properties to database schemas and managing CRUD transactions programmatically. / การเปลี่ยนผ่านจากการเขียนและควบคุมคำสั่ง SQL ด้วยตนเอง ไปสู่ระบบ Object-Relational Mapping (ORM) ใน Free Pascal และ Lazarus การผูกความสัมพันธ์ของฟิลด์และคลาสเข้ากับฐานข้อมูล

---

## Purpose / วัตถุประสงค์
To eliminate SQL injection vulnerabilities, reduce manual data-mapping boilerplate code, and make the application database-agnostic. By writing ORM records, database schemas are generated automatically, and records are retrieved, modified, and saved as standard Pascal objects.

เพื่อกำจัดจุดอ่อนเรื่อง SQL Injection, ลดโค้ดซ้ำซ้อนของการแปลงแถวข้อมูลฐานข้อมูลเป็นตัวแปรอ็อบเจกต์ (Data Mapping) และช่วยให้ระบบงานไม่ยึดติดกับฐานข้อมูลยี่ห้อใดยี่ห้อหนึ่ง โค้ดของระบบ ORM จะจำลองตารางฐานข้อมูลด้วยโครงสร้างออบเจกต์ปาสคาล ซึ่งช่วยให้เขียนและแก้ไขข้อมูลได้ผ่านเมทอดประมวลผลทั่วไป

## When to Use / ควรใช้เมื่อใด
- When building database applications requiring compatibility with multiple engines (SQLite, PostgreSQL, MS SQL).
- When you want to eliminate writing repetitive CRUD SQL statements (`INSERT`, `UPDATE`, `SELECT`).
- When implementing DDD where domain aggregates need to persist without revealing database implementation details.
- เมื่อต้องการให้โปรเจกต์รองรับฐานข้อมูลหลากหลายค่ายพร้อมกันโดยไม่ต้องแก้ไขคำสั่ง SQL ภายในโค้ดหลัก
- เมื่อต้องการยกเลิกการเขียนคำสั่ง CRUD พื้นฐานซ้ำๆ เช่น `INSERT INTO...` หรือ `UPDATE...` ด้วยมือ
- เมื่อทำงานร่วมกับหลักการ Domain-Driven Design (DDD) และต้องการบันทึกสถานะโดยไม่ให้คลาสในระดับโดเมนปนเปื้อนโค้ดฐานข้อมูล

---

## Procedure / ขั้นตอนการปฏิบัติ

### 1. Conceptual Mapping (SQL vs ORM) / การเปรียบเทียบแนวคิด
- **SQLdb Approach (RAD)**: `SQLQuery.SQL.Text := 'SELECT * FROM users'; SQLQuery.Open; User.Name := SQLQuery.FieldByName('Name').AsString;`
- **ORM Approach**: `User := DB.Retrieve<TUser>(UserId); User.Name := 'New Name'; DB.Update(User);`

### 2. Defining ORM Entities in Object Pascal / การกำหนดเอนทิตี ORM ใน Object Pascal
In Pascal ORMs (such as mORMot or Aurelius), entities are declared as classes with private fields and **`published`** properties. The `published` directive turns on Runtime Type Information (RTTI), allowing the ORM to scan property names and types.

```pascal
unit uUserEntityOrm;

{$mode objfpc}{$H+}
{$M+} // Enable RTTI generation for classes in this unit

interface

uses
  Classes, SysUtils;

type
  // Base ORM entity representing a database table
  TUserRecord = class(TPersistent)
  private
    FId: Integer;
    FUsername: string;
    FEmail: string;
    FBalance: Double;
  published
    // Properties in published section are automatically mapped to DB columns
    property Id: Integer read FId write FId;
    property Username: string read FUsername write FUsername;
    property Email: string read FEmail write FEmail;
    property Balance: Double read FBalance write FBalance;
  end;

implementation

end.
```

### 3. Persisting Data (Database-Agnostic Engine Contract) / การบันทึกข้อมูลแบบไม่ยึดติดฐานข้อมูล
Define a lightweight ORM client contract that abstracts data operations.

```pascal
unit uOrmManager;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, uUserEntityOrm;

type
  // Abstract ORM contract for persistence
  IOrmContext = interface
    ['{C0A620D2-4822-4DFA-B03A-A6D197F6FA10}']
    function Add(ARecord: TPersistent): Integer;
    procedure Update(ARecord: TPersistent);
    function Retrieve(AClass: TClass; AId: Integer): TPersistent;
    procedure Delete(AClass: TClass; AId: Integer);
  end;

  // Simple mock implementation of ORM engine showing property reflection
  TMemoryOrmContext = class(TInterfacedObject, IOrmContext)
  public
    function Add(ARecord: TPersistent): Integer;
    procedure Update(ARecord: TPersistent);
    function Retrieve(AClass: TClass; AId: Integer): TPersistent;
    procedure Delete(AClass: TClass; AId: Integer);
  end;

implementation

function TMemoryOrmContext.Add(ARecord: TPersistent): Integer;
begin
  // Real ORM uses RTTI to scan ARecord's properties and generate:
  // "INSERT INTO Tablename (Prop1, Prop2) VALUES (?, ?)"
  WriteLn('ORM: Saving record class ', ARecord.ClassName);
  Result := 1; // Simulated autoincrement ID
end;

procedure TMemoryOrmContext.Update(ARecord: TPersistent);
begin
  WriteLn('ORM: Updating record class ', ARecord.ClassName);
end;

function TMemoryOrmContext.Retrieve(AClass: TClass; AId: Integer): TPersistent;
var
  NewUser: TUserRecord;
begin
  WriteLn('ORM: Fetching class ', AClass.ClassName, ' ID: ', AId);
  NewUser := TUserRecord.Create;
  NewUser.Id := AId;
  NewUser.Username := 'mock_user';
  NewUser.Email := 'mock@domain.com';
  NewUser.Balance := 100.0;
  Result := NewUser;
end;

procedure TMemoryOrmContext.Delete(AClass: TClass; AId: Integer);
begin
  WriteLn('ORM: Deleting class ', AClass.ClassName, ' ID: ', AId);
end;

end.
```

---

## Prompting Guidelines / แนวทางการตั้งคำถาม (Gemini/Anti-Gravity)
Use this prompt format to guide the AI model in writing ORM models and operations in Pascal:

```text
Please write a Free Pascal unit declaring a set of database entities for an ORM model representing [Describe tables: e.g. Customer and Invoices].
Ensure that:
1. The classes inherit from TPersistent or a designated ORM base class, and compile with RTTI enabled ({$M+}).
2. All persistent columns are declared as properties inside the "published" section.
3. Show an example of how to perform CRUD operations (Add, Retrieve, Update) on these entities using mORMot ORM concepts.
4. Code is clean and compiles under {$mode objfpc}{$H+}.

ORM Requirements:
[Describe columns and relationships here]
```

---

## Gemini Model Recommendation / คำแนะนำโมเดล Gemini
- **For ORM Architecture & Reflection Logic (การออกแบบโครงสร้าง ORM และระบบ RTTI)**: Use **Gemini 1.5 Pro** / **Gemini 2.0 Pro**. Reflection, metadata mapping, and relational join designs require advanced programming reasoning.
- **For Generating Entity Classes (การสร้างคลาสจำลองตารางฐานข้อมูล)**: Use **Gemini 1.5 Flash** / **Gemini 2.0 Flash**. Once the database schema is decided, converting tables into simple `published` properties is highly repetitive and optimal for Flash.

---

## Verification & Test Cases / วิธีตรวจสอบและกรณีทดสอบ

### Test Case: Validating Data RTTI Mapping / กรณีทดสอบ: ทดสอบความถูกต้องของข้อมูล RTTI
Ensure properties are published and readable dynamically (which is what the ORM engine does to fetch schema metadata).

```pascal
unit uOrmRttiTest;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry, TypInfo, Classes, SysUtils, uUserEntityOrm;

type
  TOrmRttiTest = class(TTestCase)
  published
    procedure TestPropertiesArePublished;
  end;

implementation

procedure TOrmRttiTest.TestPropertiesArePublished;
var
  User: TUserRecord;
  PropList: PPropList;
  PropCount: Integer;
  HasUsername: Boolean;
  I: Integer;
begin
  User := TUserRecord.Create;
  try
    PropCount := GetPropList(User.ClassInfo, tkProperties, nil);
    GetMem(PropList, PropCount * SizeOf(PPropInfo));
    try
      GetPropList(User.ClassInfo, tkProperties, PropList);
      
      HasUsername := False;
      for I := 0 to PropCount - 1 do
      begin
        if PropList^[I]^.Name = 'Username' then
          HasUsername := True;
      end;
      
      AssertTrue('Username property must be published for ORM RTTI', HasUsername);
    finally
      FreeMem(PropList);
    end;
  finally
    User.Free;
  end;
end;

initialization
  RegisterTest(TOrmRttiTest);
end.
```

---

## Constraints / ข้อจำกัด
- **Performance Overhead of RTTI / ผลกระทบด้านประสิทธิภาพจาก RTTI**: Querying RTTI dynamically can have a small performance cost. In high-performance loops, cache the property info structures (`PPropInfo`) to avoid redundant lookups.
- **Compiler Directives / คำสั่งคอมไพเลอร์**: Always verify that the unit containing mapped entities has `{$M+}` or `{$mode objfpc}` enabled, otherwise RTTI will not generate, and the ORM will return blank schemas.

## Expected Output / ผลลัพธ์ที่คาดหวัง
A type-safe database persistence layer where schema queries and updates are compile-checked and handled as plain Object Pascal entities without writing raw inline SQL.
