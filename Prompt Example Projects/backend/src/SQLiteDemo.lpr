program SQLiteDemo;

{$mode objfpc}{$H+}

uses
  Classes, SysUtils, sqldb, sqlite3conn;

var
  Conn: TSQLite3Connection;
  Tx: TSQLTransaction;
  Query: TSQLQuery;
begin
  WriteLn('SQLite Database Persist Demo');
  WriteLn('---------------------------');
  
  Conn := TSQLite3Connection.Create(nil);
  Tx := TSQLTransaction.Create(nil);
  Query := TSQLQuery.Create(nil);
  try
    Conn.DatabaseName := 'test.db';
    Conn.Transaction := Tx;
    Tx.Database := Conn;
    Query.Database := Conn;
    Query.Transaction := Tx;

    Conn.Open;
    WriteLn('Database connected.');

    // Create Table if not exists
    Query.SQL.Text := 'CREATE TABLE IF NOT EXISTS logs (id INTEGER PRIMARY KEY, msg TEXT);';
    Query.ExecSQL;
    Tx.Commit; // Commit table creation

    // Insert parameterized data within transaction
    Tx.StartTransaction;
    Query.SQL.Text := 'INSERT INTO logs (msg) VALUES (:msg);';
    Query.ParamByName('msg').AsString := 'System started at ' + DateTimeToStr(Now);
    Query.ExecSQL;
    
    Tx.Commit; // Commit record insertion
    WriteLn('Record inserted successfully.');

    // Query data
    Query.SQL.Text := 'SELECT * FROM logs ORDER BY id DESC LIMIT 5;';
    Query.Open;
    WriteLn('Last logs:');
    while not Query.EOF do
    begin
      WriteLn(' - ID: ', Query.FieldByName('id').AsInteger, ' Msg: ', Query.FieldByName('msg').AsString);
      Query.Next;
    end;
    Query.Close;

  except
    on E: Exception do
    begin
      if Tx.Active then
        Tx.Rollback;
      WriteLn('Database Error: ', E.Message);
    end;
  end;

  Query.Free;
  Tx.Free;
  Conn.Free;
end.
