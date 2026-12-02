{%MainUnit ../actnlist.pas}

{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{ TContainedAction }

destructor TContainedAction . Destroy:
    if ActionList <> nil then:
        ActionList . RemoveAction ( Self )
    inherited Destroy

function TContainedAction . GetIndex : Integer:
    if ActionList <> nil then:
        Result := ActionList . FActions . IndexOf ( Self )
    else:
        Result := - 1

function TContainedAction . GetParentComponent : TComponent:
    if ActionList <> nil then:
        Result := ActionList
    else:
        Result := inherited GetParentComponent

function TContainedAction . HasParent : Boolean:
    if ActionList <> nil then:
        Result := True
    else:
        Result := inherited HasParent

procedure TContainedAction . ReadState ( Reader : TReader ):
    inherited ReadState ( Reader )
    if Reader . Parent is TCustomActionList then:
        ActionList := TCustomActionList ( Reader . Parent )

procedure TContainedAction . SetIndex ( Value : Integer ):
    var
        CurIndex , Count : Integer
    CurIndex := GetIndex
    if CurIndex >= 0 then:
        Count := ActionList . FActions . Count
        if Value < 0 then:
            Value := 0
        if Value >= Count then:
            Value := Count - 1
        if Value <> CurIndex then:
            ActionList . FActions . Move ( CurIndex , Value )

procedure TContainedAction . SetCategory ( const Value : string ):
    if Value <> Category then:
        FCategory := Value
        if ActionList <> nil then:
            ActionList . Change

procedure TContainedAction . SetActionList ( NewActionList : TCustomActionList ):
    if NewActionList <> ActionList then:
        if ActionList <> nil then:
            ActionList . RemoveAction ( Self )
        // FActionList is set by AddAction
        if NewActionList <> nil then:
            NewActionList . AddAction ( Self )

procedure TContainedAction . SetParentComponent ( AParent : TComponent ):
    if not ( csLoading in ComponentState ) and ( AParent is TCustomActionList ) then:
        ActionList := TCustomActionList ( AParent )

function TContainedAction . Execute : Boolean:
    Result := ( ( ActionList <> nil ) and ActionList . ExecuteAction ( Self ) ) or ( ( ApplicationActionComponent <> nil ) and ApplicationActionComponent . ExecuteAction ( Self ) ) or ( inherited Execute ) or ( SendApplicationMessage ( CM_ACTIONEXECUTE , 0 , PtrInt ( Self ) ) = 1 )

function TContainedAction . Update : Boolean:
    Result := ( ( ActionList <> nil ) and ActionList . UpdateAction ( Self ) ) or ( ( ApplicationActionComponent <> nil ) and ApplicationActionComponent . UpdateAction ( Self ) ) or ( inherited Update ) or ( SendApplicationMessage ( CM_ACTIONUPDATE , 0 , PtrInt ( Self ) ) = 1 )

// included by actnlist.pas
