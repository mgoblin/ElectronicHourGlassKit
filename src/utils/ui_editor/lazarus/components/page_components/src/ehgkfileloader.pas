unit EhgkFileLoader;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, LResources, nullable, pd_parser, EhgkPageContainer,
  EhgkPageList;

type
  { Parse pages definitions file error event type }
  TEhgkParseErrorEvent = procedure(Sender: TObject; const Msg: string) of object;
  {Nullable string type used for success pages defintion file load (no error messages) }
  TNullableString = specialize TNullable<String>;


  /// <summary>
  ///   Lazarus component for loading page definitions from an EHGK file.
  ///   Parses the specified file, validates its contents, and populates
  ///   the associated TEhgkPageContainer with the parsed pages.
  ///   Fires OnLoaded on success or OnError on any failure.
  /// </summary>
  TEhgkFileLoader = class(TComponent)
  private
    FFileName: String;                    { Path to the pages definition file }
    FPageContainer: TEhgkPageContainer;   { Target container for loaded pages }
    FLastError: TNullableString;          { Nullable string holding the last error message }
    FOnLoaded: TNotifyEvent;              { Event fired after successful load }
    FOnError: TEhgkParseErrorEvent;       { Event fired on parse or runtime errors }
    procedure SetFileName(const AValue: String);
    procedure SetPageContainer(AValue: TEhgkPageContainer);
  public
    /// <summary>
    ///   Creates an instance of TEhgkFileLoader owned by the specified component.
    /// </summary>
    constructor Create(AOwner: TComponent); override;
    /// <summary>
    ///   Executes the load operation: validates inputs, parses the pages definition
    ///   file, and populates PageContainer. Returns True on success, False on failure.
    ///   On success fires OnLoaded; on failure fires OnError and sets LastError.
    /// </summary>
    function Load: Boolean;

    /// <summary>
    ///   Contains the error message from the most recent Load call.
    ///   Empty (null) if the last load succeeded or no load has been attempted.
    /// </summary>
    property LastError: TNullableString read FLastError;
  published
    /// <summary>
    ///   Full or relative path to the EHGK pages definition file to load.
    ///   Setting a new value clears any previous LastError.
    /// </summary>
    property FileName: String read FFileName write SetFileName;
    /// <summary>
    ///   The TEhgkPageContainer that will be populated with pages parsed from FileName.
    /// </summary>
    property PageContainer: TEhgkPageContainer read FPageContainer write SetPageContainer;
    /// <summary>
    ///   Event handler called after a successful load operation.
    /// </summary>
    property OnLoaded: TNotifyEvent read FOnLoaded write FOnLoaded;
    /// <summary>
    ///   Event handler called when an error occurs during loading.
    ///   Provides the error message via the Msg parameter.
    /// </summary>
    property OnError: TEhgkParseErrorEvent read FOnError write FOnError;
  end;

procedure Register;

implementation

{ TEhgkFileLoader }

constructor TEhgkFileLoader.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
end;

procedure TEhgkFileLoader.SetFileName(const AValue: String);
begin
  if FFileName = AValue then Exit;
  FFileName := AValue;
  FLastError.Empty;
end;

procedure TEhgkFileLoader.SetPageContainer(AValue: TEhgkPageContainer);
begin
  if FPageContainer = AValue then Exit;
  FPageContainer := AValue;
end;

function TEhgkFileLoader.Load: Boolean;
var
  TempPages: TEhgkPageList;
begin
  Result := False;
  FLastError.Empty;

  if FFileName = '' then
  begin
    FLastError := 'FileName is not set';
    if Assigned(FOnError) then FOnError(Self, FLastError);
    Exit;
  end;

  if not FileExists(FFileName) then
  begin
    FLastError := Format('File not found: %s', [FFileName]);
    if Assigned(FOnError) then FOnError(Self, FLastError);
    Exit;
  end;

  if FPageContainer = nil then
  begin
    FLastError := 'PageContainer is not set';
    if Assigned(FOnError) then FOnError(Self, FLastError);
    Exit;
  end;

  TempPages := TEhgkPageList.Create;
  try
    try
      Result := ParsePages(FFileName, TempPages);
      if not Result then
      begin
        FLastError := 'Parse failed';
        if Assigned(FOnError) then FOnError(Self, FLastError);
        Exit;
      end;

      // Container is always cleared before filling
      FPageContainer.Load(TempPages);


      if Assigned(FOnLoaded) then FOnLoaded(Self);
    except
      on E: Exception do
      begin
        FLastError := E.Message;
        if Assigned(FOnError) then FOnError(Self, FLastError);
      end;
    end;
  finally
    TempPages.Free;
  end;
end;

procedure Register;
begin
  RegisterComponents('EHGK', [TEhgkFileLoader]);
end;

initialization
  {$I ehgksaveload.lrs}

end.
