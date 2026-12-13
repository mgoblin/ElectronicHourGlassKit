%{
unit pd_parser;

{$mode ObjFPC}
{$inline on}

{$push}
{$WARN 6058 off}

interface

uses SysUtils, EhgkPageList, EhgkPage;

type
  UnterminatedBlockCommentException = class(Exception)
  end; 
  InvalidLedException = class(Exception)
  end;

function ParsePages(const inputFileName: String; pages: TEhgkPageList): Boolean;

implementation

uses yacclib, lexlib;

var
  PagesList: TEhgkPageList;
  InvalidLedReason: string = '';       // shared with lexer via {$include}
  LineNo: Integer = 1;                 // current line number
  BlockCommentStartLine: Integer = 0;  // line where /* started

procedure yyerror(s: string);  // Called by yyparse on error
begin
  if IsConsole then
    WriteLn(Format('Error at line %d: %s', [LineNo, s]));
end;

// Debug logging — enabled only when compiled with -dDEBUG.
// Kept outside grammar actions because P Yacc does not understand
// {$IFDEF} directives inside { ... } action blocks.
procedure DebugLog(const msg: string);
begin
  {$IFDEF DEBUG}
  WriteLn(msg);
  {$ENDIF}
end;

function ParserYyWrap: Boolean;
begin
  Result := True;
end;

%}    

%start start

%token <Integer> LED EMPTY_PAGE

%type <UInt64> led
%type <UInt64> empty
%type <UInt64> leds
%type <UInt64> page_line

%%
start : pages { DebugLog('Done'); }
      ;

pages :   page_line             { 
                                  PagesList.Add(TEhgkPage.Create(Nil));
                                  PagesList[PagesList.Count - 1].Value := $1;
                                }
        | pages ',' page_line   {  
                                  PagesList.Add(TEhgkPage.Create(Nil));
                                  PagesList[PagesList.Count - 1].Value := $3;
                                }
      ;

page_line :   leds 
            | empty { 
                $$ := $1; 
                DebugLog(Format('Empty LEDs line: %d', [$$])); 
              }
          ;

leds  :   led   { 
                  $$ := $1;
                  DebugLog(Format('One LED line: %d', [$$])); 
                }
        | leds '|' led  
                { 
                  $$ := $1 or $3;
                  DebugLog(Format('Multi LEDs line: %d', [$$])); 
                }
      ;
      
led   : LED { if $1 >= 1 then
                $$ := UInt64(1) shl ($1 - 1)
              else
                $$ := 0;
            };

empty: EMPTY_PAGE { $$ := $1; DebugLog(Format('EMPTY_PAGE value: %d', [$$])); };

%%

{$include pd_lexer.pas}

function ParsePages(const inputFileName: String; pages: TEhgkPageList): Boolean;
var 
  i: Integer;
  ParserStage: string;
  PreviousYyWrap: yywrap_t;
begin
  Result := False;
  try
    ParserStage := 'reset parser state';
    InvalidLedReason := '';

    ParserStage := 'check input file';
    if not FileExists(inputFileName) then
    begin
      if IsConsole then
        WriteLn(Format('Error: file not found: %s', [inputFileName]));
      Exit;
    end;

    ParserStage := 'open input file';
    Assign(yyinput, inputFileName);
    Reset(yyinput);
    yyclear;
    LineNo := 1;
    BlockCommentStartLine := 0;
    InBlockComment := False;
    PreviousYyWrap := yywrap;
    yywrap := @ParserYyWrap;
    try
      PagesList := TEhgkPageList.Create();
      try
        ParserStage := 'parse input';
        if yyparse() = 0 then
        begin
          ParserStage := 'validate parsed input';
          if InvalidLedReason <> '' then
            raise InvalidLedException.Create(InvalidLedReason);

          if InBlockComment then
            raise UnterminatedBlockCommentException.Create(
              Format('Line %d: Unterminated block comment',
                [BlockCommentStartLine]));

          while PagesList.Count > 0 do
            pages.Add(PagesList.Extract(PagesList[0]));

          Result := True;
        end;
      finally
        FreeAndNil(PagesList);
      end;
    finally
      try
        CloseFile(yyinput);
      finally
        yywrap := PreviousYyWrap;
      end;
    end;
  except
    on E: EInOutError do
      raise EInOutError.CreateFmt(
        'ParsePages failed during "%s" for "%s": %s',
        [ParserStage, inputFileName, E.Message]);
  end;
end;

end.
