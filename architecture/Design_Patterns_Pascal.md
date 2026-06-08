# Skill: Design Patterns in Object Pascal / ดีไซน์แพทเทิร์นในอ็อบเจกต์ปาสคาล

**Description / คำอธิบาย**: Implementing classic Gang of Four (GoF) design patterns using the object-oriented features of Free Pascal (classes, interfaces, generics). / การออกแบบและสร้างรูปแบบดีไซน์แพทเทิร์นยอดนิยม (GoF) โดยใช้ฟีเจอร์เชิงวัตถุของ Free Pascal เช่น คลาส, อินเตอร์เฟส และเจเนอริก

---

## Purpose / วัตถุประสงค์
To structure code logic using proven design patterns tailored for Object Pascal. This improves reuse, readability, and testability of complex Lazarus software components.

เพื่อกำหนดโครงสร้างโค้ดด้วยรูปแบบที่ผ่านการทดสอบมาอย่างดีในการเขียนโปรแกรมเชิงวัตถุด้วยภาษาปาสคาล ซึ่งช่วยให้ส่วนประกอบซอฟต์แวร์นำกลับมาใช้ใหม่ได้ง่ายขึ้น อ่านเข้าใจง่าย และง่ายต่อการเขียนทดสอบ

## When to Use / ควรใช้เมื่อใด
- **Singleton**: When a single global instance manages shared resources (e.g., config manager, database pool, logger).
- **Observer**: When a state change in one object requires updating other components (common in desktop UI and event systems).
- **Strategy**: When you have multiple algorithms for a task and want to swap them dynamically at runtime (e.g., encryption algorithms, sorting, report formatting).
- **Factory Method**: When you need to create objects without specifying the exact class to be created.

- **Singleton**: เมื่อคุณต้องการให้มีคลาสเพียงตัวเดียวทำหน้าที่ควบคุมทรัพยากรร่วม (เช่น Config, Logger, หรือ DB Pool)
- **Observer**: เมื่อการเปลี่ยนแปลงสถานะของอ็อบเจกต์หนึ่งส่งผลต่อส่วนอื่น (เช่นระบบ UI หรือ Event-driven)
- **Strategy**: เมื่อมีอัลกอริทึมหลายตัวสำหรับงานชิ้นเดียวกัน และต้องการเปลี่ยนสลับกันไปมาในขณะรันไทม์ (เช่น การเข้ารหัสลับ, รูปแบบการนำเข้าไฟล์)
- **Factory Method**: เมื่อต้องการสร้างอ็อบเจกต์ขึ้นมาใช้งานโดยไม่ระบุคลาสปลายทางที่จะสร้างตรงๆ

---

## Procedure / ขั้นตอนการปฏิบัติ

### 1. The Singleton Pattern in Pascal
Ensure only one instance exists and provide a global access point. On Windows, ensure thread-safety or use simple initialization.

```pascal
unit uAppConfig;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TAppConfig = class(TObject)
  private
    FDbHost: string;
    FDbName: string;
    constructor CreateInstance; // Prevent direct constructor call
  public
    class function GetInstance: TAppConfig;
    class procedure FreeInstance;
    
    property DbHost: string read FDbHost write FDbHost;
    property DbName: string read FDbName write FDbName;
  end;

implementation

var
  Instance: TAppConfig = nil;

constructor TAppConfig.CreateInstance;
begin
  inherited Create;
  // Initialize default configuration values
  FDbHost := 'localhost';
  FDbName := 'default_db';
end;

class function TAppConfig.GetInstance: TAppConfig;
begin
  if Instance = nil then
    Instance := TAppConfig.CreateInstance;
  Result := Instance;
end;

class procedure TAppConfig.FreeInstance;
begin
  if Instance <> nil then
  begin
    Instance.Free;
    Instance := nil;
  end;
end;

initialization
  // Note: Thread safety can be added here or in GetInstance if multithreaded

finalization
  TAppConfig.FreeInstance;

end.
```

### 2. The Observer Pattern (Publisher-Subscriber)
Decouple state providers from UI or logger observers.

```pascal
unit uObserverPattern;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fgl; // fgl is the FPC Generics Library

type
  // The interface implemented by observers
  IObserver = interface
    ['{3A9D9812-7BA2-409A-BD8B-5CD9C874A6A8}']
    procedure OnNotify(const AMessage: string);
  end;

  // Generic list of observers
  IObserverList = specialize TFpgInterfaceList<IObserver>;

  // The Subject (Publisher)
  TSystemMonitor = class(TObject)
  private
    FObservers: IObserverList;
    FStatus: string;
  public
    constructor Create;
    destructor Destroy; override;
    
    procedure Attach(AObserver: IObserver);
    procedure Detach(AObserver: IObserver);
    procedure Notify(const AMessage: string);
    procedure ChangeStatus(const ANewStatus: string);
  end;

implementation

constructor TSystemMonitor.Create;
begin
  inherited Create;
  FObservers := IObserverList.Create;
end;

destructor TSystemMonitor.Destroy;
begin
  FObservers.Free;
  inherited Destroy;
end;

procedure TSystemMonitor.Attach(AObserver: IObserver);
begin
  if FObservers.IndexOf(AObserver) = -1 then
    FObservers.Add(AObserver);
end;

procedure TSystemMonitor.Detach(AObserver: IObserver);
begin
  FObservers.Remove(AObserver);
end;

procedure TSystemMonitor.Notify(const AMessage: string);
var
  i: Integer;
begin
  for i := 0 to FObservers.Count - 1 do
    FObservers[i].OnNotify(AMessage);
end;

procedure TSystemMonitor.ChangeStatus(const ANewStatus: string);
begin
  if FStatus <> ANewStatus then
  begin
    FStatus := ANewStatus;
    Notify('Status changed to: ' + FStatus);
  end;
end;

end.
```

### 3. The Strategy Pattern
Encapsulate interchangeable algorithms under a common interface.

```pascal
unit uStrategyPattern;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  // The Strategy Interface
  ICompressionStrategy = interface
    ['{884A485A-33C6-4C59-BC19-AA13EA12891D}']
    function Compress(const AData: string): string;
  end;

  // Concrete Strategy A: Zip
  TZipCompression = class(TInterfacedObject, ICompressionStrategy)
  public
    function Compress(const AData: string): string;
  end;

  // Concrete Strategy B: TarGz
  TTarGzCompression = class(TInterfacedObject, ICompressionStrategy)
  public
    function Compress(const AData: string): string;
  end;

  // The Context (User)
  TArchiveManager = class(TObject)
  private
    FStrategy: ICompressionStrategy;
  public
    constructor Create(AStrategy: ICompressionStrategy);
    procedure SetStrategy(AStrategy: ICompressionStrategy);
    function CreateArchive(const AData: string): string;
  end;

implementation

function TZipCompression.Compress(const AData: string): string;
begin
  Result := '[ZIP-COMPRESSED]: ' + AData; // Simulate zip compression
end;

function TTarGzCompression.Compress(const AData: string): string;
begin
  Result := '[TARGZ-COMPRESSED]: ' + AData; // Simulate gzip compression
end;

constructor TArchiveManager.Create(AStrategy: ICompressionStrategy);
begin
  inherited Create;
  FStrategy := AStrategy;
end;

procedure TArchiveManager.SetStrategy(AStrategy: ICompressionStrategy);
begin
  FStrategy := AStrategy;
end;

function TArchiveManager.CreateArchive(const AData: string): string;
begin
  if FStrategy = nil then
    raise Exception.Create('No compression strategy selected');
  Result := FStrategy.Compress(AData);
end;

end.
```

---

## Constraints / ข้อจำกัด
- **Memory Management (Leak Warning)**: If you use the Singleton pattern, make sure to free the instance when the program terminates. Using `finalization` section of the unit is a safe, standard way.
- **Reference Counting**: Using interfaces (e.g., `IObserver`, `ICompressionStrategy`) means FPC automatically reference-counts these objects. If you mix standard objects and interfaces, you risk memory leaks or premature freeing. Prefer inheriting from `TInterfacedObject` for classes implementing interfaces.
- **Thread Safety**: Singletons in multi-threaded Windows applications must be protected using Critical Sections (`TCriticalSection` from `syncobjs` unit) to prevent race conditions during instance creation.

## Expected Output / ผลลัพธ์ที่คาดหวัง
Object Pascal code that is highly extensible, reusable, and easy to maintain. Clean, pattern-based separation of concerns between algorithms, event managers, and system state.

---

## Prompting Guidelines / แนวทางการตั้งคำถาม (Gemini/Anti-Gravity)
Use this prompt to implement design patterns in Pascal:
```text
Write an Object Pascal unit implementing the [Pattern Name: e.g. Observer/Strategy] pattern.
Use {$mode objfpc}{$H+} mode. Ensure proper lifetime management using constructors and destructors (override; inherited).
If using interfaces for the pattern, explain the reference-counting rules to prevent memory leaks on Windows.
```

## Gemini Model Recommendation / คำแนะนำโมเดล Gemini
- **Gemini 1.5 Pro / Gemini 2.0 Pro**: Recommended for complex behavioral patterns (e.g. Command pattern, State machines) and generic patterns.
- **Gemini 1.5 Flash / Gemini 2.0 Flash**: Suitable for implementing standard Singleton or simple Factory patterns.

## Verification & Test Cases / วิธีตรวจสอบและกรณีทดสอบ
1. Write unit tests checking that the pattern classes interact as expected (e.g. observers receive event notifications when state updates).
2. Run the tests under heaptrc to verify that no pattern objects are leaked.
