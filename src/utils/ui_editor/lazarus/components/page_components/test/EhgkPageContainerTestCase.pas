unit EhgkPageContainerTestCase;

{$mode objfpc}{$H+}

{$inline on}
{$warn 6058 off}


interface

uses
  Classes, SysUtils, fpcunit, testregistry, EhgkPage, EhgkPageContainer,
  EhgkPageList;

type
  HandlerException = class(Exception);

  { TEhgkPageContainerTestCase }

  TEhgkPageContainerTestCase = class(TTestCase)
  const Value = 100;
  private
    FBeforeAddPageHandlerCalled: Boolean;
    FBeforeAddSender: TObject;
    FPageCountAtBeforeAddEvent: UInt8;
    FAddedPageRef: TEhgkPage;

    FAfterAddPageHandlerCalled: Boolean;
    FAfterAddSender: TObject;
    FPageCountAtAddEvent: UInt8;

    FAfterDeletePageHandlerCalled: Boolean;
    FAfterDeleteSender: TObject;
    FDeletedPageRef: TEhgkPage;
    FPageCountAtDeleteEvent: UInt8;
    FDeletedPage: TEhgkPage;

    FBeforeDeletePageHandlerCalled: Boolean;
    FBeforeDeleteSender: TObject;
    FBeforeDeletePageIndex: Cardinal;
    FPageCountAtBeforeDeleteEvent: UInt8;

    procedure BeforeAddPageHandler(Sender: TObject; Page: TEhgkPage);
    procedure BeforeAddPageRaiseHandler(Sender: TObject; Page: TEhgkPage);
    procedure BeforeAddPageChangeHandler(Sender: TObject; Page: TEhgkPage);
    procedure AfterAddPageHandler(Sender: TObject);
    procedure AfterAddPageRaiseHandler(Sender: TObject);
    procedure AfterDeletePageHandler(Sender: TObject; Page: TEhgkPage);
    procedure AfterDeletePageRaiseHandler(Sender: TObject; Page: TEhgkPage);

    procedure BeforeDeletePageHandler(Sender: TObject; PageIndex: Cardinal);
    procedure BeforeDeletePageRaiseHandler(Sender: TObject; PageIndex: Cardinal);
  protected
    PageContainer: TEhgkPageContainer;
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestCreate;
    procedure TestDestroyFreesOwnedPages;

    procedure TestGetIndex;
    procedure TestGetIndexOutOfBounds;

    procedure TestAdd;
    procedure TestAddToFull;
    procedure TestAfterAddEvent;

    procedure TestDeleteFirst;
    procedure TestDeleteLast;
    procedure TestDeleteExisting;
    procedure TestDeleteIndexOutOfBounds;
    procedure TestDeleteSingle;

    procedure TestAfterAddPageNotAssigned;
    procedure TestAfterDeletePageNotAssigned;
    procedure TestAfterAddRaiseException;
    procedure TestAfterDeleteRaiseException;

    procedure TestBeforeAddPageNotAssigned;
    procedure TestBeforeAddPageOnFull;
    procedure TestBeforeAddPageRaiseException;
    procedure TestBeforeAddPage;

    procedure TestBeforeDeletePageNotAssigned;
    procedure TestBeforeDeletePage;
    procedure TestBeforeDeletePageRaiseException;
    procedure TestBeforeDeletePageFirst;
    procedure TestBeforeDeletePageLast;

    procedure TestClear;
    procedure TestClearWithMultiplePages;
    procedure TestClearFreesAllPages;
    procedure TestClearResetsPageValues;
    procedure TestClearPreservesContainerName;

    procedure TestLoadSinglePage;
    procedure TestLoadMultiplePages;
    procedure TestLoadEmptyList;
    procedure TestLoadToFull;
    procedure TestLoadFreesExistingPages;
    procedure TestLoadDoesNotFireAddEvents;
    procedure TestLoadDoesNotFireDeleteEvents;
    procedure TestLoadPreservesContainerName;
    procedure TestLoadOriginalPagesUnchanged;
  end;

implementation

uses
  Dialogs;

type
  TPageDestructionObserver = class(TComponent)
  public
    DestroyedPageCount: Integer;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  end;

procedure TPageDestructionObserver.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if Operation = opRemove then
    Inc(DestroyedPageCount);
end;

procedure TEhgkPageContainerTestCase.TestCreate;
var
  Container: TEhgkPageContainer;
  Page: TEhgkPage;
begin
  Container := TEhgkPageContainer.Create(Nil);
  try
    AssertNotNull('EhgkPageContainer should be not nil after creation', Container);
    AssertEquals('EhgkPageContainer count must be 1 after creation', 1, Container.PageCount);
    Page := Container.Page[0];
    AssertNotNull('EhgkPageContainer first page must not be null after creation', Page);
    AssertEquals('Initial page LEDs should all be off', 0, Page.Value);
  finally
    FreeAndNil(Container);
  end;
end;

procedure TEhgkPageContainerTestCase.TestDestroyFreesOwnedPages;
var
  Container: TEhgkPageContainer;
  Observer: TPageDestructionObserver;
  Index: Integer;
begin
  Container := TEhgkPageContainer.Create(Nil);
  Observer := TPageDestructionObserver.Create(Nil);
  try
    Container.AddPage;
    for Index := 0 to Container.PageCount - 1 do
      Container.Page[Index].FreeNotification(Observer);

    FreeAndNil(Container);

    AssertEquals('Container should free every owned page', 2,
      Observer.DestroyedPageCount);
  finally
    if Assigned(Container) then
       Container.Free;

    Observer.Free;
  end;
end;

procedure TEhgkPageContainerTestCase.TestGetIndex;
var
  Page: TEhgkPage;
begin
  Page := PageContainer.Page[0];
  AssertNotNull('Page[0] must not be Nil', Page);
end;

procedure TEhgkPageContainerTestCase.TestGetIndexOutOfBounds;
begin
  try
    PageContainer.Page[1];
    Fail('Index out of bounds exception must be raised');
  except
    on E: TContainerIndexOutOfBoundsError do
    begin
      AssertEquals(
        'Incorrect exception message',
        'Index (1) is out of bounds for container [Name: "EhgkPageContainer1", Class: "TEhgkPageContainer"]',
        E.Message
      );
    end
    else Fail('fgl.EListError must be raised');
  end;
end;

procedure TEhgkPageContainerTestCase.TestAdd;
var
  Index: Integer;
begin
  Index := PageContainer.AddPage;
  AssertEquals('Second added page must have index 1', 1, Index);

  PageContainer.Page[0].Value := 0;
  PageContainer.Page[1].Value := 1;

  AssertEquals('Page[0] should be equals to 0', 0, PageContainer.Page[0].Value);
  AssertEquals('Page[1] should be equals to 1', 1, PageContainer.Page[1].Value);
end;

procedure TEhgkPageContainerTestCase.TestAddToFull;
begin
  while PageContainer.PageCount < TEhgkPageContainer.MaxPageCount do
  begin
    PageContainer.AddPage;
  end;

  FAfterAddPageHandlerCalled := False;

  AssertEquals('Page container must be filled', TEhgkPageContainer.MaxPageCount, PageContainer.PageCount);

  try
     PageContainer.AddPage;
     Fail('TContainerFullError must be raised');
  except
    on E: TContainerFullError do
    begin
      AssertEquals(
        'Wrong error message',
        'Container [Name: "EhgkPageContainer1", Class: "TEhgkPageContainer"] is full',
        E.Message
      );
      AssertFalse('After page add event should not be called', FAfterAddPageHandlerCalled);
    end
    else
    begin
      Fail('TContainerFullError must be raised');
    end;
  end;
end;

procedure TEhgkPageContainerTestCase.TestAfterAddEvent;
begin
  AssertFalse('AfterPageAddEvent should not be called', FAfterAddPageHandlerCalled);

  PageContainer.AddPage;
  AssertTrue('AfterPageAddEvent should be called', FAfterAddPageHandlerCalled);
  AssertSame('Sender should be the page container', PageContainer, FAfterAddSender);
  AssertEquals('Event should run after the new page is added', 2,
    FPageCountAtAddEvent);
end;

procedure TEhgkPageContainerTestCase.TestDeleteFirst;
const
  Page1Value: TEhgkPageValue = 5;
  Page0Value: TEhgkPageValue = 10;
var
  Page: TEhgkPage;
  Index: Integer;
begin
  PageContainer.Page[0].Value := Page0Value;

  Index := PageContainer.AddPage;
  AssertEquals('PageContainer must have 2 pages', 2, PageContainer.PageCount);
  Page := PageContainer.Page[Index];
  Page.Value := Page1Value;

  AssertFalse('After delete page event should not be called', FAfterDeletePageHandlerCalled);
  PageContainer.DeletePage(0);
  AssertEquals('PageContainer must have 1 page', 1, PageContainer.PageCount);
  AssertTrue('After delete page event should be called', FAfterDeletePageHandlerCalled);
  AssertEquals('Removed page invalid', Page0Value, FDeletedPage.Value);
  AssertEquals(
    Format('Page value must be %d', [Page1Value]),
    Page1Value,
    PageContainer.Page[0].Value
  );
end;

procedure TEhgkPageContainerTestCase.TestDeleteLast;
const
  Page0Value: TEhgkPageValue = 3;
  DeletedPageValue: TEhgkPageValue = 7;
var
  Index: Integer;
  Page0: TEhgkPage;
begin
  Page0 := PageContainer.Page[0];
  Page0.Value := Page0Value;

  Index := PageContainer.AddPage;
  AssertEquals('PageContainer must have 2 pages', 2, PageContainer.PageCount);
  PageContainer.Page[Index].Value := DeletedPageValue;

  PageContainer.DeletePage(Index);
  AssertEquals('PageContainer must have 1 page', 1, PageContainer.PageCount);
  AssertEquals('Page[0] valued should not be changed', Page0.Value, PageContainer.Page[0].Value);

  AssertTrue('After delete page event should be called', FAfterDeletePageHandlerCalled);
  AssertEquals('Delete page invalid value', DeletedPageValue, FDeletedPage.Value);
end;

procedure TEhgkPageContainerTestCase.TestDeleteExisting;
var
  Index: Integer;
  DeletedPage: TEhgkPage;
begin
  PageContainer.AddPage;
  PageContainer.AddPage;
  for Index := 0 to PageContainer.PageCount-1 do
  begin
    PageContainer.Page[Index].Value := Index;
  end;
  AssertEquals('PageContainer must have 3 pages', 3, PageContainer.PageCount);
  DeletedPage := PageContainer.Page[1];

  AssertFalse('After delete page event should not be called', FAfterDeletePageHandlerCalled);

  PageContainer.DeletePage(1); // Delete not first and not last page
  AssertEquals('PageContainer must have 2 pages', 2, PageContainer.PageCount);

  AssertEquals('Page[0] value must be equals to 0', 0, PageContainer.Page[0].Value);
  AssertEquals('Page[1] value must be equals to 2', 2, PageContainer.Page[1].Value);

  AssertEquals('Deleted page value invalid', 1, FDeletedPage.Value);
  AssertSame('Delete event should receive the removed page', DeletedPage,
    FDeletedPageRef);
  AssertSame('Delete event sender should be the page container', PageContainer,
    FAfterDeleteSender);
  AssertEquals('Delete event should run after removal', 2,
    FPageCountAtDeleteEvent);
end;

procedure TEhgkPageContainerTestCase.TestDeleteIndexOutOfBounds;
var
  ExistingPage: TEhgkPage;
begin
  PageContainer.AddPage;
  PageContainer.Page[0].Value := 3;
  PageContainer.Page[1].Value := 7;
  ExistingPage := PageContainer.Page[0];

  try
     PageContainer.DeletePage(10);
     Fail('TContainerIndexOutOfBounds should be raised');
  except
    on E: TContainerIndexOutOfBoundsError do
    begin
      AssertEquals(
        'Wrong error message',
        'Index (10) is out of bounds for container [Name: "EhgkPageContainer1", Class: "TEhgkPageContainer"]',
        E.Message
      );

      AssertFalse('After delete page event should not be called', FAfterDeletePageHandlerCalled);
      AssertEquals('Failed deletion must preserve the page count', 2,
        PageContainer.PageCount);
      AssertSame('Failed deletion must preserve existing pages', ExistingPage,
        PageContainer.Page[0]);
      AssertEquals('Failed deletion must preserve page values', 7,
        PageContainer.Page[1].Value);
    end;
    on E: Exception do
      Fail(Format('TContainerIndexOutOfBounds should be raised but %s raised', [E.QualifiedClassName]));
  end;
end;

procedure TEhgkPageContainerTestCase.TestDeleteSingle;
var
  ExistingPage: TEhgkPage;
begin
  ExistingPage := PageContainer.Page[0];
  ExistingPage.Value := 42;

  try
    PageContainer.DeletePage(0);
    Fail('TEmptyContainerError should be raised');
  except
    on E: TContainerEmptyError do
    begin
      AssertEquals(
        'Wrong error message',
        'Container [Name: "EhgkPageContainer1", Class: "TEhgkPageContainer"] can not be empty',
        E.Message
      );

      AssertFalse('After delete page event should not be called', FAfterDeletePageHandlerCalled);
      AssertEquals('Failed deletion must preserve the only page', 1,
        PageContainer.PageCount);
      AssertSame('Failed deletion must retain the same page', ExistingPage,
        PageContainer.Page[0]);
      AssertEquals('Failed deletion must preserve the page value', 42,
        PageContainer.Page[0].Value);
    end else Fail('TEmptyContainerError should be raised');
  end;
end;

procedure TEhgkPageContainerTestCase.TestAfterAddPageNotAssigned;
begin
  PageContainer.AfterPageAdd := Nil;

  PageContainer.AddPage;
  AssertFalse('After page add event should not be called', FAfterAddPageHandlerCalled);
end;

procedure TEhgkPageContainerTestCase.TestAfterDeletePageNotAssigned;
begin
  PageContainer.AddPage;
  PageContainer.AfterPageDelete := Nil;

  PageContainer.DeletePage(0);
  AssertFalse('After delete page event should not be called', FAfterDeletePageHandlerCalled);
end;

procedure TEhgkPageContainerTestCase.TestAfterAddRaiseException;
begin
  PageContainer.AfterPageAdd := @AfterAddPageRaiseHandler;

  try
    PageContainer.AddPage;
    Fail('Handler exception should be raised');
  except
    on HandlerException do
    begin
      AssertFalse(FAfterAddPageHandlerCalled);
      AssertEquals('Exception on after add page event should not delete page', 2, PageContainer.PageCount);
    end;
    on Exception do
    begin
      Fail('Handler exception should be raised');
    end;
  end;
end;

procedure TEhgkPageContainerTestCase.TestAfterDeleteRaiseException;
begin
  PageContainer.AfterPageDelete := @AfterDeletePageRaiseHandler;
  PageContainer.AddPage;

  try
    PageContainer.DeletePage(1);
    Fail('Handler exception should be raised');
  except
    on HandlerException do
    begin
      AssertEquals('Page should be delete', 1, PageContainer.PageCount);
    end;
    on Exception do
    begin
      Fail('Handler exception should be raised');
    end;
  end;
end;

procedure TEhgkPageContainerTestCase.TestBeforeAddPageNotAssigned;
begin
  PageContainer.BeforeAddPage := Nil;

  PageContainer.AddPage;
  AssertFalse('Before add page event should not be called', FBeforeAddPageHandlerCalled);
  AssertNull('Before add page event should not be called', FBeforeAddSender);
  AssertEquals('Before add page event should not be called', 0, FPageCountAtBeforeAddEvent);
  AssertNull('Before add page event should not be called', FAddedPageRef);
end;

procedure TEhgkPageContainerTestCase.TestBeforeAddPageOnFull;
begin
  PageContainer.BeforeAddPage := Nil;
  while PageContainer.PageCount < TEhgkPageContainer.MaxPageCount do
  begin
    PageContainer.AddPage;
  end;

  PageContainer.BeforeAddPage := @BeforeAddPageHandler;
  try
     PageContainer.AddPage;
     Fail('TContainerFullError should be raised');
  except
    on E: TContainerFullError do
    begin
      AssertFalse('Before add event should not be called', FBeforeAddPageHandlerCalled);
      AssertNull('Before add event should not be called', FBeforeAddSender);
      AssertNull('Before add event should not be called', FAddedPageRef);
      AssertEquals('Before add event should not be called', 0, FPageCountAtBeforeAddEvent);
    end;
    on E: Exception do
       Fail('Another Exception raised');
  end;
end;

procedure TEhgkPageContainerTestCase.TestBeforeAddPageRaiseException;
var
  PageCount: Cardinal;
begin
  PageContainer.BeforeAddPage := @BeforeAddPageRaiseHandler;
  PageCount := PageContainer.PageCount;

  try
     PageContainer.AddPage;
     Fail('Handler should raise exception');
  except
    on E: HandlerException do
    begin
       AssertEquals('Page should not be added', PageCount, PageContainer.PageCount);
    end;
    on E: Exception do
       Fail('Not HandlerException raised');
  end;
end;

procedure TEhgkPageContainerTestCase.TestBeforeAddPage;
begin
  PageContainer.BeforeAddPage := @BeforeAddPageChangeHandler;
  PageContainer.AddPage;

  AssertEquals('Page count is 2', 2, PageContainer.PageCount);
  AssertTrue('Befofe add page event handler should be called', FBeforeAddPageHandlerCalled);
  AssertEquals('Page changes inside handler is ok', Value, PageContainer.Page[1].Value);
end;

procedure TEhgkPageContainerTestCase.TestBeforeDeletePageNotAssigned;
var
  Index: Cardinal;
begin
  PageContainer.BeforePageDelete := Nil;
  PageContainer.AddPage;
  Index := PageContainer.AddPage;

  PageContainer.DeletePage(Index);
  AssertFalse('Before delete page event should not be called',
    FBeforeDeletePageHandlerCalled);
  AssertEquals('Page count should be 2', 2, PageContainer.PageCount);
end;

procedure TEhgkPageContainerTestCase.TestBeforeDeletePage;
var
  Index: Cardinal;
  PageValue: TEhgkPageValue;
begin
  PageContainer.AddPage;
  PageContainer.AddPage;
  PageContainer.Page[1].Value := 42;
  PageContainer.Page[2].Value := 99;
  Index := 2;
  PageValue := PageContainer.Page[Index].Value;

  FBeforeDeletePageHandlerCalled := False;
  PageContainer.DeletePage(Index);

  AssertTrue('Before delete page handler should be called',
    FBeforeDeletePageHandlerCalled);
  AssertSame('Sender should be the page container', PageContainer,
    FBeforeDeleteSender);
  AssertEquals('PageIndex should be 2', 2, FBeforeDeletePageIndex);
  AssertEquals('PageCount at event should be 3 (page not extracted yet)', 3,
    FPageCountAtBeforeDeleteEvent);
  AssertEquals('PageCount after delete should be 2', 2, PageContainer.PageCount);
  AssertEquals('Remaining page[1] value should be preserved', 42,
    PageContainer.Page[1].Value);
  AssertEquals('Deleted page value should be preserved for the callback', PageValue,
    FDeletedPage.Value);
end;

procedure TEhgkPageContainerTestCase.TestBeforeDeletePageRaiseException;
var
  PageCount: Cardinal;
begin
  PageContainer.AddPage;
  PageContainer.AddPage;
  PageContainer.BeforePageDelete := @BeforeDeletePageRaiseHandler;
  PageCount := PageContainer.PageCount;

  try
    PageContainer.DeletePage(1);
    Fail('Handler should raise exception');
  except
    on E: HandlerException do
    begin
      AssertEquals('Page should not be deleted', PageCount,
        PageContainer.PageCount);
      AssertFalse('Before delete handler should not be marked as called',
        FBeforeDeletePageHandlerCalled);
    end;
    on E: Exception do
      Fail('Not HandlerException raised');
  end;
end;

procedure TEhgkPageContainerTestCase.TestBeforeDeletePageFirst;
begin
  PageContainer.AddPage;
  PageContainer.AddPage;
  PageContainer.Page[1].Value := 10;
  PageContainer.Page[2].Value := 20;

  FBeforeDeletePageHandlerCalled := False;
  PageContainer.DeletePage(0);

  AssertTrue('Before delete page handler should be called',
    FBeforeDeletePageHandlerCalled);
  AssertEquals('PageIndex for first page should be 0', 0,
    FBeforeDeletePageIndex);
  AssertEquals('PageCount after delete should be 2', 2,
    PageContainer.PageCount);
  AssertEquals('Remaining page[0] value should be 10', 10,
    PageContainer.Page[0].Value);
  AssertEquals('Remaining page[1] value should be 20', 20,
    PageContainer.Page[1].Value);
end;

procedure TEhgkPageContainerTestCase.TestBeforeDeletePageLast;
var
  Index: Cardinal;
begin
  Index := PageContainer.AddPage;
  PageContainer.Page[Index].Value := 77;

  FBeforeDeletePageHandlerCalled := False;
  PageContainer.DeletePage(Index);

  AssertTrue('Before delete page handler should be called',
    FBeforeDeletePageHandlerCalled);
  AssertEquals('PageIndex for last page should be 1', 1,
    FBeforeDeletePageIndex);
  AssertEquals('PageCount after delete should be 1', 1,
    PageContainer.PageCount);
end;

procedure TEhgkPageContainerTestCase.TestClear;
var
  OriginalPage: TEhgkPage;
begin
  OriginalPage := PageContainer.Page[0];

  PageContainer.Clear;

  AssertEquals('Page count after clear must be MinPages (1)',
    TEhgkPageContainer.MinPages, PageContainer.PageCount);
  AssertNotNull('Page[0] after clear must not be Nil', PageContainer.Page[0]);
  AssertEquals('Page[0] value after clear must be 0 (all LEDs off)',
    0, PageContainer.Page[0].Value);
end;

procedure TEhgkPageContainerTestCase.TestClearWithMultiplePages;
begin
  PageContainer.AddPage;
  PageContainer.AddPage;
  PageContainer.AddPage;
  AssertEquals('Container must have 4 pages before clear', 4,
    PageContainer.PageCount);

  PageContainer.Page[0].Value := 10;
  PageContainer.Page[1].Value := 20;
  PageContainer.Page[2].Value := 30;
  PageContainer.Page[3].Value := 40;

  PageContainer.Clear;

  AssertEquals('Page count after clear must be 1', 1,
    PageContainer.PageCount);
  AssertEquals('Page[0] value after clear must be 0', 0,
    PageContainer.Page[0].Value);
end;

procedure TEhgkPageContainerTestCase.TestClearFreesAllPages;
var
  Observer: TPageDestructionObserver;
  Index: Integer;
  FreedPageCount: Integer;
begin
  Observer := TPageDestructionObserver.Create(Nil);
  try
    PageContainer.AddPage;
    PageContainer.AddPage;
    AssertEquals('Container must have 3 pages before clear', 3,
      PageContainer.PageCount);

    for Index := 0 to PageContainer.PageCount - 1 do
      PageContainer.Page[Index].FreeNotification(Observer);

    FreedPageCount := Observer.DestroyedPageCount;

    PageContainer.Clear;

    AssertEquals('Clear must free all existing pages',
      FreedPageCount + 3, Observer.DestroyedPageCount);
  finally
    Observer.Free;
  end;
end;

procedure TEhgkPageContainerTestCase.TestClearResetsPageValues;
begin
  PageContainer.AddPage;
  PageContainer.AddPage;
  PageContainer.Page[0].Value := 100;
  PageContainer.Page[1].Value := 200;
  PageContainer.Page[2].Value := 300;

  PageContainer.Clear;

  AssertEquals('Page[0] value after clear must be 0 (all LEDs off)',
    0, PageContainer.Page[0].Value);

  PageContainer.AddPage;
  AssertEquals('New page after clear must have value 0',
    0, PageContainer.Page[1].Value);
end;

procedure TEhgkPageContainerTestCase.TestClearPreservesContainerName;
begin
  PageContainer.AddPage;
  PageContainer.AddPage;

  PageContainer.Clear;

  AssertEquals('Container name must be preserved after clear',
    'EhgkPageContainer1', PageContainer.Name);
  AssertEquals('Container class must be TEhgkPageContainer',
    'TEhgkPageContainer', PageContainer.ClassName);
end;

procedure TEhgkPageContainerTestCase.TestLoadSinglePage;
var
  Source: TEhgkPageList;
  SourcePage: TEhgkPage;
begin
  Source := TEhgkPageList.Create(False);
  try
    Source.Add(TEhgkPage.Create(Nil));
    SourcePage := Source[0];
    SourcePage.Value := 42;

    FAfterAddPageHandlerCalled := False;
    FBeforeDeletePageHandlerCalled := False;
    PageContainer.Load(Source);

    AssertEquals('Page count after load must be 1', 1, PageContainer.PageCount);
    AssertEquals('Page[0] value must be 42', 42, PageContainer.Page[0].Value);
    AssertFalse('AfterAddPage event must not be fired',
      FAfterAddPageHandlerCalled);
    AssertFalse('BeforePageDelete event must not be fired',
      FBeforeDeletePageHandlerCalled);
  finally
    Source[0].Free;
    Source.Free;
  end;
end;

procedure TEhgkPageContainerTestCase.TestLoadMultiplePages;
var
  Source: TEhgkPageList;
  i: Integer;
begin
  Source := TEhgkPageList.Create(False);
  try
    for i := 0 to 4 do
    begin
      Source.Add(TEhgkPage.Create(Nil));
      Source[i].Value := i * 10;
    end;

    PageContainer.AddPage;
    PageContainer.AddPage;
    PageContainer.Page[0].Value := 999;

    PageContainer.Load(Source);

    AssertEquals('Page count after load must be 5', 5, PageContainer.PageCount);
    for i := 0 to 4 do
      AssertEquals(Format('Page[%d] value must be %d', [i, i * 10]), i * 10,
        PageContainer.Page[i].Value);
  finally
    for i := 0 to Source.Count - 1 do
      Source[i].Free;
    Source.Free;
  end;
end;

procedure TEhgkPageContainerTestCase.TestLoadEmptyList;
var
  Source: TEhgkPageList;
begin
  Source := TEhgkPageList.Create(False);
  try
    PageContainer.AddPage;
    PageContainer.AddPage;
    PageContainer.Page[0].Value := 100;

    PageContainer.Load(Source);

    AssertEquals('Page count after loading empty list must be 1', 1,
      PageContainer.PageCount);
    AssertEquals('Page[0] value must be 0 (all LEDs off)', 0,
      PageContainer.Page[0].Value);
  finally
    Source.Free;
  end;
end;

procedure TEhgkPageContainerTestCase.TestLoadToFull;
var
  Source: TEhgkPageList;
  i: Integer;
begin
  Source := TEhgkPageList.Create(False);
  try
    for i := 0 to TEhgkPageContainer.MaxPageCount - 1 do
      Source.Add(TEhgkPage.Create(Nil));

    PageContainer.Load(Source);

    AssertEquals('Page count must equal MaxPageCount',
      TEhgkPageContainer.MaxPageCount, PageContainer.PageCount);

    Source.Add(TEhgkPage.Create(Nil));
    try
      PageContainer.Load(Source);
      Fail('TContainerFullError must be raised');
    except
      on E: TContainerFullError do
        AssertEquals('Wrong error message',
          'Page list is too large to load', E.Message);
      on E: Exception do
        Fail(Format('TContainerFullError must be raised but %s raised',
          [E.QualifiedClassName]));
    end;
  finally
    for i := 0 to Source.Count - 1 do
      Source[i].Free;
    Source.Free;
  end;
end;

procedure TEhgkPageContainerTestCase.TestLoadFreesExistingPages;
var
  Observer: TPageDestructionObserver;
  Source: TEhgkPageList;
  FreedCount: Integer;
  i: Integer;
begin
  Observer := TPageDestructionObserver.Create(Nil);
  Source := TEhgkPageList.Create(False);
  try
    PageContainer.AddPage;

    for i := 0 to PageContainer.PageCount - 1 do
      PageContainer.Page[i].FreeNotification(Observer);

    FreedCount := Observer.DestroyedPageCount;

    Source.Add(TEhgkPage.Create(Nil));
    Source[0].Value := 7;

    PageContainer.Load(Source);

    AssertEquals('Two existing pages must be freed',
      FreedCount + 2, Observer.DestroyedPageCount);
  finally
    Source[0].Free;
    Source.Free;
    Observer.Free;
  end;
end;

procedure TEhgkPageContainerTestCase.TestLoadDoesNotFireAddEvents;
var
  Source: TEhgkPageList;
begin
  Source := TEhgkPageList.Create(False);
  try
    Source.Add(TEhgkPage.Create(Nil));
    Source[0].Value := 1;

    FAfterAddPageHandlerCalled := False;

    PageContainer.Load(Source);

    AssertFalse('AfterAddPage event must not be fired',
      FAfterAddPageHandlerCalled);
  finally
    Source[0].Free;
    Source.Free;
  end;
end;

procedure TEhgkPageContainerTestCase.TestLoadDoesNotFireDeleteEvents;
var
  Source: TEhgkPageList;
begin
  PageContainer.AddPage;

  FAfterDeletePageHandlerCalled := False;
  FBeforeDeletePageHandlerCalled := False;

  Source := TEhgkPageList.Create(False);
  try
    Source.Add(TEhgkPage.Create(Nil));
    Source[0].Value := 5;

    PageContainer.Load(Source);

    AssertFalse('BeforePageDelete event must not be fired',
      FBeforeDeletePageHandlerCalled);
    AssertFalse('AfterPageDelete event must not be fired',
      FAfterDeletePageHandlerCalled);
  finally
    Source[0].Free;
    Source.Free;
  end;
end;

procedure TEhgkPageContainerTestCase.TestLoadPreservesContainerName;
var
  Source: TEhgkPageList;
begin
  Source := TEhgkPageList.Create(False);
  try
    Source.Add(TEhgkPage.Create(Nil));
    Source[0].Value := 1;

    PageContainer.Load(Source);

    AssertEquals('Container name must be preserved after load',
      'EhgkPageContainer1', PageContainer.Name);
    AssertEquals('Container class must be TEhgkPageContainer',
      'TEhgkPageContainer', PageContainer.ClassName);
  finally
    Source[0].Free;
    Source.Free;
  end;
end;

procedure TEhgkPageContainerTestCase.TestLoadOriginalPagesUnchanged;
var
  Source: TEhgkPageList;
  OriginalSourceValue: TEhgkPageValue;
  SourcePage: TEhgkPage;
begin
  Source := TEhgkPageList.Create(False);
  try
    Source.Add(TEhgkPage.Create(Nil));
    SourcePage := Source[0];
    OriginalSourceValue := 42;
    SourcePage.Value := OriginalSourceValue;

    PageContainer.Load(Source);

    AssertEquals('Source page value must not be modified by load',
      OriginalSourceValue, SourcePage.Value);
    AssertEquals('Container page value must match source',
      OriginalSourceValue, PageContainer.Page[0].Value);
    AssertNotSame('Container page must be a new instance', SourcePage,
      PageContainer.Page[0]);
  finally
    Source[0].Free;
    Source.Free;
  end;
end;

procedure TEhgkPageContainerTestCase.BeforeAddPageHandler(Sender: TObject;
  Page: TEhgkPage);
begin
  FBeforeAddPageHandlerCalled := True;
  FBeforeAddSender := Sender;
  FPageCountAtBeforeAddEvent := PageContainer.PageCount;
  FAddedPageRef := Page;
end;

procedure TEhgkPageContainerTestCase.BeforeAddPageRaiseHandler(Sender: TObject;
  Page: TEhgkPage);
begin
  AssertNotNull('Page should be not null', Page);
  raise HandlerException.Create('Before add page event handler raise exception');
end;

procedure TEhgkPageContainerTestCase.BeforeAddPageChangeHandler(
  Sender: TObject; Page: TEhgkPage);
begin
  Page.Value := Value;
  FBeforeAddPageHandlerCalled := True;
end;

procedure TEhgkPageContainerTestCase.AfterAddPageHandler(Sender: TObject);
begin
  FAfterAddPageHandlerCalled := True;
  FAfterAddSender := Sender;
  FPageCountAtAddEvent := PageContainer.PageCount;
end;

procedure TEhgkPageContainerTestCase.AfterAddPageRaiseHandler(Sender: TObject);
begin
  raise HandlerException.Create('AfterAddPageRaiseHandler');
end;

procedure TEhgkPageContainerTestCase.AfterDeletePageHandler(Sender: TObject;
  Page: TEhgkPage);
begin
  FreeAndNil(FDeletedPage);
  FDeletedPage := TEhgkPage.Create(Nil);
  FDeletedPage.Value := Page.Value;
  FAfterDeletePageHandlerCalled := True;
  FAfterDeleteSender := Sender;
  FDeletedPageRef := Page;
  FPageCountAtDeleteEvent := PageContainer.PageCount;
end;

procedure TEhgkPageContainerTestCase.AfterDeletePageRaiseHandler(
  Sender: TObject; Page: TEhgkPage);
begin
  Page.Value := Value;
  raise HandlerException.Create('AfterDeletePageRaiseHandler');
end;

procedure TEhgkPageContainerTestCase.BeforeDeletePageHandler(
  Sender: TObject; PageIndex: Cardinal);
begin
  FBeforeDeletePageHandlerCalled := True;
  FBeforeDeleteSender := Sender;
  FBeforeDeletePageIndex := PageIndex;
  FPageCountAtBeforeDeleteEvent := PageContainer.PageCount;
end;

procedure TEhgkPageContainerTestCase.BeforeDeletePageRaiseHandler(
  Sender: TObject; PageIndex: Cardinal);
begin
  AssertTrue('PageIndex must be within valid range',
    PageIndex < PageContainer.PageCount);
  raise HandlerException.Create('Before delete page event handler raise exception');
end;

procedure TEhgkPageContainerTestCase.SetUp;
begin
  PageContainer := TEhgkPageContainer.Create(Nil);
  PageContainer.Name := 'EhgkPageContainer1';

  FBeforeAddPageHandlerCalled := False;
  FBeforeAddSender := Nil;
  FAddedPageRef := Nil;
  FPageCountAtBeforeAddEvent := 0;
  PageContainer.BeforeAddPage := @BeforeAddPageHandler;

  FAfterAddPageHandlerCalled := False;
  FAfterAddSender := Nil;
  FPageCountAtAddEvent := 0;
  PageContainer.AfterPageAdd := @AfterAddPageHandler;

  FAfterDeletePageHandlerCalled := False;
  FAfterDeleteSender := Nil;
  FDeletedPageRef := Nil;
  FPageCountAtDeleteEvent := 0;
  FDeletedPage := Nil;
  PageContainer.AfterPageDelete := @AfterDeletePageHandler;

  FBeforeDeletePageHandlerCalled := False;
  FBeforeDeleteSender := Nil;
  FBeforeDeletePageIndex := 0;
  FPageCountAtBeforeDeleteEvent := 0;
  PageContainer.BeforePageDelete := @BeforeDeletePageHandler;
end;

procedure TEhgkPageContainerTestCase.TearDown;
begin
  FreeAndNil(PageContainer);
  if Assigned(FDeletedPage) then
     FreeAndNil(FDeletedPage);
end;

initialization

  RegisterTest(TEhgkPageContainerTestCase);
end.
