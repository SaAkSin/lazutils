{ Tests what packages that build on LazUtils need most: text, encodings, files and XML,
  all with Korean text. }
program LazUtilsTests;

{$APPTYPE CONSOLE}

uses
  SysUtils, Classes, Process, LazUTF8, LazUTF16, LazFileUtils, FileUtil, LConvEncoding, Masks,
  AvgLvlTree, Laz2_DOM, Laz2_XMLRead, Laz2_XMLWrite, GraphType, UTF8Process;

var
  Failures: Integer = 0;

procedure Check(const Name: string; Good: Boolean);
begin
  if Good then
    WriteLn('ok   ', Name)
  else
  begin
    WriteLn('FAIL ', Name);
    Inc(Failures);
  end;
end;

procedure TestText;
begin
  Check('UTF8Length counts characters', UTF8Length('한글A') = 3);
  Check('UTF8Copy', UTF8Copy('아띠 스튜디오', 1, 2) = '아띠');
  Check('UTF8Pos', UTF8Pos('스튜디오', '아띠 스튜디오') = 4);
  Check('UTF8UpperCase', UTF8UpperCase('éa한') = 'ÉA한');
  Check('UTF-16 and back', UTF16ToUTF8(UTF8ToUTF16('한😀')) = '한😀');
  Check('Masks', MatchesMask('보고서.pas', '*.pas') and not MatchesMask('a.txt', '*.pas'));
end;

procedure TestEncodings;
var
  Encoded: string;
begin
  Encoded := UTF8ToCP949('한글');
  Check('CP949', (Length(Encoded) = 4) and (Encoded[1] = #$C7) and (Encoded[2] = #$D1));
  Check('CP949 and back', CP949ToUTF8(Encoded) = '한글');
end;

procedure TestFiles(const Dir: string);
var
  Files, Lines: TStringList;
  Name: string;
begin
  Name := AppendPathDelim(Dir) + '한글 폴더';
  Check('ForceDirectoriesUTF8', ForceDirectoriesUTF8(Name) and DirectoryExistsUTF8(Name));
  Lines := TStringList.Create;
  try
    Lines.Text := '아띠';
    Lines.SaveToFile(AppendPathDelim(Name) + 'a.txt');
  finally
    Lines.Free;
  end;
  Files := FindAllFiles(Dir, '*.txt');
  try
    Check('FindAllFiles', (Files.Count = 1) and (ExtractFileNameOnly(Files[0]) = 'a'));
  finally
    Files.Free;
  end;
  Check('CreateRelativePath', CreateRelativePath('/a/b/c.txt', '/a') = 'b/c.txt');
  Check('DeleteDirectory', DeleteDirectory(Name, False) and not DirectoryExistsUTF8(Name));
end;

procedure TestXml;
var
  Doc: TXMLDocument;
  Root: TDOMElement;
  Stream: TMemoryStream;
begin
  Stream := TMemoryStream.Create;
  try
    Doc := TXMLDocument.Create;
    try
      Root := Doc.CreateElement('root');
      Doc.AppendChild(Root);
      Root.SetAttribute('name', '아띠 & <스튜디오>');
      WriteXMLFile(Doc, Stream);
    finally
      Doc.Free;
    end;
    Stream.Position := 0;
    ReadXMLFile(Doc, Stream);
    try
      Check('XML and back', Doc.DocumentElement.GetAttribute('name') = '아띠 & <스튜디오>');
    finally
      Doc.Free;
    end;
  finally
    Stream.Free;
  end;
end;

procedure TestTree;
var
  Tree: TStringToStringTree;
begin
  Tree := TStringToStringTree.Create(True);
  try
    Tree['둘'] := '2';
    Tree['하나'] := '1';
    Check('TStringToStringTree', (Tree['하나'] = '1') and (Tree.Count = 2));
  finally
    Tree.Free;
  end;
end;

procedure TestProcess;
var
  Process: TProcessUTF8;
  Lines: TStringList;
begin
  Process := TProcessUTF8.Create(nil);
  Lines := TStringList.Create;
  try
    Process.Executable := '/bin/echo';
    Process.Parameters.Add('한글');
    Process.Options := [poUsePipes, poWaitOnExit];
    Process.Execute;
    Lines.LoadFromStream(Process.Output);
    Check('TProcessUTF8', Lines[0] = '한글');
  finally
    Lines.Free;
    Process.Free;
  end;
end;

procedure TestImage;
var
  Description: TRawImageDescription;
begin
  Description.Init_BPP32_B8G8R8A8_BIO_TTB(10, 5);
  Check('GraphType', (Description.Width = 10) and (Description.BytesPerLine = 40));
end;

var
  Dir: string;
begin
  Dir := GetTempFileName(GetTempDir, 'laz');
  DeleteFile(Dir);
  CreateDir(Dir);
  try
    TestText;
    TestEncodings;
    TestFiles(Dir);
    TestXml;
    TestTree;
    TestProcess;
    TestImage;
  finally
    RemoveDir(Dir);
  end;
  if Failures > 0 then
  begin
    WriteLn(Failures, ' failed');
    Halt(1);
  end;
  WriteLn('All tests passed');
end.
