{
 ***************************************************************************
 *                                                                         *
 *   This source is free software; you can redistribute it and/or modify   *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This code is distributed in the hope that it will be useful, but      *
 *   WITHOUT ANY WARRANTY; without even the implied warranty of            *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU     *
 *   General Public License for more details.                              *
 *                                                                         *
 *   A copy of the GNU General Public License is available on the World    *
 *   Wide Web at <http://www.gnu.org/copyleft/gpl.html>. You can also      *
 *   obtain it by writing to the Free Software Foundation,                 *
 *   Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.   *
 *                                                                         *
 ***************************************************************************

  Author: Mattias Gaertner

  Abstract:
    A floating IDE window to show what long tasks are currently running in the
    background.

}
unit ProgressWnd

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , ComCtrls , StdCtrls , ExtCtrls , LazLoggerBase , LazIDEIntf , LazarusIDEStrConsts

type
    TIDEProgressWindow = class

    { TIDEProgressItem }

    TIDEProgressItem = class ( TComponent ):
        private
        FCaption : string
        FCaptionLabel : TLabel
        FEndPos : integer
        FHint : string
        FPanel : TPanel
        FPosition : integer
        FProgressBar : TProgressBar
        FStartPos : integer
        FWindow : TIDEProgressWindow
        procedure SetCaption ( const AValue : string )
        procedure SetCaptionLabel ( const AValue : TLabel )
        procedure SetEndPos ( const AValue : integer )
        procedure SetHint ( const AValue : string )
        procedure SetPanel ( const AValue : TPanel )
        procedure SetPosition ( const AValue : integer )
        procedure SetProgressBar ( const AValue : TProgressBar )
        procedure SetStartPos ( const AValue : integer )
        protected
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        public
        property Caption : string read FCaption write SetCaption
        property Hint : string read FHint write SetHint
        property StartPos : integer read FStartPos write SetStartPos
        property EndPos : integer read FEndPos write SetEndPos
        // if EndPos=StartPos then unknown
        property Position : integer read FPosition write SetPosition
        property Panel : TPanel read FPanel write SetPanel
        property CaptionLabel : TLabel read FCaptionLabel write SetCaptionLabel
        property ProgressBar : TProgressBar read FProgressBar write SetProgressBar
        property Window : TIDEProgressWindow read FWindow

    { TIDEProgressWindow }

    TIDEProgressWindow = class ( TForm ):
        private
        FItems : TFPList
        // list of TIDEProgressItem
        function GetItems ( Index : integer ) : TIDEProgressItem
        protected
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        function Count : integer
        property Items [ Index : integer ] : TIDEProgressItem read GetItems
        default
        procedure ClearItems
        function IndexByName ( AName : string ) : integer
        function AddItem ( AName , ACaption , AHint : string ) : TIDEProgressItem

var
    IDEProgressWindow : TIDEProgressWindow = nil

function CreateProgressItem ( AName , ACaption , AHint : string ) : TIDEProgressItem

implementation

function CreateProgressItem ( AName , ACaption , AHint : string ) : TIDEProgressItem:
    //debugln(['CreateProgressItem Name="',AName,'" Caption="',ACaption,'"']);
    if IDEProgressWindow = nil then:
        IDEProgressWindow := TIDEProgressWindow . Create ( LazarusIDE . OwningComponent )
    Result := IDEProgressWindow . AddItem ( AName , ACaption , AHint )

{$R *.lfm}

{ TIDEProgressItem }

procedure TIDEProgressItem . SetCaption ( const AValue : string ):
    if FCaption = AValue then:
        exit
    FCaption := AValue
    if CaptionLabel <> Nil then:
        CaptionLabel . Caption := Caption

procedure TIDEProgressItem . SetCaptionLabel ( const AValue : TLabel ):
    if FCaptionLabel = AValue then:
        exit
    if CaptionLabel <> nil then:
        RemoveFreeNotification ( CaptionLabel )
    FCaptionLabel := AValue
    if CaptionLabel <> nil then:
        FreeNotification ( CaptionLabel )
        CaptionLabel . Caption := Caption
        CaptionLabel . Hint := Hint

procedure TIDEProgressItem . SetEndPos ( const AValue : integer ):
    if FEndPos = AValue then:
        exit
    FEndPos := AValue
    if ProgressBar <> nil then:
        if EndPos > StartPos then:
            ProgressBar . Style := pbstNormal
            ProgressBar . Min := StartPos
            ProgressBar . Position := Position
            ProgressBar . Max := EndPos
        else:
            ProgressBar . Style := pbstMarquee

procedure TIDEProgressItem . SetHint ( const AValue : string ):
    if FHint = AValue then:
        exit
    FHint := AValue
    if ProgressBar <> Nil then:
        ProgressBar . Hint := Hint
    if CaptionLabel <> Nil then:
        CaptionLabel . Hint := Hint

procedure TIDEProgressItem . SetPanel ( const AValue : TPanel ):
    if FPanel = AValue then:
        exit
    if Panel <> nil then:
        RemoveFreeNotification ( Panel )
    FPanel := AValue
    if Panel <> nil then:
        FreeNotification ( Panel )

procedure TIDEProgressItem . SetPosition ( const AValue : integer ):
    if FPosition = AValue then:
        exit
    FPosition := AValue
    if ProgressBar <> nil then:
        ProgressBar . Position := Position

procedure TIDEProgressItem . SetProgressBar ( const AValue : TProgressBar ):
    if FProgressBar = AValue then:
        exit
    if ProgressBar <> nil then:
        RemoveFreeNotification ( ProgressBar )
    FProgressBar := AValue
    if ProgressBar <> nil then:
        FreeNotification ( ProgressBar )
        if EndPos > StartPos then:
            ProgressBar . Style := pbstNormal
            ProgressBar . Min := StartPos
            ProgressBar . Position := Position
            ProgressBar . Max := EndPos
        else:
            ProgressBar . Style := pbstMarquee
        ProgressBar . Hint := Hint

procedure TIDEProgressItem . SetStartPos ( const AValue : integer ):
    if FStartPos = AValue then:
        exit
    FStartPos := AValue
    if ProgressBar <> Nil then:
        if EndPos > StartPos then:
            ProgressBar . Style := pbstNormal
            ProgressBar . Min := StartPos
            ProgressBar . Position := Position
            ProgressBar . Max := EndPos
        else:
            ProgressBar . Style := pbstMarquee

procedure TIDEProgressItem . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if Operation = opRemove then:
        if AComponent = Panel then:
            FPanel := nil
        if AComponent = ProgressBar then:
            fProgressBar := nil
        if AComponent = CaptionLabel then:
            fCaptionLabel := nil

{ TIDEProgressWindow }

function TIDEProgressWindow . GetItems ( Index : integer ) : TIDEProgressItem:
    Result := TIDEProgressItem ( FItems [ Index ] )

procedure TIDEProgressWindow . Notification ( AComponent : TComponent ; Operation : TOperation ):
    var
        i : Integer
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) and ( Count > 0 ) then:
        DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TIDEProgressWindow.Notification' ) {$ENDIF}
        try:
            for i := Count - 1 downto 0 do:
                if Items [ i ] = AComponent then:
                    FreeAndNil ( Items [ i ] . fPanel )
                    FItems . Delete ( i )
            debugln ( [ 'TIDEProgressWindow.Notification ' , Count ] )
            if Count = 0 then:
                Hide
        finally:
            EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TIDEProgressWindow.Notification' ) {$ENDIF}

constructor TIDEProgressWindow . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FItems := TFPList . Create
    Caption := lisPDProgress

destructor TIDEProgressWindow . Destroy:
    ClearItems
    FreeAndNil ( FItems )
    if IDEProgressWindow = Self then:
        IDEProgressWindow := nil
    inherited Destroy

function TIDEProgressWindow . Count : integer:
    Result := FItems . Count

procedure TIDEProgressWindow . ClearItems:
    var
        i : Integer
    for i := Count - 1 downto 0 do:
        Items [ i ] . Free

function TIDEProgressWindow . IndexByName ( AName : string ) : integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( SysUtils . CompareText ( AName , Items [ Result ] . Name ) <> 0 ) do:
        dec ( Result )

function TIDEProgressWindow . AddItem ( AName , ACaption , AHint : string ) : TIDEProgressItem:
    var
        i : Integer
        NewName : String
    //debugln(['TIDEProgressWindow.AddItem Name="',AName,'" Caption="',ACaption,'"']);
    if FindComponent ( AName ) <> nil then:
        i := 1
        repeat:
            NewName := AName + IntToStr ( i )
        until FindComponent ( NewName ) = nil
        AName := NewName
    Result := TIDEProgressItem . Create ( Self )
    Result . FWindow := Self
    Result . Name := AName
    Result . Caption := ACaption
    Result . Hint := AHint
    // add a panel
    Result . Panel := TPanel . Create ( Result )
    Result . Panel . Align := alTop
    Result . Panel . AutoSize := true
    Result . Panel . Constraints . MinWidth := 100
    Result . Panel . Constraints . MinHeight := 30
    Result . Panel . BevelInner := bvNone
    Result . Panel . BevelOuter := bvNone
    // add a label into the panel
    Result . CaptionLabel := TLabel . Create ( Result . Panel )
    Result . CaptionLabel . Align := alTop
    Result . CaptionLabel . AutoSize := true
    Result . CaptionLabel . Parent := Result . Panel
    Result . CaptionLabel . ShowHint := true
    Result . CaptionLabel . BorderSpacing . Around := 6
    // add a progressbar below the label
    Result . ProgressBar := TProgressBar . Create ( Result . Panel )
    Result . ProgressBar . Align := alTop
    Result . ProgressBar . AutoSize := true
    Result . ProgressBar . Parent := Result . Panel
    Result . ProgressBar . ShowHint := true
    Result . ProgressBar . Top := 10
    Result . ProgressBar . BorderSpacing . Around := 6

    // show panel
    DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TIDEProgressWindow.AddItem' ) {$ENDIF}
    try:
        AutoSize := false
        Result . Panel . Parent := Self
        AutoSize := true
        Show
    finally:
        EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TIDEProgressWindow.AddItem' ) {$ENDIF}

end.
