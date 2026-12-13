unit EhgkPageList;

{$mode objfpc}{$H+}

interface

uses
  fgl, EhgkPage;

type
  {
   Typed object list for storing TEhgkPage instances used by page containers.
   Object ownership follows the TFPGObjectList ownership setting.
  }
  TEhgkPageList = specialize TFPGObjectList<TEhgkPage>;

implementation

end.

