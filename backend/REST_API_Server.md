# Skill: REST API Server / การสร้าง REST API Server

**Description / คำอธิบาย**: Developing RESTful web API services in Free Pascal using the fpWeb framework (fcl-web) to handle HTTP routes and JSON request/response payloads. / การพัฒนาเว็บบริการ RESTful API ด้วยเฟรมเวิร์ก fpWeb (fcl-web) ของ Free Pascal ในการประมวลผลเส้นทาง HTTP และตอบสนองในรูปแบบข้อมูล JSON

---

## Purpose / วัตถุประสงค์
To construct lightweight HTTP endpoints in Free Pascal that parse client payloads, execute database commands, and return structured JSON arrays to client applications.

เพื่อพัฒนาระบบให้บริการเว็บ API หรือ HTTP Endpoints น้ำหนักเบาใน Free Pascal ซึ่งประมวลผลข้อมูลขาเข้า ตรวจสอบการเชื่อมต่อ และส่งผลลัพธ์กลับในรูป JSON อย่างรวดเร็ว

## When to Use / ควรใช้เมื่อใด
- When building a web service or backend microservice in Pascal.
- When creating a REST client interface for desktop applications.
- When you want to expose local SQLite data to web browsers or mobile apps.
- เมื่อต้องการให้บริการเซิร์ฟเวอร์ย่อย (Microservice) หรือแบ็กเอนด์ของเว็บด้วยภาษาปาสคาล
- เมื่อต้องการแปลงโปรแกรมให้เป็น REST API เพื่อส่งต่อข้อมูล SQLite ไปหาเว็บบราวเซอร์หรือแอปพลิเคชันมือถือ

---

## Procedure / ขั้นตอนการปฏิบัติ

### 1. Project Initialization / การเลือกรูปแบบโปรเจกต์
Lazarus includes an **fpWeb Application** template:
1. Select **File -> New**.
2. Expand **Project** and select **HTTP Application** (or **CGIDataModule Application**).
3. The template provides a `TFPHTTPApplication` manager and web modules.

1. ไปที่เมนู **File -> New**
2. เลือก **Project -> HTTP Application**
3. ตัวสร้างจะเตรียมคลาสแอปพลิเคชันจัดคิว HTTP และเว็บบอร์ดในการแยก URL

### 2. Creating an HTTP Route Handler / การเขียน Router ประมวลผล
Create an API route module (`uUserApiModule.pas`) that listens to `/api/users`:

```pascal
unit uUserApiModule;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, Classes, httpdefs, fphttp, fpjson, jsonparser;

type
  TUserApiModule = class(TFPWebModule)
    procedure UserAction(Sender: TObject; ARequest: TRequest; AResponse: TResponse; var Handled: Boolean);
  private
    procedure HandleGetUsers(AResponse: TResponse);
    procedure HandlePostUser(ARequest: TRequest; AResponse: TResponse);
  public
    constructor Create(AOwner: TComponent); override;
  end;

implementation

constructor TUserApiModule.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  // Define endpoint route path
  Self.OnRequest := @UserAction;
end;

procedure TUserApiModule.UserAction(Sender: TObject; ARequest: TRequest; AResponse: TResponse; var Handled: Boolean);
begin
  Handled := True;
  
  // Set default HTTP Headers for REST JSON APIs
  AResponse.ContentType := 'application/json';
  AResponse.SetCustomHeader('Access-Control-Allow-Origin', '*'); // CORS
  
  try
    if ARequest.Method = 'GET' then
      HandleGetUsers(AResponse)
    else if ARequest.Method = 'POST' then
      HandlePostUser(ARequest, AResponse)
    else
    begin
      AResponse.Code := 405; // Method Not Allowed
      AResponse.Content := '{"error": "Method Not Allowed"}';
    end;
  except
    on E: Exception do
    begin
      AResponse.Code := 500; // Internal Server Error
      AResponse.Content := Format('{"error": "%s"}', [E.Message]);
    end;
  end;
end;
```

### 3. Implementing GET and POST endpoints / จัดการฟังก์ชันดึงและเพิ่มข้อมูล
Use FPC's built-in `fpjson` unit to generate and parse JSON objects safely.

```pascal
procedure TUserApiModule.HandleGetUsers(AResponse: TResponse);
var
  JsonArray: TJSONArray;
  UserObj: TJSONObject;
begin
  JsonArray := TJSONArray.Create;
  try
    // Populate mock users (In production, load from SQL db)
    UserObj := TJSONObject.Create;
    UserObj.Add('id', 1);
    UserObj.Add('name', 'John Doe');
    UserObj.Add('email', 'john@example.com');
    JsonArray.Add(UserObj);

    UserObj := TJSONObject.Create;
    UserObj.Add('id', 2);
    UserObj.Add('name', 'Alice Smith');
    UserObj.Add('email', 'alice@example.com');
    JsonArray.Add(UserObj);

    AResponse.Code := 200;
    AResponse.Content := JsonArray.AsJSON;
  finally
    JsonArray.Free;
  end;
end;

procedure TUserApiModule.HandlePostUser(ARequest: TRequest; AResponse: TResponse);
var
  JsonParser: TJSONParser;
  JsonData: TJSONData;
  UserObj: TJSONObject;
  Name, Email: string;
begin
  if ARequest.Content = '' then
  begin
    AResponse.Code := 400;
    AResponse.Content := '{"error": "Empty body"}';
    Exit;
  end;

  JsonParser := TJSONParser.Create(ARequest.Content);
  try
    JsonData := JsonParser.Parse;
    try
      if JsonData.JSONType = jtObject then
      begin
        UserObj := TJSONObject(JsonData);
        Name := UserObj.Get('name', '');
        Email := UserObj.Get('email', '');
        
        // Process new user creation (Save to Database)
        
        AResponse.Code := 201; // Created
        AResponse.Content := Format('{"status": "success", "message": "User %s created"}', [Name]);
      end
      else
      begin
        AResponse.Code := 400;
        AResponse.Content := '{"error": "Invalid JSON type"}';
      end;
    finally
      JsonData.Free;
    end;
  finally
    JsonParser.Free;
  end;
end;
```

### 4. Running the Main Server / การเปิดเซิร์ฟเวอร์หลัก
In the main project `.lpr`, define the port and host:

```pascal
program ApiServer;

{$mode objfpc}{$H+}

uses
  fphttpapp, uUserApiModule;

begin
  Application.Port := 8080; // Web server port
  Application.Initialize;
  
  // Register uUserApiModule to '/api/users' path
  HTTPRouter.RegisterRoute('api/users', TUserApiModule);
  
  Application.Run;
end.
```

---

## Constraints / ข้อจำกัด
- **JSON Memory Cleanup**: Objects parsed by `TJSONParser` must be manually freed. Be careful: adding a JSON object to a `TJSONArray` passes ownership; freeing the array will free the child objects. Do not double-free them.
- **Port Conflict**: On Windows systems, check that port `8080` (or your chosen port) is not in use by other software. Wrap server start in a try-except block or catch binding failures.
- **Thread Handling**: The default `TFPHTTPApplication` runs single-threaded. For high-concurrency requirements on production Windows servers, use thread pooling or deploy as a CGI module behind IIS/Nginx.

## Expected Output / ผลลัพธ์ที่คาดหวัง
An executable server listening on port 8080. Sending a GET request returns a JSON list of users, and posting a JSON payload returns a success message.

---

## Prompting Guidelines / แนวทางการตั้งคำถาม (Gemini/Anti-Gravity)
Use this prompt to generate REST server routes:
```text
Create a REST API endpoint module in Free Pascal using fpWeb (TFPWebModule).
Handle incoming GET and POST requests, parse the body content as JSON, and return a JSON payload with appropriate HTTP status codes.
```

## Gemini Model Recommendation / คำแนะนำโมเดล Gemini
- **Gemini 1.5 Flash / Gemini 2.0 Flash**: Great for writing REST controllers, route mapping, and JSON response payloads.
- **Gemini 1.5 Pro / Gemini 2.0 Pro**: Recommended for designing custom authentication middleware or managing thread-safe application states in REST servers.

## Verification & Test Cases / วิธีตรวจสอบและกรณีทดสอบ
1. Write a mock test using `TRequest` and `TResponse` objects without starting a real socket server.
2. Feed different HTTP verbs (GET, POST) and query parameters, and assert that status codes and JSON payloads are returned correctly.
