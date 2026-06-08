# Skill: AI API Integration / การเชื่อมต่อบริการ AI

**Description / คำอธิบาย**: Integrating Large Language Model (LLM) APIs (OpenAI, Gemini, Ollama) into Free Pascal applications using TFPHTTPClient and the fpjson/jsonparser parsing units. / การเชื่อมโยงสตรีมข้อมูลผ่าน LLM Web API (OpenAI, Gemini, Ollama) เข้าสู่แอปพลิเคชันปาสคาล โดยใช้ TFPHTTPClient และชุดคำสั่งวิเคราะห์ JSON (fpjson/jsonparser)

---

## Purpose / วัตถุประสงค์
To connect Lazarus desktop applications with cloud or local AI services, construct HTTP POST requests with appropriate headers, and parse complex JSON response tokens safely.

เพื่อเชื่อมต่อโปรแกรมเดสก์ท็อปปาสคาลเข้ากับบริการ AI ทั้งระดับคลาวด์และระดับเครื่องโลคัล (Ollama) เรียนรู้วิธีตั้งค่าหัวรับส่งข้อมูล HTTP POST การกำหนดพารามิเตอร์ และการแยกแยะคำตอบแบบ JSON กลับมาประมวลผล

## When to Use / ควรใช้เมื่อใด
- When adding generative AI features (e.g. text completion, code generation, chatbots) to a desktop GUI app.
- When querying local offline LLMs (via Ollama) from Windows background services.
- เมื่อต้องการเพิ่มระบบช่วยคิดสร้างสรรค์ข้อมูล (Generative AI), ระบบถามตอบ (Chatbot) เข้าสู่โปรแกรมเดสก์ท็อป
- เมื่อต้องการส่งคำสั่งหาเครื่องแม่ข่าย AI ท้องถิ่น (Ollama) ผ่านโปรแกรมวินโดวส์เซอร์วิสเบื้องหลัง

---

## Procedure / ขั้นตอนการปฏิบัติ

### 1. Requirements / สิ่งที่ต้องใช้
To call HTTPS REST APIs on Windows, Free Pascal utilizes OpenSSL libraries. Ensure `libeay32.dll` and `ssleay32.dll` (or `libssl.dll` / `libcrypto.dll` depending on version) are placed in the same folder as your executable. Use the `fphttpclient` and `openssl` units.

ในการใช้ HTTPS บน Windows โปรแกรม FPC จะต้องสามารถเข้าถึงไฟล์ไลบรารีของ OpenSSL (เช่น `libeay32.dll` และ `ssleay32.dll`) ซึ่งต้องคัดลอกมาวางไว้คู่กับไฟล์ `.exe` เสมอ

### 2. Implementation: Call Ollama API (Local LLM) / การเรียกใช้งาน Ollama ในเครื่อง
Ollama runs locally on `http://localhost:11434` and does not require SSL or API keys, making it an excellent development and debugging target.

Ollama เป็นโมเดลรันโลคัลแบบไม่ต้องมี Key หรือต่ออินเทอร์เน็ต เหมาะสำหรับการทดสอบ:

```pascal
unit uOllamaService;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fphttpclient, fpjson, jsonparser;

type
  TOllamaClient = class(TObject)
  private
    FHttpClient: TFPHTTPClient;
  public
    constructor Create;
    destructor Destroy; override;
    function AskPrompt(const AMsgPrompt: string): string;
  end;

implementation

constructor TOllamaClient.Create;
begin
  inherited Create;
  FHttpClient := TFPHTTPClient.Create(nil);
  // Set connection timeouts (LLMs take time to respond)
  FHttpClient.ConnectTimeout := 5000; // 5 seconds
  FHttpClient.IOTimeout := 60000;      // 60 seconds for processing
end;

destructor TOllamaClient.Destroy;
begin
  FHttpClient.Free;
  inherited Destroy;
end;

function TOllamaClient.AskPrompt(const AMsgPrompt: string): string;
var
  RequestBody: TJSONObject;
  ResponseBody: string;
  ResponseJson: TJSONData;
  Parser: TJSONParser;
begin
  Result := '';
  RequestBody := TJSONObject.Create;
  try
    // Construct the Ollama prompt JSON payload
    RequestBody.Add('model', 'llama3');
    RequestBody.Add('prompt', AMsgPrompt);
    RequestBody.Add('stream', False); // Request complete text instead of stream

    // Add HTTP Headers
    FHttpClient.AddHeader('Content-Type', 'application/json');

    // Send HTTP POST request
    ResponseBody := FHttpClient.Post('http://localhost:11434/api/generate', RequestBody.AsJSON);
    
    // Parse response JSON
    Parser := TJSONParser.Create(ResponseBody);
    try
      ResponseJson := Parser.Parse;
      try
        if ResponseJson.JSONType = jtObject then
          Result := TJSONObject(ResponseJson).Get('response', '');
      finally
        ResponseJson.Free;
      end;
    finally
      Parser.Free;
    end;

  finally
    RequestBody.Free;
  end;
end;

end.
```

### 3. Calling Cloud APIs (e.g. OpenAI GPT-4) / การเรียกใช้ระบบคลาวด์ OpenAI
For secure cloud providers, set the Authorization header and API key.

```pascal
function AskOpenAI(const APrompt, AApiKey: string): string;
var
  Client: TFPHTTPClient;
  RequestBody, MessageObj: TJSONObject;
  MessagesArray: TJSONArray;
  ResponseStr: string;
  Parser: TJSONParser;
  ResponseJson: TJSONData;
begin
  Result := '';
  Client := TFPHTTPClient.Create(nil);
  RequestBody := TJSONObject.Create;
  try
    // Set headers with API Key auth
    Client.AddHeader('Content-Type', 'application/json');
    Client.AddHeader('Authorization', 'Bearer ' + AApiKey);

    // Build Messages array
    MessagesArray := TJSONArray.Create;
    MessageObj := TJSONObject.Create;
    MessageObj.Add('role', 'user');
    MessageObj.Add('content', APrompt);
    MessagesArray.Add(MessageObj);

    RequestBody.Add('model', 'gpt-4');
    RequestBody.Add('messages', MessagesArray);

    // Call HTTPS OpenAI endpoint
    ResponseStr := Client.Post('https://api.openai.com/v1/chat/completions', RequestBody.AsJSON);

    // Parse out choices[0].message.content
    Parser := TJSONParser.Create(ResponseStr);
    try
      ResponseJson := Parser.Parse;
      try
        Result := TJSONObject(ResponseJson)
          .Arrays['choices']
          .Objects[0]
          .Objects['message']
          .Get('content', '');
      finally
        ResponseJson.Free;
      end;
    finally
      Parser.Free;
    end;

  finally
    RequestBody.Free;
    Client.Free;
  end;
end;
```

---

## Constraints / ข้อจำกัด
- **Sync Blocking**: `TFPHTTPClient.Post` is a blocking network call. Running this directly inside the main UI thread will freeze the Lazarus form during API queries. Always execute AI calls inside a background worker thread (`TThread`) or use asynchronous clients.
- **API Key Security**: Never hardcode API keys directly into source code. Always load them at runtime from local environment variables (`GetEnvironmentVariable('OPENAI_API_KEY')`) or secure encrypted databases.

## Expected Output / ผลลัพธ์ที่คาดหวัง
A modular Pascal service client that constructs valid JSON payloads, issues HTTP POST requests with proper credentials, and extracts generated AI tokens.

---

## Prompting Guidelines / แนวทางการตั้งคำถาม (Gemini/Anti-Gravity)
Use this prompt to ask Gemini to generate code for calling LLMs in Lazarus:
```text
Please write an Object Pascal class using TFPHTTPClient to connect to the [Gemini/OpenAI/Ollama] API. 
Ensure that:
1. It uses {$mode objfpc}{$H+} and performs JSON parsing with fpjson and jsonparser.
2. Implement error handling to catch network timeouts and parse API error JSON responses.
3. Include a TThread wrapper example so it does not block the Lazarus LCL GUI thread.
```

## Gemini Model Recommendation / คำแนะนำโมเดล Gemini
- **Gemini 1.5 Flash / Gemini 2.0 Flash**: Ideal for generating simple HTTP call wrapper code, standard JSON payloads, and basic data-mapping models.
- **Gemini 1.5 Pro / Gemini 2.0 Pro**: Recommended for writing complex streaming-response token handlings, SSE (Server-Sent Events) chunk parsers, or robust background threading queues.

## Verification & Test Cases / วิธีตรวจสอบและกรณีทดสอบ
To verify correct JSON payload mapping and response parsing:
1. Compile a console test app linking your AI service unit.
2. Inject a mock JSON string representing the API response into your parser helper, and assert that the correct text content is extracted.
3. Run the app on Windows and check that OpenSSL DLLs are loaded successfully.
