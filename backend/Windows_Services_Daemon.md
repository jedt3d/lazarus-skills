# Skill: Windows Services (Daemon) / การพัฒนาวินโดวส์เซอร์วิส

**Description / คำอธิบาย**: Developing background server processes (Windows Services) in Free Pascal using the LazDaemon package to run non-interactive services on Windows. / การสร้างโปรแกรมเบื้องหลังที่ไม่มีส่วนติดต่อผู้ใช้ (Windows Services) ด้วยแพ็กเกจ LazDaemon ของ Free Pascal เพื่อรันบริการที่รันอัตโนมัติเมื่อระบบปฏิบัติการวินโดวส์เปิดใช้งาน

---

## Purpose / วัตถุประสงค์
To design and deploy headless background applications on Windows that start automatically during boot time, run with system privileges, and handle system events like start, stop, pause, and shutdown.

เพื่อทำความเข้าใจการเขียนและการติดตั้งโปรแกรมลักษณะ Windows Service ใน Free Pascal ซึ่งสามารถเปิดทำงานได้เองเมื่อเปิดเครื่อง รันภายใต้สิทธิ์ System และควบคุมได้ผ่าน Services.msc ของ Windows

## When to Use / ควรใช้เมื่อใด
- When building backend applications that must run 24/7 without user login (e.g. database syncer, backup worker, custom web server).
- When developing monitoring services or system utilities for Windows Servers.
- เมื่อต้องการให้เซิร์ฟเวอร์ย่อยทำงานตลอด 24 ชั่วโมงโดยไม่ต้องมีผู้ใช้งานล็อกอินเครื่อง (เช่น โปรแกรมซิงก์ข้อมูล, รันสำรองข้อมูลอัตโนมัติ)
- เมื่อเขียนชุดเครื่องมือตรวจสอบระบบหรือประมวลผลงานแบตช์ระดับล่างบน Windows Server

---

## Procedure / ขั้นตอนการปฏิบัติ

### 1. Create a Daemon Project / การสร้างโปรแกรม Daemon
Lazarus has a built-in template for Services:
1. In the Lazarus IDE, select **File -> New**.
2. Expand **Project** and select **Daemon Application**.
3. Save the project (this creates `.lpi`, `.lpr` and daemon units).
4. The template provides a **DaemonMapper** and a **Daemon**.
   - `DaemonMapper`: Registers the service name, display name, and boot-start options with Windows.
   - `Daemon`: Implement execution code (Start, Stop, Execute events).

1. ไปที่เมนู **File -> New** ของ Lazarus
2. เลือก **Project -> Daemon Application**
3. บันทึกโปรแกรม (จะมียูนิตไฟล์ DaemonMapper และ Daemon เกิดขึ้น)
4. ตั้งค่าบริการ:
   - `DaemonMapper`: กำหนดชื่อบริการ ชื่อที่จะแสดง และลักษณะเปิดบริการ (เช่น Automatic, Manual)
   - `Daemon`: เขียนตรรกะที่รันจริงใน OnStart, OnStop, หรือ OnExecute

### 2. Configure the Daemon Mapper / ตั้งค่าตัวจับคู่บริการ
In the DaemonMapper unit (`uMapper.pas`), set properties:

```pascal
unit uMapper;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, daemonapp;

type
  TMyDaemonMapper = class(TDaemonMapper)
    procedure MyDaemonMapperCreate(Sender: TObject);
  end;

implementation

{$R *.lfm}

procedure TMyDaemonMapper.MyDaemonMapperCreate(Sender: TObject);
var
  Def: TDaemonDef;
begin
  Def := DaemonDefs.Add;
  Def.Name := 'FpcBackupService'; // Short system name
  Def.DisplayName := 'Free Pascal File Backup Service'; // Name shown in Services.msc
  Def.Description := 'Automatically backups critical database files.';
  Def.StartType := stAuto; // Auto-start with Windows
  Def.RunAs := raLocalSystem; // Running privileges
end;

initialization
  RegisterMapper;
end.
```

### 3. Implement the Daemon Logic / การสร้างคลาสทำงานเบื้องหลัง
In the Daemon unit (`uDaemon.pas`), implement the thread execution:

```pascal
unit uDaemon;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, daemonapp;

type
  TMyDaemon = class(TDaemon)
    procedure DaemonStart(Sender: TCustomDaemon; var OK: Boolean);
    procedure DaemonStop(Sender: TCustomDaemon; var OK: Boolean);
    procedure DaemonExecute(Sender: TCustomDaemon);
  private
    FRunning: Boolean;
    procedure LogMessage(const AMsg: string);
  end;

implementation

{$R *.lfm}

procedure TMyDaemon.LogMessage(const AMsg: string);
begin
  // Write logs (Windows Event Log or custom text file)
  // Here we write to local text log safely
  try
    with TStringList.Create do
    try
      if FileExists('C:\service_log.txt') then
        LoadFromFile('C:\service_log.txt');
      Add(FormatDateTime('yyyy-mm-dd hh:nn:ss : ', Now) + AMsg);
      SaveToFile('C:\service_log.txt');
    finally
      Free;
    end;
  except
    // Swallowing logs errors inside a service to prevent crash
  end;
end;

procedure TMyDaemon.DaemonStart(Sender: TCustomDaemon; var OK: Boolean);
begin
  LogMessage('Backup Service Starting...');
  FRunning := True;
  OK := True; // Report startup success to Windows Service Control Manager
end;

procedure TMyDaemon.DaemonExecute(Sender: TCustomDaemon);
begin
  LogMessage('Backup Service Entered Loop');
  while FRunning do
  begin
    // Perform task
    LogMessage('Performing auto-backup action...');
    
    // Sleep safely inside service thread loop
    // Check FRunning state or allow Windows SCM events to interrupt
    Sleep(60000); // Wait 1 minute
  end;
end;

procedure TMyDaemon.DaemonStop(Sender: TCustomDaemon; var OK: Boolean);
begin
  LogMessage('Backup Service Stopping...');
  FRunning := False;
  OK := True; // Report stop success
end;

initialization
  RegisterDaemon;
end.
```

### 4. Deploying the Service / การติดตั้งและถอนการติดตั้งบริการ
Compile the project to generate `BackupService.exe`.
Open the Windows Command Prompt (Cmd) as **Administrator** and run:

- **To install the service**:
  ```cmd
  BackupService.exe --install
  ```
- **To uninstall the service**:
  ```cmd
  BackupService.exe --uninstall
  ```
- **To start/stop/status via Windows commands**:
  ```cmd
  net start FpcBackupService
  net stop FpcBackupService
  ```

---

## Constraints / ข้อจำกัด
- **No GUI Interaction**: A Windows Service runs in Session 0, which is completely headless. Showing forms, `ShowMessage`, dialogs, or asking for input will freeze the service immediately.
- **Directory Paths**: The current directory of a running service is `%SYSTEMROOT%\System32` (not the directory of your executable). Always resolve absolute paths using `ExtractFilePath(ParamStr(0))` when referencing local config files or database paths.
- **Run as Administrator**: Registry modifications and service installations (`--install`) require full Administrator permissions on Windows.

## Expected Output / ผลลัพธ์ที่คาดหวัง
A compiled Windows service application that can register, unregister, start, and run background processes silently under the control of the Windows Service Control Manager.

---

## Prompting Guidelines / แนวทางการตั้งคำถาม (Gemini/Anti-Gravity)
Use this prompt to write Windows Services:
```text
Write a Windows Service application using the Lazarus TDaemon class.
Define the service lifecycle methods (OnStart, OnStop, OnPause, OnContinue).
Include code showing how to log events to the Windows Event Log.
```

## Gemini Model Recommendation / คำแนะนำโมเดล Gemini
- **Gemini 1.5 Pro / Gemini 2.0 Pro**: Recommended because writing background services requires understanding OS service control signals, registry states, and service security contexts.
- **Gemini 1.5 Flash / Gemini 2.0 Flash**: Good for generating simple background thread logic inside the service loop.

## Verification & Test Cases / วิธีตรวจสอบและกรณีทดสอบ
1. Compile the service binary. Install it on Windows using `YourService.exe -i`.
2. Verify it installs successfully in Windows Service Control Manager (`sc query YourService`).
3. Start the service, verify it executes, and uninstall using `YourService.exe -u`.
