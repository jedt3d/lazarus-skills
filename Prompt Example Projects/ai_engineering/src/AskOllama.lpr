program AskOllama;

{$mode objfpc}{$H+}

uses
  Classes, SysUtils, fphttpclient, fpjson, jsonparser;

var
  Client: TFPHTTPClient;
  RequestBody: TJSONObject;
  ResponseBody: string;
  Parser: TJSONParser;
  ResponseJson: TJSONData;
  ResponseText: string;
begin
  WriteLn('Ollama Local LLM Query Client');
  WriteLn('----------------------------');
  
  Client := TFPHTTPClient.Create(nil);
  RequestBody := TJSONObject.Create;
  try
    RequestBody.Add('model', 'llama3');
    RequestBody.Add('prompt', 'Why is Free Pascal fast? Write a 1-sentence answer.');
    RequestBody.Add('stream', False);

    Client.AddHeader('Content-Type', 'application/json');
    Client.ConnectTimeout := 5000; // 5s
    Client.IOTimeout := 30000;      // 30s
    
    WriteLn('Sending prompt to Ollama (http://localhost:11434)...');
    try
      ResponseBody := Client.Post('http://localhost:11434/api/generate', RequestBody.AsJSON);
      
      Parser := TJSONParser.Create(ResponseBody);
      try
        ResponseJson := Parser.Parse;
        try
          if ResponseJson.JSONType = jtObject then
          begin
            ResponseText := TJSONObject(ResponseJson).Get('response', '');
            WriteLn('AI Response:');
            WriteLn(ResponseText);
          end;
        finally
          ResponseJson.Free;
        end;
      finally
        Parser.Free;
      end;
    except
      on E: Exception do
      begin
        WriteLn('Error: Could not connect to Ollama. Make sure Ollama is running.');
        WriteLn('Details: ', E.Message);
      end;
    end;
  finally
    RequestBody.Free;
    Client.Free;
  end;
end.
