unit EhgkPageNavigatableContainerTestCase;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, EhgkPage, EhgkPageContainer,
  EhgkPageList;

type

  { TEhgkPageNavigatableContainerTestCase }

  TEhgkPageNavigatableContainerTestCase = class(TTestCase)
  private
    FPageIndexChangedHandlerCalled: Boolean;
    FAfterDeletePageHandlerCalled: Boolean;
    FDeletedPage: TEhgkPage;

    FBeforeDeletePageHandlerCalled: Boolean;
    FBeforeDeleteSender: TObject;
    FBeforeDeletePageIndex: Cardinal;
    FPageCountAtBeforeDeleteEvent: Cardinal;
    FCurrentPageIndexAtBeforeDeleteEvent: Cardinal;

    procedure OnPageIndexChangedHandler(Sender: TObject);
    procedure AfterDeletePageHandler(Sender: TObject; Page: TEhgkPage);
    procedure BeforeDeletePageHandler(Sender: TObject; PageIndex: Cardinal);
    procedure BeforeDeletePageRaiseHandler(Sender: TObject; PageIndex: Cardinal);
  protected
    PageContainer: TEhgkPageNavigatableContainer;
    procedure SetUp; override;
    procedure TearDown; override;

  published
    procedure TestCreate;

    procedure TestBeforeDeletePageNotAssigned;
    procedure TestBeforeDeletePage;
    procedure TestBeforeDeletePageRaiseException;

    procedure TestCurrentIndexAfterConstruction;
    procedure TestCurrentIndexAfterAdd;
    procedure TestCurrentIndexOnDeletePage;
    procedure TestCurrentIndexOutOfBounds;

    procedure TestFirstSinglePageNavigate;
    procedure TestFirstMultiplePagesNavigate;

    procedure TestCanFirstSinglePage;
    procedure TestCanFirstAlreadyOnFirst;
    procedure TestCanFirstNotOnFirst;

    procedure TestCanLastSinglePage;
    procedure TestCanLastAlreadyOnLast;
    procedure TestCanLastNotOnLast;

    procedure TestLastSinglePageNavigate;
    procedure TestLastMultiplePagesNavigate;

    procedure TestNextSinglePageNavigate;
    procedure TestNextMultiplePagesNavigate;
    procedure TestNextAlreadyOnLast;

    procedure TestPriorSinglePageNavigate;
    procedure TestPriorMultiplePagesNavigate;
    procedure TestPriorAlreadyOnFirst;

    procedure TestAfterDeleteFirstPage;
    procedure TestAfterDeleteLastPage;
    procedure TestAfterDeleteExistingPage;
    procedure TestAfterTryToDeleteIndexOutOfBounds;
    procedure TestAfterTryToDeleteSingle;

    procedure TestAfterDeletePageNotAssigned;

    procedure TestCurrentIndexAfterAddMultiple;
    procedure TestCurrentIndexOnDeleteFirstPage;
    procedure TestCurrentIndexOnDeleteLastPage;
    procedure TestCurrentIndexOnMultipleDeletes;
    procedure TestCurrentIndexOnDeleteWithIndexEqualToCurrent;
    procedure TestCurrentIndexAfterAddThenDelete;
    procedure TestCurrentIndexOnDeletePreservesPageValue;

    procedure TestClearSinglePage;
    procedure TestClearMultiplePages;
    procedure TestClearFiresPageIndexChangedWhenNotOnFirst;
    procedure TestClearDoesNotFirePageIndexChangedWhenOnFirst;
    procedure TestClearResetsPageValue;
    procedure TestClearFreesAllPages;
    procedure TestClearPreservesContainerName;
    procedure TestClearDoesNotFireDeleteEvents;

    procedure TestLoadSinglePage;
    procedure TestLoadMultiplePages;
    procedure TestLoadEmptyList;
    procedure TestLoadToFull;
    procedure TestLoadFiresPageIndexChangedWhenNotOnFirst;
    procedure TestLoadDoesNotFirePageIndexChangedWhenOnFirst;
    procedure TestLoadFreesAllPages;
    procedure TestLoadPreservesContainerName;
    procedure TestLoadDoesNotFireDeleteEvents;
  end;

implementation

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

{ TEhgkPageNavigatableContainerTestCase }

procedure TEhgkPageNavigatableContainerTestCase.OnPageIndexChangedHandler(
  Sender: TObject);
begin
  FPageIndexChangedHandlerCalled := True;
end;

procedure TEhgkPageNavigatableContainerTestCase.AfterDeletePageHandler(
  Sender: TObject; Page: TEhgkPage);
begin
  FreeAndNil(FDeletedPage);
  FAfterDeletePageHandlerCalled := True;
  FDeletedPage := TEhgkPage.Create(Nil);
  FDeletedPage.Value := Page.Value;
end;

procedure TEhgkPageNavigatableContainerTestCase.BeforeDeletePageHandler(
  Sender: TObject; PageIndex: Cardinal);
begin
  FBeforeDeletePageHandlerCalled := True;
  FBeforeDeleteSender := Sender;
  FBeforeDeletePageIndex := PageIndex;
  FPageCountAtBeforeDeleteEvent := PageContainer.PageCount;
  FCurrentPageIndexAtBeforeDeleteEvent := PageContainer.CurrentPageIndex;
end;

procedure TEhgkPageNavigatableContainerTestCase.BeforeDeletePageRaiseHandler(
  Sender: TObject; PageIndex: Cardinal);
begin
  AssertTrue('PageIndex must be within valid range', PageIndex < PageContainer.PageCount);
  raise Exception.Create('BeforePageDelete handler failure');
end;

procedure TEhgkPageNavigatableContainerTestCase.SetUp;
begin
     PageContainer := TEhgkPageNavigatableContainer.Create(Nil);
     PageContainer.Name := 'PageContainer1';

     FPageIndexChangedHandlerCalled := False;
     PageContainer.OnPageIndexChange := @OnPageIndexChangedHandler;

     FAfterDeletePageHandlerCalled := False;
     FDeletedPage := Nil;
     PageContainer.AfterPageDelete := @AfterDeletePageHandler;

     FBeforeDeletePageHandlerCalled := False;
     FBeforeDeleteSender := Nil;
     FBeforeDeletePageIndex := 0;
     FPageCountAtBeforeDeleteEvent := 0;
     FCurrentPageIndexAtBeforeDeleteEvent := 0;
     PageContainer.BeforePageDelete := @BeforeDeletePageHandler;
end;

procedure TEhgkPageNavigatableContainerTestCase.TearDown;
begin
     FreeAndNil(PageContainer);

     FPageIndexChangedHandlerCalled := False;

     FreeAndNil(FDeletedPage);
     FAfterDeletePageHandlerCalled := False;
     FBeforeDeletePageHandlerCalled := False;
end;

procedure TEhgkPageNavigatableContainerTestCase.TestBeforeDeletePageNotAssigned;
var
  Index: Cardinal;
begin
  PageContainer.BeforePageDelete := Nil;
  PageContainer.AddPage;
  PageContainer.AddPage;
  PageContainer.CurrentPageIndex := 2;

  Index := 0;
  PageContainer.DeletePage(Index);

  AssertFalse('Before delete page event should not be called', FBeforeDeletePageHandlerCalled);
  AssertEquals('Page count should be 2 after delete', 2, PageContainer.PageCount);
  AssertEquals('Current index should be 1 after delete', 1, PageContainer.CurrentPageIndex);
end;

procedure TEhgkPageNavigatableContainerTestCase.TestBeforeDeletePage;
begin
  PageContainer.AddPage;
  PageContainer.AddPage;
  PageContainer.CurrentPageIndex := 2;

  FBeforeDeletePageHandlerCalled := False;
  FBeforeDeletePageIndex := 0;
  FPageCountAtBeforeDeleteEvent := 0;
  FCurrentPageIndexAtBeforeDeleteEvent := 0;

  PageContainer.DeletePage(0);

  AssertTrue('Before delete page handler should be called', FBeforeDeletePageHandlerCalled);
  AssertSame('Sender should be the page container', PageContainer, FBeforeDeleteSender);
  AssertEquals('PageIndex should be 0', 0, FBeforeDeletePageIndex);
  AssertEquals('Page count should still be 3 during delete notification', 3,
    FPageCountAtBeforeDeleteEvent);
  AssertEquals('CurrentPageIndex should still be 2 during delete notification', 2,
    FCurrentPageIndexAtBeforeDeleteEvent);
  AssertEquals('CurrentPageIndex should become 1 after delete', 1,
    PageContainer.CurrentPageIndex);
  AssertEquals('Page count should be 2 after delete', 2, PageContainer.PageCount);
end;

procedure TEhgkPageNavigatableContainerTestCase.TestBeforeDeletePageRaiseException;
var
  PageCount: Cardinal;
begin
  PageContainer.AddPage;
  PageContainer.AddPage;
  PageContainer.CurrentPageIndex := 1;
  PageContainer.BeforePageDelete := @BeforeDeletePageRaiseHandler;
  PageCount := PageContainer.PageCount;

  try
    PageContainer.DeletePage(1);
    Fail('Handler exception should be raised');
  except
    on E: Exception do
    begin
      AssertEquals('Page should not be deleted', PageCount, PageContainer.PageCount);
      AssertEquals('Current page index should stay unchanged', 1,
        PageContainer.CurrentPageIndex);
      AssertFalse('Before delete page handler should not be marked as called',
        FBeforeDeletePageHandlerCalled);
    end;
  end;
end;

procedure TEhgkPageNavigatableContainerTestCase.TestCreate;
var
  pnc: TEhgkPageNavigatableContainer;
begin
     pnc := TEhgkPageNavigatableContainer.Create(Nil);
     try
       AssertNotNull('After construction object should not be Nil', pnc);
       AssertEquals('Current index should be 0 after object construction', 0, pnc.CurrentPageIndex);
       AssertEquals('Page count should be 1', 1, PageContainer.PageCount);
       AssertEquals('Page index change event should not be called', False, FPageIndexChangedHandlerCalled);
     finally
       FreeAndNil(pnc);
     end;
end;

procedure TEhgkPageNavigatableContainerTestCase.TestCurrentIndexAfterConstruction;
begin
     AssertEquals('Current index should be 0 after object construction', 0, PageContainer.CurrentPageIndex);
     AssertEquals('Page count should be 1', 1, PageContainer.PageCount);
     AssertEquals('Page index change event should not be called', False, FPageIndexChangedHandlerCalled);
end;

procedure TEhgkPageNavigatableContainerTestCase.TestCurrentIndexAfterAdd;
begin
     AssertEquals('Current index should be 0', 0, PageContainer.CurrentPageIndex);
     PageContainer.AddPage;
     AssertEquals('Current index should be 0', 0, PageContainer.CurrentPageIndex);

     PageContainer.CurrentPageIndex := 1;
     AssertEquals('Current index should be 1', 1, PageContainer.CurrentPageIndex);
     AssertEquals('Page count should be 2', 2, PageContainer.PageCount);
     AssertEquals('Page index change event should be called', True, FPageIndexChangedHandlerCalled);
     FPageIndexChangedHandlerCalled := False;

     PageContainer.AddPage;
     AssertEquals('Current index should be 1', 1, PageContainer.CurrentPageIndex);
     AssertEquals('Page count should be 3', 3, PageContainer.PageCount);
     AssertEquals('Page index change event should not be called', False, FPageIndexChangedHandlerCalled)
end;

procedure TEhgkPageNavigatableContainerTestCase.TestCurrentIndexOnDeletePage;
begin
     AssertEquals('Current index should be 0', 0, PageContainer.CurrentPageIndex);
     PageContainer.AddPage;
     AssertEquals('Current index should be 0', 0, PageContainer.CurrentPageIndex);

     PageContainer.CurrentPageIndex := 1;
     AssertEquals('Current index should be 1', 1, PageContainer.CurrentPageIndex);
     AssertEquals('Page count should be 2', 2, PageContainer.PageCount);
     AssertEquals('Page index change event should be called', True, FPageIndexChangedHandlerCalled);
     FPageIndexChangedHandlerCalled := False;

     // DeletePage above current page index
     PageContainer.DeletePage(0);
     AssertEquals('Current index should be 0', 0, PageContainer.CurrentPageIndex);
     AssertEquals('Page count should be 1', 1, PageContainer.PageCount);
     AssertEquals('Page index change event should be called', True, FPageIndexChangedHandlerCalled);
     FPageIndexChangedHandlerCalled := False;

     // DeletePage on current page index
     PageContainer.AddPage;
     PageContainer.CurrentPageIndex := 1;
     PageContainer.DeletePage(1);
     AssertEquals('Current index should be 0', 0, PageContainer.CurrentPageIndex);
     AssertEquals('Page count should be 1', 1, PageContainer.PageCount);
     AssertEquals('Page index change event should be called', True, FPageIndexChangedHandlerCalled);
     FPageIndexChangedHandlerCalled := False;

     // Test DeletePage below current page index
     PageContainer.AddPage;
     PageContainer.AddPage;
     PageContainer.CurrentPageIndex := 1;
     AssertEquals('Current index should be 1', 1, PageContainer.CurrentPageIndex);
     AssertEquals('Page count should be 3', 3, PageContainer.PageCount);
     AssertEquals('Page index change event should be called', True, FPageIndexChangedHandlerCalled);
     FPageIndexChangedHandlerCalled := False;
     PageContainer.DeletePage(2);
     AssertEquals('Current index should be 1', 1, PageContainer.CurrentPageIndex);
     AssertEquals('Page count should be 2', 2, PageContainer.PageCount);
     AssertEquals('Page index change event should not be called', False, FPageIndexChangedHandlerCalled);
end;

procedure TEhgkPageNavigatableContainerTestCase.TestCurrentIndexOutOfBounds;
begin
     try
        PageContainer.CurrentPageIndex := 1;
        Fail('TContainerIndexOutOfBounds should be raised');
     except
       on E:TContainerIndexOutOfBoundsError do
       begin
         AssertEquals(
          'Wrong error message',
          'Index (1) is out of bounds for container [Name: "PageContainer1", Class: "TEhgkPageNavigatableContainer"]',
          E.Message
         );
         AssertEquals('Page index change event should not be called', False, FPageIndexChangedHandlerCalled);
       end;
       on E: Exception do
          Fail('Exception should be a TContainerIndexOutOfBounds');
     end;

end;

procedure TEhgkPageNavigatableContainerTestCase.TestFirstSinglePageNavigate;
begin
     AssertEquals('Page index change event should not be called', False, FPageIndexChangedHandlerCalled);
     PageContainer.First;
     AssertEquals('Page index change event should not be called', False, FPageIndexChangedHandlerCalled);
     AssertEquals('Page index should be 0', 0, PageContainer.CurrentPageIndex);
end;

procedure TEhgkPageNavigatableContainerTestCase.TestFirstMultiplePagesNavigate;
begin
     PageContainer.AddPage;
     PageContainer.CurrentPageIndex := 1;
     AssertEquals('Page index change event should be called', True, FPageIndexChangedHandlerCalled);
     AssertEquals('Page index should be 1', 1, PageContainer.CurrentPageIndex);

     FPageIndexChangedHandlerCalled := False;
     PageContainer.First;
     AssertEquals('Page index should be 0', 0, PageContainer.CurrentPageIndex);
     AssertEquals('Page index change event should be called', True, FPageIndexChangedHandlerCalled);
end;

procedure TEhgkPageNavigatableContainerTestCase.TestCanFirstSinglePage;
begin
  PageContainer.AddPage;
  AssertEquals('PageCount should be 2', 2, PageContainer.PageCount);
  AssertEquals('CurrentPageIndex should be 0', 0, PageContainer.CurrentPageIndex);

  AssertFalse(
    'CanFirst should return False when CurrentPageIndex is 0',
    PageContainer.CanFirst
  );
end;

procedure TEhgkPageNavigatableContainerTestCase.TestCanFirstAlreadyOnFirst;
begin
  PageContainer.AddPage;
  PageContainer.AddPage;
  AssertEquals('PageCount should be 3', 3, PageContainer.PageCount);

  PageContainer.CurrentPageIndex := 0;
  AssertEquals('CurrentPageIndex should be 0', 0, PageContainer.CurrentPageIndex);

  AssertFalse(
    'CanFirst should return False when already on the first page',
    PageContainer.CanFirst
  );
end;

procedure TEhgkPageNavigatableContainerTestCase.TestCanFirstNotOnFirst;
begin
  PageContainer.AddPage;
  PageContainer.AddPage;
  AssertEquals('PageCount should be 3', 3, PageContainer.PageCount);

  PageContainer.CurrentPageIndex := 1;
  AssertEquals('CurrentPageIndex should be 1', 1, PageContainer.CurrentPageIndex);

  AssertTrue(
    'CanFirst should return True when not on the first page',
    PageContainer.CanFirst
  );

  PageContainer.First;
  AssertEquals('CurrentPageIndex should be 0 after First', 0, PageContainer.CurrentPageIndex);
  AssertFalse(
    'CanFirst should return False after moving to the first page',
    PageContainer.CanFirst
  );
end;

procedure TEhgkPageNavigatableContainerTestCase.TestCanLastSinglePage;
begin
  PageContainer.AddPage;
  AssertEquals('PageCount should be 2', 2, PageContainer.PageCount);
  AssertEquals('CurrentPageIndex should be 0', 0, PageContainer.CurrentPageIndex);

  AssertTrue(
    'CanLast should return True when not on the last page',
    PageContainer.CanLast
  );

  PageContainer.Last;
  AssertEquals('CurrentPageIndex should be 1 after Last', 1, PageContainer.CurrentPageIndex);
  AssertFalse(
    'CanLast should return False after moving to the last page',
    PageContainer.CanLast
  );
end;

procedure TEhgkPageNavigatableContainerTestCase.TestCanLastAlreadyOnLast;
begin
  PageContainer.AddPage;
  PageContainer.AddPage;
  AssertEquals('PageCount should be 3', 3, PageContainer.PageCount);

  PageContainer.CurrentPageIndex := 2;
  AssertEquals('CurrentPageIndex should be 2', 2, PageContainer.CurrentPageIndex);

  AssertFalse(
    'CanLast should return False when already on the last page',
    PageContainer.CanLast
  );
end;

procedure TEhgkPageNavigatableContainerTestCase.TestCanLastNotOnLast;
begin
  PageContainer.AddPage;
  PageContainer.AddPage;
  AssertEquals('PageCount should be 3', 3, PageContainer.PageCount);

  PageContainer.CurrentPageIndex := 1;
  AssertEquals('CurrentPageIndex should be 1', 1, PageContainer.CurrentPageIndex);

  AssertTrue(
    'CanLast should return True when not on the last page',
    PageContainer.CanLast
  );

  PageContainer.Last;
  AssertEquals('CurrentPageIndex should be 2 after Last', 2, PageContainer.CurrentPageIndex);
  AssertFalse(
    'CanLast should return False after moving to the last page',
    PageContainer.CanLast
  );
end;

procedure TEhgkPageNavigatableContainerTestCase.TestLastSinglePageNavigate;
begin
     AssertEquals('Page index change event should not be called', False, FPageIndexChangedHandlerCalled);
     PageContainer.Last;
     AssertEquals('Page index change event should not be called', False, FPageIndexChangedHandlerCalled);
     AssertEquals('Page index should be 0', 0, PageContainer.CurrentPageIndex);
end;

procedure TEhgkPageNavigatableContainerTestCase.TestLastMultiplePagesNavigate;
begin
     PageContainer.AddPage;
     AssertEquals('Page index change event should not be called', False, FPageIndexChangedHandlerCalled);
     AssertEquals('Page index should be 0', 0, PageContainer.CurrentPageIndex);

     PageContainer.Last;
     AssertEquals('Page index should be 1', 1, PageContainer.CurrentPageIndex);
     AssertEquals('Page index change event should be called', True, FPageIndexChangedHandlerCalled);
end;

procedure TEhgkPageNavigatableContainerTestCase.TestNextSinglePageNavigate;
begin
  AssertEquals('Page index change event should not be called', False, FPageIndexChangedHandlerCalled);
  AssertEquals('Page index should be 0', 0, PageContainer.CurrentPageIndex);

  PageContainer.Next;
  AssertEquals('Page index change event should not be called', False, FPageIndexChangedHandlerCalled);
  AssertEquals('Page index should remain 0', 0, PageContainer.CurrentPageIndex);
end;

procedure TEhgkPageNavigatableContainerTestCase.TestNextMultiplePagesNavigate;
begin
  PageContainer.AddPage;
  PageContainer.AddPage;
  AssertEquals('PageCount should be 3', 3, PageContainer.PageCount);
  AssertEquals('CurrentPageIndex should be 0', 0, PageContainer.CurrentPageIndex);
  FPageIndexChangedHandlerCalled := False;

  PageContainer.Next;
  AssertEquals('Page index should be 1', 1, PageContainer.CurrentPageIndex);
  AssertTrue('Page index change event should be called', FPageIndexChangedHandlerCalled);
end;

procedure TEhgkPageNavigatableContainerTestCase.TestNextAlreadyOnLast;
begin
  PageContainer.AddPage;
  PageContainer.AddPage;
  AssertEquals('PageCount should be 3', 3, PageContainer.PageCount);

  PageContainer.CurrentPageIndex := 2;
  AssertEquals('CurrentPageIndex should be 2', 2, PageContainer.CurrentPageIndex);
  FPageIndexChangedHandlerCalled := False;

  PageContainer.Next;
  AssertEquals('CurrentPageIndex should remain 2', 2, PageContainer.CurrentPageIndex);
  AssertFalse('Page index change event should not be called', FPageIndexChangedHandlerCalled);
end;

procedure TEhgkPageNavigatableContainerTestCase.TestPriorSinglePageNavigate;
begin
  AssertEquals('Page index change event should not be called', False, FPageIndexChangedHandlerCalled);
  AssertEquals('Page index should be 0', 0, PageContainer.CurrentPageIndex);

  PageContainer.Prior;
  AssertEquals('Page index change event should not be called', False, FPageIndexChangedHandlerCalled);
  AssertEquals('Page index should remain 0', 0, PageContainer.CurrentPageIndex);
end;

procedure TEhgkPageNavigatableContainerTestCase.TestPriorMultiplePagesNavigate;
begin
  PageContainer.AddPage;
  PageContainer.AddPage;
  AssertEquals('PageCount should be 3', 3, PageContainer.PageCount);
  AssertEquals('CurrentPageIndex should be 0', 0, PageContainer.CurrentPageIndex);
  FPageIndexChangedHandlerCalled := False;

  PageContainer.CurrentPageIndex := 1;
  AssertEquals('CurrentPageIndex should be 1', 1, PageContainer.CurrentPageIndex);
  FPageIndexChangedHandlerCalled := False;

  PageContainer.Prior;
  AssertEquals('Page index should be 0', 0, PageContainer.CurrentPageIndex);
  AssertTrue('Page index change event should be called', FPageIndexChangedHandlerCalled);
end;

procedure TEhgkPageNavigatableContainerTestCase.TestPriorAlreadyOnFirst;
begin
  PageContainer.AddPage;
  PageContainer.AddPage;
  AssertEquals('PageCount should be 3', 3, PageContainer.PageCount);

  PageContainer.CurrentPageIndex := 0;
  AssertEquals('CurrentPageIndex should be 0', 0, PageContainer.CurrentPageIndex);
  FPageIndexChangedHandlerCalled := False;

  PageContainer.Prior;
  AssertEquals('CurrentPageIndex should remain 0', 0, PageContainer.CurrentPageIndex);
  AssertFalse('Page index change event should not be called', FPageIndexChangedHandlerCalled);
end;

procedure TEhgkPageNavigatableContainerTestCase.TestAfterDeleteFirstPage;
var
  Index: UInt8;
  Value: TEhgkPageValue;
begin
    PageContainer.AddPage;

    for Index := 0 to PageContainer.PageCount - 1 do
    begin
      PageContainer.Page[Index].Value := Index;
    end;
    Value := PageContainer.Page[0].Value;

    AssertFalse('After page delete event should not be called', FAfterDeletePageHandlerCalled);
    PageContainer.DeletePage(0);
    AssertTrue('After page delete event should be called', FAfterDeletePageHandlerCalled);
    AssertEquals('Invalid deleted page value', Value, FDeletedPage.Value);
end;

procedure TEhgkPageNavigatableContainerTestCase.TestAfterDeleteLastPage;
var
  Index: UInt8;
  Value: TEhgkPageValue;
begin
    PageContainer.AddPage;

    for Index := 0 to PageContainer.PageCount - 1 do
    begin
      PageContainer.Page[Index].Value := Index;
    end;
    Value := PageContainer.Page[1].Value;

    AssertFalse('After page delete event should not be called', FAfterDeletePageHandlerCalled);
    PageContainer.DeletePage(1);

    AssertTrue('After page delete event should be called', FAfterDeletePageHandlerCalled);
    AssertEquals('Invalid deleted page value', Value, FDeletedPage.Value);
end;

procedure TEhgkPageNavigatableContainerTestCase.TestAfterDeleteExistingPage;
var
  Index: UInt8;
  Value: TEhgkPageValue;
begin
    PageContainer.AddPage;
    PageContainer.AddPage;

    for Index := 0 to PageContainer.PageCount - 1 do
    begin
      PageContainer.Page[Index].Value := Index;
    end;
    Value := PageContainer.Page[1].Value;

    AssertFalse('After page delete event should not be called', FAfterDeletePageHandlerCalled);
    PageContainer.DeletePage(1);

    AssertTrue('After page delete event should be called', FAfterDeletePageHandlerCalled);
    AssertEquals('Invalid deleted page value', Value, FDeletedPage.Value);
end;

procedure TEhgkPageNavigatableContainerTestCase.TestAfterTryToDeleteIndexOutOfBounds;
begin
  try
     PageContainer.DeletePage(10);
     Fail('TContainerIndexOutOfBounds should be raised');
  except
    on E: TContainerIndexOutOfBoundsError do
    begin
      AssertEquals(
        'Wrong error message',
        'Index (10) is out of bounds for container [Name: "PageContainer1", Class: "TEhgkPageNavigatableContainer"]',
        E.Message
      );

      AssertFalse('After delete page event should not be called', FAfterDeletePageHandlerCalled);
    end;
    on E:Exception do
       Fail(Format('TContainerIndexOutOfBounds should be raised but %s raised', [E.QualifiedClassName]));
  end;
end;

procedure TEhgkPageNavigatableContainerTestCase.TestAfterTryToDeleteSingle;
begin
  try
     PageContainer.DeletePage(0);
     Fail('TContainerEmptyError should be raised');
  except
    on E: TContainerEmptyError do
    begin
      AssertFalse('After page delete event should not be called', FAfterDeletePageHandlerCalled);
    end;
    on E:Exception do
       Fail(Format('TContainerEmptyError should be raised but %s raised', [E.QualifiedClassName]));
  end;
end;

procedure TEhgkPageNavigatableContainerTestCase.TestAfterDeletePageNotAssigned;
begin
  PageContainer.AddPage;
  PageContainer.AfterPageDelete := Nil;

  PageContainer.DeletePage(0);
  AssertFalse('After delete page event should not be called', FAfterDeletePageHandlerCalled);
end;

procedure TEhgkPageNavigatableContainerTestCase.TestCurrentIndexAfterAddMultiple;
var
  Index: Cardinal;
begin
  // Начальное состояние
  AssertEquals('Initial CurrentPageIndex', 0, PageContainer.CurrentPageIndex);
  AssertEquals('Initial PageCount', 1, PageContainer.PageCount);
  FPageIndexChangedHandlerCalled := False;

  // Добавляем 3 страницы
  for Index := 1 to 3 do
  begin
    PageContainer.AddPage;
    AssertEquals(
      'CurrentPageIndex should remain 0 after AddPage',
      0,
      PageContainer.CurrentPageIndex
    );
    AssertEquals(
      'PageIndexChanged should not be called on AddPage',
      False,
      FPageIndexChangedHandlerCalled
    );
  end;

  AssertEquals('Final PageCount should be 4', 4, PageContainer.PageCount);
end;

procedure TEhgkPageNavigatableContainerTestCase.TestCurrentIndexOnDeleteFirstPage;
begin
  PageContainer.AddPage;
  PageContainer.AddPage;
  AssertEquals('PageCount should be 3', 3, PageContainer.PageCount);

  PageContainer.CurrentPageIndex := 2;
  AssertEquals('CurrentPageIndex should be 2', 2, PageContainer.CurrentPageIndex);
  FPageIndexChangedHandlerCalled := False;

  PageContainer.DeletePage(0);
  AssertEquals(
    'CurrentPageIndex should decrease by 1 when deleting page below it',
    1,
    PageContainer.CurrentPageIndex
  );
  AssertEquals('PageCount should be 2', 2, PageContainer.PageCount);
  AssertTrue(
    'PageIndexChanged should be called when CurrentPageIndex changes',
    FPageIndexChangedHandlerCalled
  );
end;

procedure TEhgkPageNavigatableContainerTestCase.TestCurrentIndexOnDeleteLastPage;
begin
  PageContainer.AddPage;
  AssertEquals('PageCount should be 2', 2, PageContainer.PageCount);

  PageContainer.CurrentPageIndex := 1;
  AssertEquals('CurrentPageIndex should be 1', 1, PageContainer.CurrentPageIndex);
  FPageIndexChangedHandlerCalled := False;

  PageContainer.DeletePage(1);
  AssertEquals(
    'CurrentPageIndex should wrap to last page when deleting current last',
    0,
    PageContainer.CurrentPageIndex
  );
  AssertEquals('PageCount should be 1', 1, PageContainer.PageCount);
  AssertTrue(
    'PageIndexChanged should be called when CurrentPageIndex changes (1 -> 0)',
    FPageIndexChangedHandlerCalled
  );
end;

procedure TEhgkPageNavigatableContainerTestCase.TestCurrentIndexOnMultipleDeletes;
var
  Index: Cardinal;
begin
  for Index := 1 to 3 do
    PageContainer.AddPage;
  AssertEquals('PageCount should be 4', 4, PageContainer.PageCount);

  PageContainer.CurrentPageIndex := 3;
  FPageIndexChangedHandlerCalled := False;

  PageContainer.DeletePage(0);
  AssertEquals('After delete[0]: CurrentPageIndex', 2, PageContainer.CurrentPageIndex);
  AssertEquals('After delete[0]: PageCount', 3, PageContainer.PageCount);
  FPageIndexChangedHandlerCalled := False;

  PageContainer.DeletePage(1);
  AssertEquals('After delete[1]: CurrentPageIndex', 1, PageContainer.CurrentPageIndex);
  AssertEquals('After delete[1]: PageCount', 2, PageContainer.PageCount);
  FPageIndexChangedHandlerCalled := False;

  PageContainer.DeletePage(1);
  AssertEquals(
    'After delete[current]: CurrentPageIndex wraps to last',
    0,
    PageContainer.CurrentPageIndex
  );
  AssertEquals('After delete[current]: PageCount', 1, PageContainer.PageCount);
  AssertTrue('PageIndexChanged should be called', FPageIndexChangedHandlerCalled);
end;

procedure TEhgkPageNavigatableContainerTestCase.TestCurrentIndexOnDeleteWithIndexEqualToCurrent;
begin
  PageContainer.AddPage;
  PageContainer.CurrentPageIndex := 1;
  FPageIndexChangedHandlerCalled := False;

  PageContainer.DeletePage(1);
  AssertEquals(
    'CurrentPageIndex should stay at 0 after deleting page at same index',
    0,
    PageContainer.CurrentPageIndex
  );
  AssertEquals('PageCount should be 1', 1, PageContainer.PageCount);
  AssertTrue(
    'PageIndexChanged should be called when CurrentPageIndex changes (1 -> 0)',
    FPageIndexChangedHandlerCalled
  );
end;

procedure TEhgkPageNavigatableContainerTestCase.TestCurrentIndexAfterAddThenDelete;
begin
  PageContainer.AddPage;
  PageContainer.AddPage;
  PageContainer.CurrentPageIndex := 2;
  AssertEquals('PageCount should be 3', 3, PageContainer.PageCount);
  FPageIndexChangedHandlerCalled := False;

  PageContainer.DeletePage(1);
  AssertEquals(
    'CurrentPageIndex should decrease when deleting below it',
    1,
    PageContainer.CurrentPageIndex
  );
  AssertEquals('PageCount should be 2', 2, PageContainer.PageCount);
  AssertTrue('PageIndexChanged should be called', FPageIndexChangedHandlerCalled);
  FPageIndexChangedHandlerCalled := False;

  PageContainer.AddPage;
  AssertEquals(
    'CurrentPageIndex should remain unchanged after AddPage',
    1,
    PageContainer.CurrentPageIndex
  );
  AssertEquals('PageCount should be 3', 3, PageContainer.PageCount);
  AssertFalse(
    'PageIndexChanged should not be called on AddPage',
    FPageIndexChangedHandlerCalled
  );
end;

procedure TEhgkPageNavigatableContainerTestCase.TestCurrentIndexOnDeletePreservesPageValue;
begin
  PageContainer.AddPage;
  PageContainer.AddPage;
  AssertEquals('PageCount should be 3', 3, PageContainer.PageCount);

  PageContainer.Page[0].Value := 10;
  PageContainer.Page[1].Value := 20;
  PageContainer.Page[2].Value := 30;

  PageContainer.CurrentPageIndex := 2;

  PageContainer.DeletePage(0);

  AssertEquals('CurrentPageIndex should be 1', 1, PageContainer.CurrentPageIndex);
  AssertEquals(
    'Page[1] should have value from original Page[2]',
    30,
    PageContainer.Page[1].Value
  );
  AssertEquals(
    'Page[0] should have value from original Page[0]',
    20,
    PageContainer.Page[0].Value
  );
end;


procedure TEhgkPageNavigatableContainerTestCase.TestClearSinglePage;
var
  OriginalPage: TEhgkPage;
begin
  OriginalPage := PageContainer.Page[0];

  FPageIndexChangedHandlerCalled := False;
  PageContainer.Clear;

  AssertEquals('Page count after clear must be 1', 1, PageContainer.PageCount);
  AssertNotNull('Page[0] after clear must not be Nil', PageContainer.Page[0]);
  AssertEquals('Page[0] value after clear must be 0', 0,
    PageContainer.Page[0].Value);
  AssertEquals('CurrentPageIndex should be 0', 0,
    PageContainer.CurrentPageIndex);
  AssertFalse('Page index change event should not be called',
    FPageIndexChangedHandlerCalled);
end;

procedure TEhgkPageNavigatableContainerTestCase.TestClearMultiplePages;
begin
  PageContainer.AddPage;
  PageContainer.AddPage;
  PageContainer.AddPage;
  PageContainer.CurrentPageIndex := 3;
  AssertEquals('Page count before clear must be 4', 4,
    PageContainer.PageCount);

  FPageIndexChangedHandlerCalled := False;
  PageContainer.Clear;

  AssertEquals('Page count after clear must be 1', 1,
    PageContainer.PageCount);
  AssertEquals('CurrentPageIndex after clear must be 0', 0,
    PageContainer.CurrentPageIndex);
  AssertTrue('Page index change event must be called when clearing from non-first page',
    FPageIndexChangedHandlerCalled);
end;

procedure TEhgkPageNavigatableContainerTestCase.TestClearFiresPageIndexChangedWhenNotOnFirst;
begin
  PageContainer.AddPage;
  PageContainer.AddPage;
  PageContainer.CurrentPageIndex := 2;
  FPageIndexChangedHandlerCalled := False;

  PageContainer.Clear;

  AssertTrue('Page index change event must be fired',
    FPageIndexChangedHandlerCalled);
end;

procedure TEhgkPageNavigatableContainerTestCase.TestClearDoesNotFirePageIndexChangedWhenOnFirst;
begin
  PageContainer.AddPage;
  PageContainer.AddPage;
  PageContainer.CurrentPageIndex := 0;
  FPageIndexChangedHandlerCalled := False;

  PageContainer.Clear;

  AssertFalse('Page index change event must not be fired when already on first page',
    FPageIndexChangedHandlerCalled);
  AssertEquals('CurrentPageIndex must remain 0', 0,
    PageContainer.CurrentPageIndex);
end;

procedure TEhgkPageNavigatableContainerTestCase.TestClearResetsPageValue;
begin
  PageContainer.AddPage;
  PageContainer.AddPage;
  PageContainer.Page[0].Value := 100;
  PageContainer.Page[1].Value := 200;
  PageContainer.Page[2].Value := 300;

  PageContainer.Clear;

  AssertEquals('Page[0] value after clear must be 0 (all LEDs off)', 0,
    PageContainer.Page[0].Value);
end;

procedure TEhgkPageNavigatableContainerTestCase.TestClearFreesAllPages;
var
  Observer: TPageDestructionObserver;
  Index: Integer;
  FreedPageCount: Integer;
begin
  Observer := TPageDestructionObserver.Create(Nil);
  try
    PageContainer.AddPage;
    PageContainer.AddPage;
    AssertEquals('Page count before clear must be 3', 3,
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

procedure TEhgkPageNavigatableContainerTestCase.TestClearPreservesContainerName;
begin
  PageContainer.AddPage;
  PageContainer.AddPage;

  PageContainer.Clear;

  AssertEquals('Container name must be preserved after clear',
    'PageContainer1', PageContainer.Name);
  AssertEquals('Container class must be TEhgkPageNavigatableContainer',
    'TEhgkPageNavigatableContainer', PageContainer.ClassName);
end;

procedure TEhgkPageNavigatableContainerTestCase.TestClearDoesNotFireDeleteEvents;
begin
  PageContainer.AddPage;
  PageContainer.AddPage;

  FAfterDeletePageHandlerCalled := False;
  FBeforeDeletePageHandlerCalled := False;

  PageContainer.Clear;

  AssertFalse('BeforePageDelete event must not be fired',
    FBeforeDeletePageHandlerCalled);
  AssertFalse('AfterPageDelete event must not be fired',
    FAfterDeletePageHandlerCalled);
end;

procedure TEhgkPageNavigatableContainerTestCase.TestLoadSinglePage;
var
  Source: TEhgkPageList;
  SourcePage: TEhgkPage;
begin
  Source := TEhgkPageList.Create(False);
  try
    Source.Add(TEhgkPage.Create(Nil));
    SourcePage := Source[0];
    SourcePage.Value := 42;

    PageContainer.AddPage;
    PageContainer.CurrentPageIndex := 1;
    FPageIndexChangedHandlerCalled := False;

    PageContainer.Load(Source);

    AssertEquals('Page count after load must be 1', 1, PageContainer.PageCount);
    AssertEquals('Page[0] value must be 42', 42, PageContainer.Page[0].Value);
    AssertEquals('CurrentPageIndex must be 0', 0,
      PageContainer.CurrentPageIndex);
  finally
    Source[0].Free;
    Source.Free;
  end;
end;

procedure TEhgkPageNavigatableContainerTestCase.TestLoadMultiplePages;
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
    PageContainer.CurrentPageIndex := 2;
    FPageIndexChangedHandlerCalled := False;

    PageContainer.Load(Source);

    AssertEquals('Page count after load must be 5', 5, PageContainer.PageCount);
    AssertEquals('CurrentPageIndex must be 0', 0,
      PageContainer.CurrentPageIndex);
    AssertTrue('Page index change event must be fired',
      FPageIndexChangedHandlerCalled);
    for i := 0 to 4 do
      AssertEquals(Format('Page[%d] value must be %d', [i, i * 10]), i * 10,
        PageContainer.Page[i].Value);
  finally
    for i := 0 to Source.Count - 1 do
      Source[i].Free;
    Source.Free;
  end;
end;

procedure TEhgkPageNavigatableContainerTestCase.TestLoadEmptyList;
var
  Source: TEhgkPageList;
begin
  Source := TEhgkPageList.Create(False);
  try
    PageContainer.AddPage;
    PageContainer.AddPage;
    PageContainer.CurrentPageIndex := 2;
    FPageIndexChangedHandlerCalled := False;

    PageContainer.Load(Source);

    AssertEquals('Page count after loading empty list must be 1', 1,
      PageContainer.PageCount);
    AssertEquals('Page[0] value must be 0', 0, PageContainer.Page[0].Value);
    AssertEquals('CurrentPageIndex must be 0', 0,
      PageContainer.CurrentPageIndex);
    AssertTrue('Page index change event must be fired',
      FPageIndexChangedHandlerCalled);
  finally
    Source.Free;
  end;
end;

procedure TEhgkPageNavigatableContainerTestCase.TestLoadToFull;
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

procedure TEhgkPageNavigatableContainerTestCase.TestLoadFiresPageIndexChangedWhenNotOnFirst;
var
  Source: TEhgkPageList;
begin
  Source := TEhgkPageList.Create(False);
  try
    Source.Add(TEhgkPage.Create(Nil));
    Source[0].Value := 1;

    PageContainer.AddPage;
    PageContainer.AddPage;
    PageContainer.CurrentPageIndex := 2;
    FPageIndexChangedHandlerCalled := False;

    PageContainer.Load(Source);

    AssertTrue('Page index change event must be fired',
      FPageIndexChangedHandlerCalled);
  finally
    Source[0].Free;
    Source.Free;
  end;
end;

procedure TEhgkPageNavigatableContainerTestCase.TestLoadDoesNotFirePageIndexChangedWhenOnFirst;
var
  Source: TEhgkPageList;
begin
  Source := TEhgkPageList.Create(False);
  try
    Source.Add(TEhgkPage.Create(Nil));
    Source[0].Value := 1;

    PageContainer.CurrentPageIndex := 0;
    FPageIndexChangedHandlerCalled := False;

    PageContainer.Load(Source);

    AssertFalse('Page index change event must not be fired when already on first',
      FPageIndexChangedHandlerCalled);
    AssertEquals('CurrentPageIndex must remain 0', 0,
      PageContainer.CurrentPageIndex);
  finally
    Source[0].Free;
    Source.Free;
  end;
end;

procedure TEhgkPageNavigatableContainerTestCase.TestLoadFreesAllPages;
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
    PageContainer.AddPage;

    for i := 0 to PageContainer.PageCount - 1 do
      PageContainer.Page[i].FreeNotification(Observer);

    FreedCount := Observer.DestroyedPageCount;

    Source.Add(TEhgkPage.Create(Nil));
    Source[0].Value := 7;

    PageContainer.Load(Source);

    AssertEquals('Three existing pages must be freed',
      FreedCount + 3, Observer.DestroyedPageCount);
  finally
    Source[0].Free;
    Source.Free;
    Observer.Free;
  end;
end;

procedure TEhgkPageNavigatableContainerTestCase.TestLoadPreservesContainerName;
var
  Source: TEhgkPageList;
begin
  Source := TEhgkPageList.Create(False);
  try
    Source.Add(TEhgkPage.Create(Nil));
    Source[0].Value := 1;

    PageContainer.Load(Source);

    AssertEquals('Container name must be preserved after load',
      'PageContainer1', PageContainer.Name);
    AssertEquals('Container class must be TEhgkPageNavigatableContainer',
      'TEhgkPageNavigatableContainer', PageContainer.ClassName);
  finally
    Source[0].Free;
    Source.Free;
  end;
end;

procedure TEhgkPageNavigatableContainerTestCase.TestLoadDoesNotFireDeleteEvents;
var
  Source: TEhgkPageList;
begin
  PageContainer.AddPage;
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

initialization

  RegisterTest(TEhgkPageNavigatableContainerTestCase);

end.

