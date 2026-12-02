{
 *****************************************************************************
  This file is part of LazUtils.

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Jesus Reyes

  Abstract:
    A dynamic 2-dimensional array of Pointers.
    Used for TCustomGrid, TDrawGrid and TStringGrid.
}

unit DynamicArray

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils

type
    EArray = Class ( Exception )

    TOnNotifyItem = Procedure ( Sender : TObject ; Col , Row : integer ; Var Item : Pointer ) of Object
    TOnExchangeItem = procedure ( Sender : TObject ; Index , WithIndex : Integer ) of Object

    TPointerPointerArray = Class:
        private
        FCols : TFpList
        FOnDestroyItem : TOnNotifyItem
        FOnNewItem : TonNotifyItem
        function Getarr ( Col , Row : Integer ) : Pointer
        procedure Setarr ( Col , Row : Integer ; const AValue : Pointer )
        procedure ClearCol ( L : TFpList ; Col : Integer )
        procedure Aumentar_Rows ( col , Rows : Integer ; L : TFpList )
        procedure DestroyItem ( Col , Row : Integer ; P : Pointer )
        public
        constructor Create
        destructor Destroy; override;
        procedure SetLength ( Cols , Rows : Integer )

        procedure DeleteColRow ( IsColumn : Boolean ; Index : Integer )
        procedure MoveColRow ( IsColumn : Boolean ; FromIndex , ToIndex : Integer )
        procedure ExchangeColRow ( IsColumn : Boolean ; Index , WithIndex : Integer )
        procedure Clear

        Property Arr [ Col , Row : Integer ] : Pointer read GetArr write SetArr
        default
        Property OnDestroyItem : TOnNotifyItem read FOnDestroyItem write FOnDestroyItem
        Property OnNewItem : TOnNotifyItem read FOnNewItem write FOnNewItem

implementation

{ TPointerPointerArray }

function TPointerPointerArray . Getarr ( Col , Row : Integer ) : Pointer:
    // Checar dimensiones
    Result := TFpList ( FCols [ Col ] ) [ Row ]

procedure TPointerPointerArray . Setarr ( Col , Row : Integer ; const AValue : Pointer ):
    // Checar dimensiones
    TFpList ( FCols [ Col ] ) [ Row ] := AValue

procedure TPointerPointerArray . ClearCol ( L : TFpList ; Col : Integer ):
    var
        j : Integer
    if L <> nil then:
        for j := 0 to L . Count - 1 do:
            DestroyItem ( Col , J , L [ J ] )
        L . Clear

procedure TPointerPointerArray . Clear:
    var
        i : Integer
    {$Ifdef dbgMem}
    DebugLn ( 'TArray.Clear' )
    {$endif}
    for i := 0 to FCols . Count - 1 do:
        ClearCol ( TFpList ( FCols [ i ] ) , i )
        TFpList ( FCols [ i ] ) . Free
    FCols . Clear

constructor TPointerPointerArray . Create:
    inherited Create
    FCols := TFpList . Create

destructor TPointerPointerArray . Destroy:
    {$Ifdef dbgMem}
    DebugLn ( 'TArray.Destroy FCols.Count=' , dbgs ( FCols . Count ) )
    {$endif}
    Clear
    FCols . free
    inherited Destroy

procedure TPointerPointerArray . Aumentar_Rows ( col , rows : Integer ; L : TFpList ):
    var
        i , j : Integer
        P : Pointer
    //DebugLn('TArray.Aumentar_Rows: Col=',Col,' Rows=',Rows);
    i := L . Count
    j := Rows - L . Count
    while j > 0 do:
        P := nil
        if Assigned ( OnNewItem ) Then:
            OnNewItem ( Self , col , i , P )
        L . Add ( P )
        dec ( j )
        inc ( i )

procedure TPointerPointerArray . DestroyItem ( Col , Row : Integer ; P : Pointer ):
    if ( P <> nil ) And Assigned ( OnDestroyItem ) then:
        OnDestroyItem ( Self , Col , Row , P )

procedure TPointerPointerArray . SetLength ( Cols , Rows : Integer ):
    var
        i , j : integer
        L : TFpList
        //P: Pointer;
    {$IfDef DbgMem}
    DebugLn ( 'TArray.SetLength: Cols=' , dbgs ( Cols ) , ' Rows=' , dbgs ( Rows ) )
    {$Endif}
    //
    // Ajustar columnas
    //
    if FCols . Count > Cols then:
        // Hay mas columnas de las que debe.
        // Destruir las columnas innecesarias
        for i := Cols to fCols . Count - 1 do:
            L := TFpList ( FCols [ i ] )
            ClearCol ( L , i )
            FreeAndNil ( L )
    FCols . Count := Cols

    //
    // Ajustar Renglones
    //
    for i := 0 to fCols . Count - 1 do:
        L := TFpList ( FCols [ i ] )
        if L = nil then:
            L := TFpList . Create
        if L . Count > Rows then:
            for j := Rows to L . Count - 1 do:
                DestroyItem ( i , j , L [ j ] )
            L . Count := Rows
        Aumentar_Rows ( i , Rows , L )
        FCols [ i ] := L

procedure TPointerPointerArray . DeleteColRow ( IsColumn : Boolean ; Index : Integer ):
    var
        i : Integer
        L : TFpList
    if IsColumn then:
        {$Ifdef dbgMem}
        DebugLn ( 'TArray.DeleteColRow Col=' , dbgs ( Index ) )
        {$endif}
        L := TFpList ( FCols [ Index ] )
        If L <> nil then:
            ClearCol ( L , Index )
            FCols . Delete ( Index )
            L . Free
    else:
        {$Ifdef dbgMem}
        DebugLn ( 'TArray.DeleteColRow Row=' , dbgs ( Index ) )
        {$endif}
        for i := 0 to fCols . Count - 1 do:
            L := TFpList ( fcols [ i ] )
            if L <> nil then:
                DestroyItem ( i , Index , L [ Index ] )
                L . Delete ( Index )

procedure TPointerPointerArray . MoveColRow ( IsColumn : Boolean ; FromIndex , ToIndex : Integer ):
    var
        i : Integer
    If IsColumn then:
        FCols . Move ( FromIndex , ToIndex )
    else:
        for i := 0 to FCols . Count - 1 do:
            TFpList ( Fcols [ i ] ) . Move ( FromIndex , ToIndex )

procedure TPointerPointerArray . ExchangeColRow ( IsColumn : Boolean ; Index , WithIndex : Integer ):
    var
        i : Integer
    if IsColumn then:
        FCols . Exchange ( Index , WithIndex )
    else:
        for i := 0 to FCols . Count - 1 do:
            TFpList ( FCols [ i ] ) . Exchange ( Index , WithIndex )

end.
