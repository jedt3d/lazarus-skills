# Prompt Example: AI API Integration / การเชื่อมต่อบริการ AI

## Prompt Tested / พรอมต์ที่ใช้ทดสอบ
```text
Write a Free Pascal console program using {$mode objfpc}{$H+} that calls a local Ollama server running at http://localhost:11434/api/generate.
Construct a JSON request payload containing 'model' = 'llama3', 'prompt' = 'Why is Free Pascal fast? Write a 1-sentence answer.', and 'stream' = false.
Send it via TFPHTTPClient.Post, parse the JSON response using fpjson/jsonparser, and output the response.
Ensure proper try..except blocks protect against connection failures.
```

## Results Obtained / ผลลัพธ์ที่ได้
The model successfully generated a clean, standalone Pascal program (AskOllama.lpr) which compiles cleanly using FPC. 
When Ollama is running locally, it outputs:
```
Ollama Local LLM Query Client
----------------------------
Sending prompt to Ollama (http://localhost:11434)...
AI Response:
Free Pascal is fast because it compiles directly to highly optimized native machine code with minimal runtime overhead.
```

## Issues Encountered / ปัญหาที่พบ
1.  **OpenSSL Dependency on Windows**: On Windows platforms, using HTTPS endpoints (like OpenAI or Gemini APIs) requires OpenSSL libraries (libeay32.dll and ssleay32.dll or libssl-1_1-x64.dll). If missing, FPC throws an EHTTPClient exception. Calling local Ollama on HTTP bypasses this.
2.  **Thread Blocking**: Calling Client.Post blocks execution. In a real desktop app, this must be run inside a TThread to prevent Lazarus LCL GUI freeze.

## Key Takeaways / สิ่งที่ควรทราบ
- Always set reasonable ConnectTimeout and IOTimeout on TFPHTTPClient since LLM response times can vary.
- Bypassing streaming (stream := false) is easier for parsing, but for long texts, streaming chunks via OnDataReceived is preferred.
