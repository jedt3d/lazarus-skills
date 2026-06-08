# Skill: SOA & SOAP-to-REST Migration / สถาปัตยกรรมแบบบริการและการย้ายระบบจาก SOAP เป็น REST

**Description / คำอธิบาย**: Transitioning from monolithic n-Tier systems to decoupled Service-Oriented Architectures (SOA) and migrating legacy XML-based SOAP services to modern JSON-over-HTTP RESTful APIs in Free Pascal and Lazarus. / การเปลี่ยนผ่านจากสถาปัตยกรรม n-Tier แบบเดิม ไปสู่สถาปัตยกรรมแบบบริการ (SOA) และการย้ายระบบเว็บเซอร์วิสจาก SOAP XML ดั้งเดิม ไปเป็น RESTful API ด้วยรูปแบบข้อมูล JSON ใน Free Pascal และ Lazarus

---

## Purpose / วัตถุประสงค์
To modernize legacy network communications in Lazarus systems. Migrating from SOAP XML to JSON REST APIs reduces bandwidth consumption (by eliminating heavy SOAP envelopes), simplifies client integration (web, mobile, and desktop can easily parse JSON), and decouples application services into modular, separately deployable SOA endpoints.

เพื่ออัปเดตระบบสื่อสารข้อมูลเครือข่ายของโปรแกรม Lazarus ให้ทันสมัย การย้ายจาก SOAP XML มาสู่ JSON REST APIs ช่วยลดปริมาณการรับส่งข้อมูลผ่านเครือข่าย (ตัด XML Envelope ขนาดใหญ่ออก) ทำให้ระบบฝั่งไคลเอนต์ (ทั้งเว็บ, มือถือ, และโปรแกรมเดสก์ท็อป) เชื่อมต่อได้ง่าย และช่วยจัดเรียงบริการต่างๆ ให้แยกออกจากกันเป็นส่วนย่อยแบบ SOA

## When to Use / ควรใช้เมื่อใด
- When refactoring legacy Lazarus/Delphi clients that communicate via old DCOM, SOAP, or XML-RPC protocols.
- When expanding desktop services to be consumed by external web applications or third-party APIs.
- When decoupling a large database backend into a microservices or SOA-based architecture on Windows.
- เมื่อต้องการปรับปรุงโปรแกรมเก่าใน Lazarus/Delphi ที่ยังเรียกข้อมูลผ่าน DCOM, SOAP หรือ XML-RPC
- เมื่อมีโครงการขยายขอบเขตการใช้งานเดสก์ท็อปให้รองรับการเชื่อมต่อกับเว็บแอปพลิเคชันหรือ API ภายนอก
- เมื่อต้องสลายโครงสร้างสถาปัตยกรรมขนาดใหญ่ (Monolith) ออกเป็นบริการย่อยแบบ SOA บน Windows

---

## Procedure / ขั้นตอนการปฏิบัติ

### 1. Conceptual Shift / การปรับเปลี่ยนแนวคิดการสื่อสารข้อมูล
-   **SOAP XML (Legacy)**: Sending massive XML bodies requesting a specific procedure (RPC) inside an HTTP POST wrapper.
-   **REST JSON (Modern)**: Using standard HTTP verbs (`GET`, `POST`, `PUT`, `DELETE`) pointing to resource URIs, returning raw JSON arrays.

### 2. Defining the Service Interface (SOA Contracts) / การกำหนดสัญญาบริการ (SOA Contract)
Design contract interfaces that specify services without binding them to HTTP protocols.

```pascal
unit uServiceContracts;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpjson;

type
  // Clean contract representing an inventory query service
  IInventoryService = interface
    ['{B95A2E2C-88FA-4C10-9E11-37EAD24FBE1A}']
    function GetStockCount(const AProductCode: string): Integer;
    function GetProductDetailsJson(const AProductCode: string): TJSONObject;
  end;

implementation

end.
```

### 3. Implementing the REST API Endpoint (fpWeb) / การทำเว็บเซิร์ฟเวอร์ด้วย fpWeb
Wrap the service implementation behind a lightweight REST router using `fcl-web` (fpWeb) units.

```pascal
unit uRestInventoryEndpoint;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, Classes, httpdefs, fpHTTP, fpjson, jsonparser, uServiceContracts;

type
  TInventoryRestModule = class(THTMLHTTPModule)
  private
    FService: IInventoryService; // Injected backend service
  public
    constructor Create(AOwner: TComponent; AService: IInventoryService); overload;
    procedure HandleRequest(ARequest: TRequest; AResponse: TResponse); override;
  end;

implementation

constructor TInventoryRestModule.Create(AOwner: TComponent; AService: IInventoryService);
begin
  inherited Create(AOwner);
  FService := AService;
end;

procedure TInventoryRestModule.HandleRequest(ARequest: TRequest; AResponse: TResponse);
var
  ProductCode: string;
  ResultJson: TJSONObject;
begin
  AResponse.ContentType := 'application/json';
  
  // Enforce HTTP Method GET for resource query
  if ARequest.Method <> 'GET' then
  begin
    AResponse.Code := 450; // Custom/Invalid method code or 405 Method Not Allowed
    AResponse.CodeText := 'Method Not Allowed';
    AResponse.Content := '{"error": "Only GET requests are allowed"}';
    Exit;
  end;
  
  ProductCode := ARequest.QueryFields.Values['code'];
  if ProductCode = '' then
  begin
    AResponse.Code := 400;
    AResponse.CodeText := 'Bad Request';
    AResponse.Content := '{"error": "Missing parameter: code"}';
    Exit;
  end;
  
  try
    ResultJson := FService.GetProductDetailsJson(ProductCode);
    try
      AResponse.Code := 200;
      AResponse.Content := ResultJson.AsJSON;
    finally
      ResultJson.Free;
    end;
  except
    on E: Exception do
    begin
      AResponse.Code := 500;
      AResponse.Content := '{"error": "' + E.Message + '"}';
    end;
  end;
end;

end.
```

---

## Prompting Guidelines / แนวทางการตั้งคำถาม (Gemini/Anti-Gravity)
Use this prompt format to guide the AI model in migrating SOAP services to JSON REST endpoints in Pascal:

```text
Please help me migrate a legacy SOAP XML web service method to a modern JSON RESTful endpoint in Free Pascal.
Requirements:
1. Replace the XML SOAP input parser with parameter extraction from QueryFields (GET) or request JSON parsing from Content (POST/PUT) using fpjson.
2. Build the REST endpoint structure using fpWeb (THTMLHTTPModule or TFPWebModule).
3. Return the response as a JSON string with the ContentType set to 'application/json'.
4. Ensure correct HTTP status codes are set (e.g. 200 for OK, 400 for bad parameters, 405 for incorrect verbs).
5. All code must compile under {$mode objfpc}{$H+}.

SOAP Code / Payload to Migrate:
[Insert your SOAP unit or XML payload here]
```

---

## Gemini Model Recommendation / คำแนะนำโมเดล Gemini
- **For Defining SOA Architecture and Contracts (การออกแบบบริการและอินเทอร์เฟซสัญญา)**: Use **Gemini 1.5 Pro** / **Gemini 2.0 Pro**. Organizing multi-module SOA interactions and mapping business services into clean interfaces require deep reasoning capabilities.
- **For Mapping JSON payloads & writing endpoints (การแปลงข้อมูล JSON และเขียนโค้ด Endpoint)**: Use **Gemini 1.5 Flash** / **Gemini 2.0 Flash**. Writing parsing code for query strings and translating database records into JSON fields is highly repetitive and efficient for Flash.

---

## Verification & Test Cases / วิธีตรวจสอบและกรณีทดสอบ

### Test Case: Simulating HTTP Request and JSON Response / กรณีทดสอบ: การจำลองเว็บร้องขอข้อมูลและการตอบกลับ JSON
Validate that the REST module processes GET parameters and returns correctly structured JSON payloads without starting an actual network socket port.

```pascal
unit uRestInventoryTest;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry, httpdefs, fpjson, jsonparser, SysUtils, Classes,
  uRestInventoryEndpoint, uServiceContracts;

type
  // Mock service
  TMockInventoryService = class(TInterfacedObject, IInventoryService)
  public
    function GetStockCount(const AProductCode: string): Integer;
    function GetProductDetailsJson(const AProductCode: string): TJSONObject;
  end;

  TInventoryRestTest = class(TTestCase)
  published
    procedure TestGetInventoryDetails;
  end;

implementation

{ TMockInventoryService }
function TMockInventoryService.GetStockCount(const AProductCode: string): Integer;
begin
  Result := 42;
end;

function TMockInventoryService.GetProductDetailsJson(const AProductCode: string): TJSONObject;
begin
  Result := TJSONObject.Create;
  Result.Add('code', AProductCode);
  Result.Add('stock', 42);
  Result.Add('status', 'instock');
end;

{ TInventoryRestTest }
procedure TInventoryRestTest.TestGetInventoryDetails;
var
  MockService: IInventoryService;
  RestModule: TInventoryRestModule;
  Request: TRequest;
  Response: TResponse;
  Parser: TJSONParser;
  ResponseData: TJSONData;
begin
  MockService := TMockInventoryService.Create;
  RestModule := TInventoryRestModule.Create(nil, MockService);
  
  // Create simulated request and response
  Request := TRequest.Create;
  Response := TResponse.Create(nil);
  try
    Request.Method := 'GET';
    Request.QueryString := 'code=PROD-999';
    Request.QueryFields.Values['code'] := 'PROD-999';
    
    RestModule.HandleRequest(Request, Response);
    
    AssertEquals('HTTP Status should be 200', 200, Response.Code);
    AssertEquals('ContentType should be JSON', 'application/json', Response.ContentType);
    
    // Parse response body
    Parser := TJSONParser.Create(Response.Content);
    try
      ResponseData := Parser.Parse;
      try
        AssertEquals('Code value must match request', 'PROD-999', ResponseData.FindPath('code').AsString);
        AssertEquals('Stock value must be 42', 42, ResponseData.FindPath('stock').AsInteger);
      finally
        ResponseData.Free;
      end;
    finally
      Parser.Free;
    end;
  finally
    Response.Free;
    Request.Free;
    RestModule.Free;
  end;
end;

initialization
  RegisterTest(TInventoryRestTest);
end.
```

---

## Constraints / ข้อจำกัด
- **Threading Safety / ความปลอดภัยในการทำงานมัลติเธรด**: fpWeb request handlers run concurrently when deployed in multi-threaded servers (like built-in `TFPHTTPServer` or IIS ISAPI modules). Make sure any injected database connection or class object is thread-local or properly synchronized.
- **Strict Payload Validations / ตรวจความถูกต้องอย่างเข้มงวด**: Do not trust request payloads. Always wrap request parsing inside `try...except` blocks to handle malformed JSON strings without crashing the server thread.

## Expected Output / ผลลัพธ์ที่คาดหวัง
A lightweight, fast REST API endpoint written in Pascal that serializes payloads into JSON and runs successfully under load testing without memory leaks.
