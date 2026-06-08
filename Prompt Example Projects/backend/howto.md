# Prompt Example: Database Integration / การเชื่อมต่อฐานข้อมูล

## Prompt Tested / พรอมต์ที่ใช้ทดสอบ
```text
Write a Free Pascal console application utilizing SQLdb to connect to a local SQLite database named 'test.db'.
Create a table named 'logs' with columns 'id' (INTEGER PRIMARY KEY) and 'msg' (TEXT).
Insert a record containing current timestamp using parameterized SQL to prevent SQL injection.
Retrieve the records, outputting them to console.
Use a TSQLTransaction block with proper Try..Except handling to commit changes or rollback on failure.
```

## Results Obtained / ผลลัพธ์ที่ได้
FPC compiled SQLiteDemo.lpr successfully. Running it creates test.db and writes/reads records correctly:
```
SQLite Database Persist Demo
---------------------------
Database connected.
Record inserted successfully.
Last logs:
 - ID: 1 Msg: System started at 6/9/2026 1:30:15 AM
```

## Issues Encountered / ปัญหาที่พบ
1.  **Missing sqlite3.dll**: The application requires the SQLite runtime DLL (sqlite3.dll on Windows x64) to be in the search path or application folder. Otherwise, a runtime exception is thrown.
2.  **Locks on Uncommitted Transaction**: Forgetting to call Tx.Commit or leaving a transaction Active locks the SQLite file, blocking other processes.

## Key Takeaways / สิ่งที่ควรทราบ
- Always parameterize input parameters (ParamByName) instead of formatting strings directly to prevent SQL injection.
- Ensure Tx.Commit or Tx.Rollback is called in the finally/except blocks.
