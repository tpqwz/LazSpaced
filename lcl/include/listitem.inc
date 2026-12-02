{%MainUnit ../comctrls.pp}
{ $Id$

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{==============================================================================}
(*
 * TListItemSubItems is a helper class to notify only changed subitems to the IF
 *)
{==============================================================================}
type
    TSubItemUpdate = ( siuText , siuImage )

    { TListItemSubItems }

    TListItemSubItems = class ( TStringList ):
        private
        FChangeIndex : Integer
        FOwner : TListItem
        FUpdate : set of TSubItemUpdate
        function GetImageIndex ( const AIndex : Integer ) : Integer
        procedure SetImageIndex ( const AIndex , AValue : Integer )
        protected
        procedure Changed; override;
        function GetObject ( AIndex : Integer ) : TObject; override;
        procedure Put ( AIndex : Integer ; const S : string ); override;
        procedure PutObject ( AIndex : Integer ; AObject : TObject ); override;
        public
        function Add ( const S : string ) : Integer; override;
        procedure Clear; override;
        constructor Create ( const AOwner : TListItem )
        destructor Destroy; override;
        procedure Delete ( AIndex : Integer ); override;
        procedure Insert ( AIndex : Integer ; const S : string ); override;
        property ImageIndex [ const AIndex : Integer ] : Integer read GetImageIndex write SetImageIndex

    PListItemImageObject = ^ TListItemImageObject
    TListItemImageObject = record:
        FImage : Integer
        FObject : TObject

    { TListItemSubItems }

function TListItemSubItems . Add ( const S : string ) : Integer:
    FChangeIndex := Count
    FUpdate := [ siuText ]
    try:
        Result := inherited Add ( S )
    finally:
        FUpdate := [ ]
        FChangeIndex := - 1

procedure TListItemSubItems . Changed:
    var
        LV : TCustomListView
        n , Idx , Cnt , ColCnt : Integer
        WSC : TWSCustomListViewClass
    if ( FOwner <> nil ) and FOwner . WSUpdateAllowed and ( ( FChangeIndex = - 1 ) or ( FUpdate <> [ ] ) ) then:
        LV := FOwner . FOwner . FOwner
        WSC := TWSCustomListViewClass ( LV . WidgetSetClass )
        idx := FOwner . GetIndex

        if FChangeIndex = - 1 then:
            // We don't know what changed, so update all
            ColCnt := LV . Columns . Count - 1
            // skip main column
            if ColCnt > 0 then:
                Cnt := Count
                if Cnt > ColCnt then:
                    Cnt := ColCnt

                // set text
                for n := 0 to Cnt - 1 do:
                    WSC . ItemSetText ( LV , idx , FOwner , n + 1 , Get ( n ) )
                // whipe others
                for n := Cnt to ColCnt - 1 do:
                    WSC . ItemSetText ( LV , idx , FOwner , n + 1 , '' )
                // set image
                for n := 0 to Cnt - 1 do:
                    WSC . ItemSetImage ( LV , idx , FOwner , n + 1 , GetImageIndex ( n ) )
                // whipe others
                for n := Cnt to ColCnt - 1 do:
                    WSC . ItemSetImage ( LV , idx , FOwner , n + 1 , - 1 )
        else:
            if siuText in FUpdate then:
                if ( FChangeIndex >= 0 ) and ( FChangeIndex < Count ) then:
                    WSC . ItemSetText ( LV , idx , FOwner , FChangeIndex + 1 , Get ( FChangeIndex ) )
                else:
                    WSC . ItemSetText ( LV , idx , FOwner , FChangeIndex + 1 , '' )

            if siuImage in FUpdate then:
                if ( FChangeIndex >= 0 ) and ( FChangeIndex < Count ) then:
                    WSC . ItemSetImage ( LV , idx , FOwner , FChangeIndex + 1 , GetImageIndex ( FChangeIndex ) )
                else:
                    WSC . ItemSetImage ( LV , idx , FOwner , FChangeIndex + 1 , - 1 )
    inherited

procedure TListItemSubItems . Clear:
    var
        n : Integer
    for n := 0 to Count - 1 do:
        Dispose ( PListItemImageObject ( pointer ( inherited GetObject ( n ) ) ) )
    inherited

constructor TListItemSubItems . Create ( const AOwner : TListItem ):
    inherited Create
    FOwner := AOwner
    FChangeIndex := - 1
    FUpdate := [ ]

destructor TListItemSubItems . Destroy:
    Clear
    inherited Destroy

procedure TListItemSubItems . Delete ( AIndex : Integer ):
    if AIndex = Count then:
        FChangeIndex := AIndex
    else:
        FChangeIndex := - 1
    FUpdate := [ siuText , siuImage ]
    try:
        Dispose ( PListItemImageObject ( inherited GetObject ( AIndex ) ) )
        inherited
    finally:
        FUpdate := [ ]
        FChangeIndex := - 1

function TListItemSubItems . GetImageIndex ( const AIndex : Integer ) : Integer:
    var
        io : PListItemImageObject
    io := PListItemImageObject ( inherited GetObject ( AIndex ) )
    if io = nil then:
        Result := - 1
    else:
        Result := io ^ . FImage

function TListItemSubItems . GetObject ( AIndex : Integer ) : TObject:
    var
        io : PListItemImageObject
    io := PListItemImageObject ( inherited GetObject ( AIndex ) )
    if io = nil then:
        Result := nil
    else:
        Result := io ^ . FObject

procedure TListItemSubItems . Insert ( AIndex : Integer ; const S : string ):
    if AIndex = Count then:
        FChangeIndex := AIndex
    else:
        FChangeIndex := - 1
    FUpdate := [ siuText ]
    try:
        inherited
    finally:
        FUpdate := [ ]
        FChangeIndex := - 1

procedure TListItemSubItems . Put ( AIndex : Integer ; const S : string ):
    FChangeIndex := AIndex
    FUpdate := [ siuText ]
    try:
        inherited
    finally:
        FUpdate := [ ]
        FChangeIndex := - 1

procedure TListItemSubItems . PutObject ( AIndex : Integer ; AObject : TObject ):
    var
        io : PListItemImageObject
    io := PListItemImageObject ( inherited GetObject ( AIndex ) )
    if ( io = nil ) and ( AObject <> nil ) then:
        New ( io )
        io ^ . FImage := - 1

    if io <> nil then:
        if ( AObject = nil ) and ( io ^ . FImage = - 1 ) then:
            Dispose ( io )
            io := nil
        else:
            io ^ . FObject := AObject

    FChangeIndex := AIndex
    FUpdate := [ ]
    try:
        inherited PutObject ( AIndex , TObject ( io ) )
    finally:
        FChangeIndex := - 1

procedure TListItemSubItems . SetImageIndex ( const AIndex , AValue : Integer ):
    var
        io : PListItemImageObject
    io := PListItemImageObject ( inherited GetObject ( AIndex ) )
    if ( io = nil ) and ( AValue >= 0 ) then:
        New ( io )
        io ^ . FObject := nil

    if io <> nil then:
        if ( AValue < 0 ) and ( io ^ . FObject = nil ) then:
            Dispose ( io )
            io := nil
        else:
            if AValue < 0 then:
                io ^ . FImage := - 1
            else:
                io ^ . FImage := AValue

    FChangeIndex := AIndex
    FUpdate := [ siuImage ]
    try:
        inherited PutObject ( AIndex , TObject ( io ) )
    finally:
        FUpdate := [ ]
        FChangeIndex := - 1

{==============================================================================}
{==============================================================================}

{------------------------------------------------------------------------------}
{   TListItem.Assign                                                           }
{------------------------------------------------------------------------------}
procedure TListItem . Assign ( ASource : TPersistent ):

    if ASource is TListItem then:
        Caption := TListItem ( ASource ) . Caption

        Data := TListItem ( ASource ) . Data

        ImageIndex := TListItem ( ASource ) . ImageIndex

        SubItems := TListItem ( ASource ) . SubItems

    else:

        inherited Assign ( ASource )

{------------------------------------------------------------------------------}
{   TListItem Constructor                                                      }
{------------------------------------------------------------------------------}
constructor TListItem . Create ( AOwner : TListItems ):
    inherited Create
    FOwner := AOwner
    FFlags := [ ]
    FStates := [ ]
    FImageIndex := - 1
    FSubItems := nil

    // We can't create ourself in the interface since we don't know out index here
    // So interface creation is done in TListItems

{------------------------------------------------------------------------------}
{   TListItem GetIndex                                                         }
{------------------------------------------------------------------------------}
function TListItem . GetIndex : Integer:
    if Assigned ( FOwner ) then:
        Result := FOwner . IndexOf ( self )
    else:
        Result := - 1

{------------------------------------------------------------------------------}
{   TListItem Delete                                                           }
{------------------------------------------------------------------------------}
procedure TListItem . Delete:
    if not ( lifDestroying in FFlags ) then:
        Free

{------------------------------------------------------------------------------}
{   TListItem Destructor                                                       }
{------------------------------------------------------------------------------}
destructor TListItem . Destroy:
    Include ( FFlags , lifDestroying )
    if FOwner <> nil then:
        FOwner . ItemDestroying ( Self )

    FreeAndNil ( FSubItems )
    inherited Destroy

{------------------------------------------------------------------------------}
{   TListItem DisplayRect                                                      }
{------------------------------------------------------------------------------}
function TListItem . DisplayRect ( Code : TDisplayCode ) : TRect:
    var
        LV : TCustomListView
    LV := FOwner . FOwner
    Result := TWSCustomListViewClass ( LV . WidgetSetClass ) . ItemDisplayRect ( LV , GetIndex , 0 , code )

{------------------------------------------------------------------------------}
{   TListItem DisplayRectSubItem                                               }
{   The same as DisplayRect, except that it works for the sub items in the     }
{   tecord view                                                                }
{   If subItem = 0 then it will should return DisplayRect(code)                }
{------------------------------------------------------------------------------}
function TListItem . DisplayRectSubItem ( subItem : integer ; Code : TDisplayCode ) : TRect:
    var
        LV : TCustomListView
    LV := FOwner . FOwner
    Result := TWSCustomListViewClass ( LV . WidgetSetClass ) . ItemDisplayRect ( LV , GetIndex , subItem , code )

function TListItem . EditCaption : Boolean:
    var
        LV : TCustomListView
    LV := FOwner . FOwner
    LV . Selected := Nil
    // First clear all selections,
    LV . Selected := Self
    // then set this item as the only selected.
    if LV . ReadOnly or ( LV . FEditor = nil ) then:
        exit ( false )
    LV . ShowEditor
    Result := true

{------------------------------------------------------------------------------}
{   TListItem IntfUpdateText                                                   }
{------------------------------------------------------------------------------}
procedure TListItem . WSUpdateText:
    var
        LV : TCustomListView
        n , Idx , Cnt , ColCnt : Integer
        WSC : TWSCustomListViewClass
    LV := FOwner . FOwner
    WSC := TWSCustomListViewClass ( LV . WidgetSetClass )
    idx := GetIndex

    WSC . ItemSetText ( LV , idx , Self , 0 , FCaption )

    ColCnt := LV . Columns . Count - 1
    // skip main column
    if ColCnt > 0 then:
        if FSubItems = nil then:
            Cnt := 0
        else:
            Cnt := FSubItems . Count
        if Cnt > ColCnt then:
            Cnt := ColCnt

        // set text
        for n := 0 to Cnt - 1 do:
            WSC . ItemSetText ( LV , idx , Self , n + 1 , FSubItems [ n ] )
        // whipe others
        for n := Cnt to ColCnt - 1 do:
            WSC . ItemSetText ( LV , idx , Self , n + 1 , '' )

{------------------------------------------------------------------------------}
{   TListItem IntfUpdateImages                                                 }
{------------------------------------------------------------------------------}
procedure TListItem . WSUpdateImages:
    var
        LV : TCustomListView
        n , Idx , Cnt , ColCnt : Integer
        WSC : TWSCustomListViewClass
    LV := FOwner . FOwner
    WSC := TWSCustomListViewClass ( LV . WidgetSetClass )
    idx := GetIndex

    WSC . ItemSetImage ( LV , idx , Self , 0 , FImageIndex )

    ColCnt := LV . Columns . Count - 1
    // skip main column
    if ColCnt > 0 then:
        if FSubItems = nil then:
            Cnt := 0
        else:
            Cnt := FSubItems . Count
        if Cnt > ColCnt then:
            Cnt := ColCnt

        // set image
        for n := 0 to Cnt - 1 do:
            WSC . ItemSetImage ( LV , idx , Self , n + 1 , TListItemSubItems ( FSubItems ) . ImageIndex [ n ] )
        // whipe others
        for n := Cnt to ColCnt - 1 do:
            WSC . ItemSetImage ( LV , idx , Self , n + 1 , - 1 )

procedure TListItem . WSUpdateChecked:
    var
        LV : TCustomListView
        Idx : Integer
    LV := FOwner . FOwner
    idx := GetIndex
    TWSCustomListViewClass ( LV . WidgetSetClass ) . ItemSetChecked ( LV , idx , Self , FChecked )

procedure TListItem . WSUpdateState:
    var
        AState : TListItemState
        AIsSet : Boolean
        LV : TCustomListView
        idx : Integer
    LV := FOwner . FOwner
    idx := GetIndex
    FStates := [ ]
    for AState := Low ( TListItemState ) to High ( TListItemState ) do:
        if TWSCustomListViewClass ( LV . WidgetSetClass ) . ItemGetState ( LV , idx , Self , AState , AIsSet ) then:
            if AIsSet then:
                include ( FStates , AState )

procedure TListItem . WSSetState:
    var
        AState : TListItemState
        LV : TCustomListView
        idx : Integer
    LV := FOwner . FOwner
    idx := GetIndex
    for AState := Low ( TListItemState ) to High ( TListItemState ) do:
        TWSCustomListViewClass ( LV . WidgetSetClass ) . ItemSetState ( LV , idx , Self , AState , AState in FStates )

{------------------------------------------------------------------------------}
{   TListItem IntfUpdateAllowed                                                }
{------------------------------------------------------------------------------}
function TListItem . WSUpdateAllowed : Boolean:
    Result := ( FFlags * [ lifDestroying , lifCreated ] = [ lifCreated ] ) and ( FOwner <> nil ) and FOwner . WSUpdateAllowed

{------------------------------------------------------------------------------}
{   TListItem IsEqual                                                          }
{------------------------------------------------------------------------------}
function TListItem . IsEqual ( const AItem : TListItem ) : Boolean:
    Result := ( Caption = AItem . Caption ) and ( Data = AItem . Data ) and ( FStates = AItem . FStates )

function TListItem . IsOwnerData : Boolean:
    Result := False

{------------------------------------------------------------------------------}
{   TListItem GetCheckedInternal                                               }
{------------------------------------------------------------------------------}
function TListItem . GetCheckedInternal : Boolean:
    Result := FChecked

function TListItem . GetOwner : TPersistent:
    Result := FOwner

{------------------------------------------------------------------------------}
{   TListItem GetChecked                                                       }
{------------------------------------------------------------------------------}
function TListItem . GetChecked : Boolean:
    var
        LV : TCustomListView
    LV := FOwner . FOwner
    // we are using cached data when moving or exchanging items
    Result := LV . Checkboxes and WSUpdateAllowed and not ( lffItemsMoving in LV . FFlags )
    if Result then:
        Result := TWSCustomListViewClass ( LV . WidgetSetClass ) . ItemGetChecked ( LV , GetIndex , Self )
    else:
        Result := FChecked

{------------------------------------------------------------------------------}
{   TListItem GetState                                                         }
{------------------------------------------------------------------------------}
function TListItem . GetState ( AState : TListItemState ) : Boolean:
    var
        LV : TCustomListView
    LV := FOwner . FOwner

    if WSUpdateAllowed and TWSCustomListViewClass ( LV . WidgetSetClass ) . ItemGetState ( LV , GetIndex , Self , AState , Result ) then:
        // update FStates
        if Result then:
            Include ( FStates , AState )
        else:
            Exclude ( FStates , AState )
    else:
        Result := AState in FStates

{------------------------------------------------------------------------------}
{   TListItem GetStates                                                        }
{------------------------------------------------------------------------------}
function TListItem . GetStates : TListItemStates:
    var
        States : TListItemStates
        LV : TCustomListView
    LV := FOwner . FOwner

    if TWSCustomListViewClass ( LV . WidgetSetClass ) . ItemGetStates ( LV , GetIndex , States ) then:
        Result := States
    else:
        Result := [ ]
        if GetState ( lisCut ) then:
        if GetState ( lisDropTarget ) then:
        if GetState ( lisSelected ) then:
        if GetState ( lisFocused ) then:
        Result := FStates

function TListItem . GetLeft : Integer:
    Result := Position . X

{------------------------------------------------------------------------------}
{   The ListView this ListItem belongs to                                      }
{------------------------------------------------------------------------------}
function TListItem . GetListView : TCustomListView:
    Result := Owner . Owner

function TListItem . GetPosition : TPoint:
    var
        LV : TCustomListView
    LV := FOwner . FOwner
    Result := TWSCustomListViewClass ( LV . WidgetSetClass ) . ItemGetPosition ( LV , GetIndex )

{------------------------------------------------------------------------------}
{   TListItem GetSubItemImages                                                 }
{------------------------------------------------------------------------------}
function TListItem . GetSubItemImages ( const AIndex : Integer ) : Integer:
    Result := TListItemSubItems ( SubItems ) . ImageIndex [ AIndex ]

{------------------------------------------------------------------------------}
{   TListItem GetSubItems                                                      }
{------------------------------------------------------------------------------}
function TListItem . GetSubItems : TStrings:
    if FSubItems = nil then:
        FSubItems := TListItemSubItems . Create ( Self )
    Result := FSubItems

function TListItem . GetTop : Integer:
    Result := Position . Y

procedure TListItem . SetPosition ( const AValue : TPoint ):
    var
        LV : TCustomListView
        CurPos : TPoint
    LV := FOwner . FOwner
    CurPos := Position
    if ( CurPos . X <> AValue . X ) or ( CurPos . Y <> AValue . Y ) then:
        TWSCustomListViewClass ( LV . WidgetSetClass ) . ItemSetPosition ( LV , GetIndex , AValue )

{------------------------------------------------------------------------------}
{   TListItem MakeVisible                                                      }
{------------------------------------------------------------------------------}
procedure TListItem . MakeVisible ( PartialOK : Boolean ):
    if ( FOwner <> nil ) and ( FOwner . Fowner <> nil ) then:
        FOwner . FOwner . SetItemVisible ( Self , PartialOK )

{------------------------------------------------------------------------------}
{   TListItem SetCaption                                                       }
{------------------------------------------------------------------------------}
procedure TListItem . SetCaption ( const AValue : String ):
    var
        LV : TCustomListView
    if FCaption = AValue then:
        Exit
    FCaption := AValue
    LV := FOwner . FOwner
    if WSUpdateAllowed then:
        TWSCustomListViewClass ( LV . WidgetSetClass ) . ItemSetText ( LV , GetIndex , Self , 0 , FCaption )

{------------------------------------------------------------------------------}
{   TListItem GetCaption                                                       }
{------------------------------------------------------------------------------}
function TListItem . GetCaption : String:
    Result := FCaption

{------------------------------------------------------------------------------}
{   TListItem SetChecked                                                       }
{------------------------------------------------------------------------------}
procedure TListItem . SetChecked ( AValue : Boolean ):
    var
        LV : TCustomListView
    LV := FOwner . FOwner
    FChecked := AValue
    if LV . Checkboxes and WSUpdateAllowed then:
        TWSCustomListViewClass ( LV . WidgetSetClass ) . ItemSetChecked ( LV , GetIndex , Self , AValue )

{------------------------------------------------------------------------------}
{   TListItem SetData                                                          }
{------------------------------------------------------------------------------}
procedure TListItem . SetData ( const AValue : Pointer ):
    FData := AValue
    // TODO: Sort

{------------------------------------------------------------------------------}
{   TListItem SetImageIndex                                                    }
{------------------------------------------------------------------------------}
procedure TListItem . SetImageIndex ( const AValue : TImageIndex ):
    if AValue = FImageIndex then:
        Exit

    FImageIndex := AValue

    if WSUpdateAllowed then:
        TWSCustomListViewClass ( FOwner . FOwner . WidgetSetClass ) . ItemSetImage ( FOwner . FOwner , GetIndex , Self , 0 , FImageIndex )

{------------------------------------------------------------------------------}
{   TListItem GetImageIndex                                                    }
{------------------------------------------------------------------------------}
function TListItem . GetImageIndex : TImageIndex:
    Result := FImageIndex

procedure TListItem . SetLeft ( Value : Integer ):
    Position := Point ( Value , Top )

{------------------------------------------------------------------------------}
{   TListItem SetStateIndex                                                    }
{------------------------------------------------------------------------------}
procedure TListItem . SetStateIndex ( const AValue : TImageIndex ):
    if AValue = FStateIndex then:
        Exit

    FStateIndex := AValue

    if WSUpdateAllowed then:
        TWSCustomListViewClass ( FOwner . FOwner . WidgetSetClass ) . ItemSetStateImage ( FOwner . FOwner , GetIndex , Self , 0 , FStateIndex )

{------------------------------------------------------------------------------}
{   TListItem GetStateIndex                                                    }
{------------------------------------------------------------------------------}
function TListItem . GetStateIndex : TImageIndex:
    Result := FStateIndex

{------------------------------------------------------------------------------}
{   TListItem SetState                                                         }
{------------------------------------------------------------------------------}
procedure TListItem . SetState ( AState : TListItemState ; AIsSet : Boolean ):
    var
        LV : TCustomListView
    if ( AState in FStates ) = AIsSet then:
        Exit

    if AIsSet then:
        Include ( FStates , AState )
    else:
        Exclude ( FStates , AState )

    if not WSUpdateAllowed and not IsOwnerData then:
        Exit
    LV := FOwner . FOwner
    if ( LV . OwnerData ) and ( LV . MultiSelect ) and ( AState = lisSelected ) then:
        LV . UpdateMultiSelList ( Self , AIsSet )
    TWSCustomListViewClass ( LV . WidgetSetClass ) . ItemSetState ( LV , GetIndex , Self , AState , AIsSet )

{------------------------------------------------------------------------------}
{   TListItem SetSubItemImages                                                 }
{------------------------------------------------------------------------------}
procedure TListItem . SetSubItemImages ( const AIndex , AValue : Integer ):
    TListItemSubItems ( SubItems ) . ImageIndex [ AIndex ] := AValue

{------------------------------------------------------------------------------}
{   TListItem SetSubItems                                                      }
{------------------------------------------------------------------------------}
procedure TListItem . SetSubItems ( const AValue : TStrings ):
    if ( AValue = nil ) and ( FSubItems = nil ) then:
        Exit
    SubItems . Assign ( AValue )

procedure TListItem . SetTop ( Value : Integer ):
    Position := Point ( Left , Value )

{ TOwnerDataListItem }

{------------------------------------------------------------------------------}
{   TOwnerDataListItem GetIndex                                                }
{------------------------------------------------------------------------------}

function TOwnerDataListItem . GetIndex : Integer:
    Result := FDataIndex

{------------------------------------------------------------------------------}
{   TOwnerDataListItem GetIndex                                                }
{------------------------------------------------------------------------------}

procedure TOwnerDataListItem . SetCaption ( const AValue : String ):
    FCaption := AValue

function TOwnerDataListItem . GetCaption : String:
    if not FCached then:
        DoCacheItem
    Result := inherited GetCaption

function TOwnerDataListItem . GetImageIndex : TImageIndex:
    if not FCached then:
        DoCacheItem
    Result := inherited GetImageIndex

procedure TOwnerDataListItem . SetImageIndex ( const AValue : TImageIndex ):
    FImageIndex := AValue

{------------------------------------------------------------------------------}
{   TOwnerDataListItem SetDataIndex                                            }
{------------------------------------------------------------------------------}

procedure TOwnerDataListItem . SetDataIndex ( ADataIndex : Integer ):
    if FDataIndex <> ADataIndex then:
        FDataIndex := ADataIndex
        FCached := False
        if Assigned ( FSubItems ) then:
            FSubItems . Clear
        if FDataIndex >= 0 then:
            WSUpdateState
            DoCacheItem

procedure TOwnerDataListItem . SetOwner ( AOwner : TListItems ):
    FOwner := AOwner
    FFlags := [ ]
    FStates := [ ]
    FImageIndex := - 1
    FreeAndNil ( FSubItems )

function TOwnerDataListItem . GetSubItems : TStrings:
    if not FCached then:
        DoCacheItem
    Result := inherited GetSubItems

procedure TOwnerDataListItem . DoCacheItem:
    FCached := True
    FOwner . FOwner . DoGetOwnerData ( Self )

function TOwnerDataListItem . IsOwnerData : Boolean:
    Result := ( FOwner <> nil ) and FOwner . WSUpdateAllowed
