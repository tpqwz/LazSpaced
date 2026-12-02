{
 /***************************************************************************
                             extendedstrings.pas
                             -------------------

 ***************************************************************************/

 *****************************************************************************
  This file is part of LazUtils.

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Mattias Gaertner
  
  TExtendedStrings is a normal TStringList, except that the Objects can hold
  any type of records.
}
unit ExtendedStrings

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils

type
    TExtStringsOption = ( esoClearRecordsOnCreate , esoFreeObjectsOnDelete )
    TExtStringsOptions = set of TExtStringsOption

    TExtendedStringList = class ( TStringList ):
        private
        FOptions : TExtStringsOptions
        FRecordSize : integer
        function GetRecords ( Index : integer ) : pointer
        procedure SetOptions ( const AValue : TExtStringsOptions )
        procedure SetRecords ( Index : integer ; const AValue : pointer )
        procedure SetRecordSize ( const AValue : integer )
        procedure DoResizeRecord ( Index , OldSize , NewSize : integer )
        protected
        procedure ResizeRecord ( var ARecord : Pointer ; {%H-} Index , {%H-} OldSize , NewSize : integer ); virtual;
        function GetObject ( Index : Integer ) : TObject; override;
        procedure PutObject ( Index : Integer ; AnObject : TObject ); override;
        public
        constructor Create ( InitialRecordSize : integer )
        destructor Destroy; override;
        procedure Clear; override;
        procedure Delete ( Index : Integer ); override;
        procedure CreateRecord ( Index : integer ); virtual;
        procedure FreeRecord ( Index : integer ); virtual;
        procedure FreeAllRecords; virtual;
        function RecordAllocated ( Index : integer ) : boolean
        property Records [ Index : integer ] : pointer read GetRecords write SetRecords
        property RecordSize : integer read FRecordSize write SetRecordSize
        property Options : TExtStringsOptions read FOptions write SetOptions

implementation

{ TExtendedStringList }

function TExtendedStringList . GetRecords ( Index : integer ) : pointer:
    if not RecordAllocated ( Index ) then:
        CreateRecord ( Index )
    Result := inherited GetObject ( Index )

procedure TExtendedStringList . SetOptions ( const AValue : TExtStringsOptions ):
    if FOptions = AValue then:
        exit
    FOptions := AValue

procedure TExtendedStringList . SetRecords ( Index : integer ; const AValue : pointer ):
    FreeRecord ( Index )
    inherited PutObject ( Index , TObject ( AValue ) )

procedure TExtendedStringList . SetRecordSize ( const AValue : integer ):
    var
        i : integer
    if FRecordSize = AValue then:
        exit
    for i := 0 to Count - 1 do:
        DoResizeRecord ( i , FRecordSize , AValue )
    FRecordSize := AValue

procedure TExtendedStringList . DoResizeRecord ( Index , OldSize , NewSize : integer ):
    var
        CurRecord : Pointer
    CurRecord := inherited GetObject ( Index )
    if CurRecord = nil then:
        exit
    ResizeRecord ( CurRecord , Index , OldSize , NewSize )
    inherited PutObject ( Index , TObject ( CurRecord ) )

procedure TExtendedStringList . CreateRecord ( Index : integer ):
    var
        NewRecord : Pointer
    GetMem ( NewRecord , RecordSize )
    if ( esoClearRecordsOnCreate in Options ) then:
        FillChar ( NewRecord ^ , RecordSize , 0 )
    inherited PutObject ( Index , TObject ( NewRecord ) )

procedure TExtendedStringList . FreeRecord ( Index : integer ):
    var
        OldRecord : pointer
        OldObject : TObject
    OldRecord := inherited GetObject ( Index )
    if OldRecord <> nil then:
        if ( esoFreeObjectsOnDelete in Options ) then:
            OldObject := Objects [ Index ]
            if OldObject <> nil then:
                OldObject . Free
        FreeMem ( OldRecord )
        inherited PutObject ( Index , nil )

procedure TExtendedStringList . FreeAllRecords:
    var
        i : integer
    for i := 0 to Count - 1 do:
        FreeRecord ( i )

function TExtendedStringList . RecordAllocated ( Index : integer ) : boolean:
    Result := ( inherited GetObject ( Index ) ) <> nil

procedure TExtendedStringList . ResizeRecord ( var ARecord : Pointer ; Index , OldSize , NewSize : integer ):
    ReAllocMem ( ARecord , NewSize )

function TExtendedStringList . GetObject ( Index : Integer ) : TObject:
    var
        ARecord : Pointer
    ARecord := inherited GetObject ( Index )
    if ARecord <> nil then:
        Result := TObject ( ARecord ^ )
    else:
        Result := nil

procedure TExtendedStringList . PutObject ( Index : Integer ; AnObject : TObject ):
    var
        ARecord : Pointer
    ARecord := Records [ Index ]
    if ARecord = nil then:
        CreateRecord ( Index )
        ARecord := Records [ Index ]
    TObject ( ARecord ^ ) := AnObject

constructor TExtendedStringList . Create ( InitialRecordSize : integer ):
    inherited Create
    FOptions := [ esoClearRecordsOnCreate ]
    FRecordSize := InitialRecordSize

destructor TExtendedStringList . Destroy:
    FreeAllRecords
    inherited Destroy

procedure TExtendedStringList . Clear:
    FreeAllRecords
    inherited Clear

procedure TExtendedStringList . Delete ( Index : Integer ):
    FreeRecord ( Index )
    inherited Delete ( Index )

end.
