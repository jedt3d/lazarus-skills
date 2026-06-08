# Skill: Database Integration with SQLdb / การเชื่อมต่อฐานข้อมูลด้วย SQLdb

**Description / คำอธิบาย**: Integrating SQLite and SQL databases into Free Pascal applications using Lazarus SQLdb components, with emphasis on transactional safety and parameterized queries. / การจัดทำระบบเชื่อมโยงฐานข้อมูล SQLite และเซิร์ฟเวอร์ SQL ต่างๆ ด้วยชุดคอมโพเนนต์ SQLdb ของ Free Pascal ตลอดจนการจัดการทรานแซกชันและการส่งพารามิเตอร์แบบปลอดภัย

---

## Purpose / วัตถุประสงค์
To master database access in Lazarus using the built-in SQLdb package. This covers configuring database connections (especially SQLite), executing SQL queries, securing database fields using parameterized statements, and managing data changes safely using transactional rollbacks.

เพื่อทำความเข้าใจการเชื่อมต่อระบบฐานข้อมูลใน Lazarus ผ่านไลบรารี SQLdb เรียนรู้วิธีตั้งค่าเชื่อมต่อฐานข้อมูล (เน้น SQLite) การรันคำสั่ง SQL การส่งข้อมูลแบบพารามิเตอร์เพื่อความปลอดภัย และการจัดการข้อมูลด้วยธุรกรรม (Transaction) อย่างราบรื่น

## When to Use / ควรใช้เมื่อใด
- When connecting a Lazarus desktop app to local files (SQLite, MS Access) or network RDBMS (PostgreSQL, MySQL, Firebird, MS SQL Server).
- When performing database CRUD operations (Create, Read, Update, Delete) programmatically.
- When you need to display tables dynamically inside `TDBGrid` visual controls.
- เมื่อต้องการเชื่อมต่อระบบกับฐานข้อมูลโลคัลไฟล์ (SQLite) หรือฐานข้อมูลเน็ตเวิร์ก (PostgreSQL, MySQL, MSSQL)
- เมื่อเขียนโปรแกรมสร้าง ดึงข้อมูล อัปเดต หรือลบ (CRUD) บนข้อมูลในฐานข้อมูล
- เมื่อต้องการดึงตารางมาแสดงผลตรงๆ บนคอมโพเนนต์อย่าง `TDBGrid`

---

## Procedure / ขั้นตอนการปฏิบัติ

### 1. Component Composition / องค์ประกอบของคอมโพเนนต์ SQLdb
To establish a database connection, you need three main components working together:
1. **Connection** (`TSQLConnection` child, e.g. `TSQLite3Connection`, `TPostgreSQLConnection`): Manages credentials, client libraries, and network connection.
2. **Transaction** (`TSQLTransaction`): Manages commit and rollback states.
3. **Query** (`TSQLQuery`): Holds the SQL command text, parameters, and parses rows.

การต่อระบบฐานข้อมูลต้องประกอบด้วยคลาส 3 ส่วนหลัก:
1. **Connection** (เช่น `TSQLite3Connection`): คอยเปิดเช็คการเข้าถึงและไฟล์/เน็ตเวิร์ก
2. **Transaction** (`TSQLTransaction`): ควบคุมทรานแซกชันการเขียน/อ่านฐานข้อมูล
3. **Query** (`TSQLQuery`): ทำงานดึง SQL คำสั่ง หรือฟิลด์ต่างๆ

```mermaid
graph LR
    Query[TSQLQuery] --> Transaction[TSQLTransaction]
    Transaction --> Connection[TSQLConnection]
    Connection --> Database[(SQLite / RDBMS)]
```

### 2. Setting Up SQLite Connection in Code / การตั้งค่าเชื่อมต่อ SQLite ผ่านโค้ด
```pascal
unit uDatabaseModule;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, db, sqlite3conn, sqldb;

type
  TDataService = class(TObject)
  private
    FConn: TSQLite3Connection;
    FTran: TSQLTransaction;
    FQuery: TSQLQuery;
    procedure ConfigureConnection;
  public
    constructor Create(const ADatabasePath: string);
    destructor Destroy; override;
    
    procedure AddUser(const AUsername, AEmail: string);
    procedure DisplayUsers;
  end;

implementation

constructor TDataService.Create(const ADatabasePath: string);
begin
  inherited Create;
  FConn := TSQLite3Connection.Create(nil);
  FTran := TSQLTransaction.Create(nil);
  FQuery := TSQLQuery.Create(nil);
  
  FConn.DatabaseName := ADatabasePath;
  ConfigureConnection;
end;

destructor TDataService.Destroy;
begin
  FQuery.Free;
  FTran.Free;
  FConn.Free;
  inherited Destroy;
end;

procedure TDataService.ConfigureConnection;
begin
  FConn.Transaction := FTran;
  FTran.Database := FConn;
  FQuery.Database := FConn;
  FQuery.Transaction := FTran;
  
  FConn.Open; // Open connection to SQLite file
end;
```

### 3. Safe Database Insertion (Parameterized Query) / การกรอกข้อมูลแบบปลอดภัย
Always use parameterized queries to avoid SQL Injection vulnerabilities and syntax crashes.

```pascal
procedure TDataService.AddUser(const AUsername, AEmail: string);
begin
  FTran.StartTransaction;
  try
    FQuery.SQL.Text := 'INSERT INTO users (username, email) VALUES (:user, :email);';
    FQuery.ParamByName('user').AsString := AUsername;
    FQuery.ParamByName('email').AsString := AEmail;
    FQuery.ExecSQL; // Run write command
    
    FTran.Commit; // Save changes permanently
  except
    on E: Exception do
    begin
      FTran.Rollback; // Undo database changes on error
      raise Exception.Create('Database error: ' + E.Message);
    end;
  end;
end;
```

### 4. Fetching Data Rows (Read Query) / การดึงแถวข้อมูลมาอ่าน
```pascal
procedure TDataService.DisplayUsers;
begin
  FQuery.SQL.Text := 'SELECT id, username, email FROM users ORDER BY id DESC;';
  FQuery.Open; // Open dataset
  try
    while not FQuery.EOF do
    begin
      WriteLn(Format('ID: %d | User: %s | Email: %s', [
        FQuery.FieldByName('id').AsInteger,
        FQuery.FieldByName('username').AsString,
        FQuery.FieldByName('email').AsString
      ]));
      FQuery.Next; // Move to next record
    end;
  finally
    FQuery.Close; // Free dataset resources
  end;
end;
```

---

## Constraints / ข้อจำกัด
- **SQLite Single Writer Lock**: SQLite does not support concurrent write operations natively. Keep transactions as short as possible to avoid `Database is locked` exceptions on Windows systems. Always wrap write operations in `try...except` block with `Rollback`.
- **Query State**: A `TSQLQuery` must be closed (`.Close` or `Active := False`) before modifying its SQL text. Modifying SQL on an active open dataset causes exceptions.
- **SQLite DLL Dependency**: SQLite is a file-based serverless database but requires a runtime library (like `sqlite3.dll` on Windows 64-bit). Ensure `sqlite3.dll` is placed in the same folder as your application executable (`.exe`).

## Expected Output / ผลลัพธ์ที่คาดหวัง
A secure, transactional database wrapper utilizing Free Pascal SQLdb, executing SQL queries safely using parameters, and correctly managing transactions.

---

## Prompting Guidelines / แนวทางการตั้งคำถาม (Gemini/Anti-Gravity)
Use this prompt to generate SQLdb transaction-aware code:
```text
Write an Object Pascal database query handler using SQLdb components (TSQLQuery, TSQLTransaction).
Ensure that:
1. All queries are parameterized to prevent SQL injection.
2. Commit and Rollback are safely wrapped in try..except blocks.
3. The query is opened and closed properly to avoid database lockups.
```

## Gemini Model Recommendation / คำแนะนำโมเดล Gemini
- **Gemini 1.5 Flash / Gemini 2.0 Flash**: Excellent for generating routine SQL query wrappers, parameter bindings, and transaction blocks.
- **Gemini 1.5 Pro / Gemini 2.0 Pro**: Use if you need to optimize database connection pooling or debug complex SQLite locking behaviors.

## Verification & Test Cases / วิธีตรวจสอบและกรณีทดสอบ
1. Write a test case that inserts a record and then throws a forced exception.
2. Verify that the transaction rolled back and no row was added to the database.
3. Test database connections using SQLite in-memory mode (`:memory:`) for fast testing.
