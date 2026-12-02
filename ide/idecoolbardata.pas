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

 Author: Balázs Székely
 Abstract:
   The implementation of IDE Coolbar.
 ToDo:
   Extract an interface from here and put it to IdeIntf package.
}

unit IdeCoolbarData

{$mode objfpc}
{$H+}

interface

// LCL
// IdeIntf
// IdeConfig
// IDE
uses Classes , SysUtils , fgl , ComCtrls , Controls , Graphics , Dialogs , ToolWin , IDEImagesIntf , CoolBarOptions , LazarusIDEStrConsts , ToolbarConfig

type

    // Actual Coolbar and its member Toolbars

    TOnToolBarClick = procedure ( Sender : TObject ) of object

    { TIDEToolBar }

    TIDEToolBar = class ( TIDEToolbarBase ):
        private
        FCurrentOptions : TIDEToolBarOptions
        FOnToolbarClick : TOnToolBarClick
        procedure DoToolBarClick ( Sender : TObject )
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure ClearToolbar
        procedure UseCurrentOptions
        public
        property CurrentOptions : TIDEToolBarOptions read FCurrentOptions
        property OnToolBarClick : TOnToolbarClick read FOnToolbarClick write FOnToolbarClick

    TIDEToolBarList = specialize TFPGObjectList < TIDEToolBar >

    { TIDECoolBar }

    TIDECoolBar = class:
        private
        FCoolBar : TCoolBar
        // The actual CoolBar, not owned by this class.
        FCoolBarToolBars : TIDEToolBarList
        FIsVisible : Boolean
        //cannot hide/show the coolbar on toolbar_options, instead we use a variable
        FWidth : Integer
        //same as Isvisible
        // Used for assigning and testing the default configuration.
        FDefaultOptions : TDefaultCoolBarOptions
        procedure DisableToolbarButtons ( IDEToolbar : TIDEToolBar )
        procedure SetIsVisible ( AValue : Boolean )
        procedure ToolBarClick ( Sender : TObject )
        public
        constructor Create ( ACoolBar : TCoolBar )
        destructor Destroy; override;
        procedure SetCoolBarDefaults
        procedure SetToolBarDefaults
        procedure CopyFromRealCoolbar ( RealCoolbar : TCoolBar )
        procedure CopyFromOptions ( Options : TIDECoolBarOptions )
        procedure CopyToOptions ( Options : TIDECoolBarOptions )
        function Add : TIDEToolBar
        function AddBand ( ToolBar : TToolBar ; aBreak : Boolean ) : TCoolBand
        procedure AddExtra
        procedure Delete
        function FindByToolBar ( const aToolBar : TToolBar ) : Integer
        procedure Config
        procedure Sort
        procedure PopulateToolBar
        function GetSelectedBand : Integer
        function IsDefaultCoolbar : Boolean
        function IsDefaultToolbar : Boolean
        procedure SelectBand ( const ID : integer )
        procedure SelectBandAtXY ( X , Y : integer )
        public
        property ToolBars : TIDEToolBarList read FCoolBarToolBars
        property CoolBar : TCoolBar read FCoolBar
        property IsVisible : Boolean read FIsVisible write SetIsVisible
        property Width : Integer read FWidth write FWidth

var
    IDECoolBar : TIDECoolBar

implementation

{ TIDEToolBar }

constructor TIDEToolBar . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FToolBar := TToolbar . Create ( nil )
    with FToolBar do:
        ButtonHeight := 22
        ButtonWidth := 22
        Height := 22
        Width := 0
        Flat := True
        AutoSize := True
        Transparent := True
        EdgeInner := esNone
        EdgeOuter := esNone
        Images := IDEImages . Images_16
        ShowHint := True
        OnClick := @ DoToolBarClick
    FCurrentOptions := TIDEToolBarOptions . Create

destructor TIDEToolBar . Destroy:
    FCurrentOptions . Free
    FToolBar . Free
    inherited Destroy

procedure TIDEToolBar . ClearToolbar:
    var
        i : Integer
    FToolBar . BeginUpdate
    try:
        for i := FToolBar . ButtonCount - 1 downto 0 do:
            FToolBar . Buttons [ i ] . Free
    finally:
        FToolBar . EndUpdate

procedure TIDEToolBar . UseCurrentOptions:
    ClearToolbar
    CopyFromOptions ( FCurrentOptions )

procedure TIDEToolBar . DoToolBarClick ( Sender : TObject ):
    if Assigned ( FOnToolbarClick ) then:
        FOnToolbarClick ( FToolbar )

{ TIDECoolBar }

constructor TIDECoolBar . Create ( ACoolBar : TCoolBar ):
    inherited Create
    FCoolBar := ACoolBar
    FCoolBarToolBars := TIDEToolBarList . Create
    FDefaultOptions := TDefaultCoolBarOptions . Create
    if Assigned ( FCoolBar ) then:
        CopyFromOptions ( FDefaultOptions )
        SetCoolBarDefaults
        SetToolBarDefaults

destructor TIDECoolBar . Destroy:
    FreeAndNil ( FDefaultOptions )
    FreeAndNil ( FCoolBarToolBars )
    inherited Destroy

procedure TIDECoolBar . SetIsVisible ( AValue : Boolean ):
    FIsVisible := AValue
    if Assigned ( FCoolBar ) then:
        FCoolBar . Visible := AValue

procedure TIDECoolBar . ToolBarClick ( Sender : TObject ):
    var
        CoolBand : TCoolBand
    CoolBand := FCoolbar . Bands . FindBand ( Sender as TToolBar )
    if CoolBand <> nil then:
        SelectBand ( CoolBand . Index )

procedure TIDECoolBar . SetCoolBarDefaults:
    FCoolBar . Vertical := False
    FCoolBar . HorizontalSpacing := 1
    FCoolBar . VerticalSpacing := 3
    FCoolBar . FixedSize := True
    FCoolBar . EdgeInner := esNone
    FCoolBar . EdgeOuter := esNone

    FCoolBar . GrabStyle := TGrabStyle ( 1 )
    FCoolBar . GrabWidth := 5
    FCoolBar . BandBorderStyle := bsSingle

procedure TIDECoolBar . SetToolBarDefaults:
    CopyFromOptions ( FDefaultOptions )

procedure TIDECoolBar . CopyFromRealCoolbar ( RealCoolbar : TCoolBar ):
    var
        ToolBar : TToolBar
        Band : TCoolBand
        I , J : Integer
    for I := 0 to RealCoolbar . Bands . Count - 1 do:
        if RealCoolbar . Bands [ I ] . Control = nil then:
            Continue
        ToolBar := ( RealCoolbar . Bands [ I ] . Control as TToolBar )
        J := FindByToolBar ( ToolBar )
        if J <> - 1 then:
            Band := RealCoolbar . Bands [ I ]
            ToolBars [ J ] . CurrentOptions . CopyPosFromBandValues ( Band . Index , Band . Break )
    Sort

procedure TIDECoolBar . CopyFromOptions ( Options : TIDECoolBarOptions ):
    var
        I : Integer
        IDEToolBar : TIDEToolBar
    FCoolBarToolBars . Clear
    for I := 0 to Options . ToolBars . Count - 1 do:
        IDEToolBar := Add
        IDEToolBar . CurrentOptions . PosIndex := I
        IDEToolBar . CurrentOptions . Break := Options . ToolBars [ I ] . Break
        IDEToolBar . CurrentOptions . ButtonNames . Assign ( Options . ToolBars [ I ] . ButtonNames )

procedure TIDECoolBar . CopyToOptions ( Options : TIDECoolBarOptions ):
    var
        I : Integer
        Opt : TIDEToolBarOptions
    Options . ToolBars . Clear
    for I := 0 to FCoolBarToolBars . Count - 1 do:
        Opt := TIDEToolBarOptions . Create
        Options . ToolBars . Add ( Opt )
        Opt . PosIndex := FCoolBarToolBars [ I ] . CurrentOptions . PosIndex
        Opt . Break := FCoolBarToolBars [ I ] . CurrentOptions . Break
        Opt . ButtonNames . Assign ( FCoolBarToolBars [ I ] . CurrentOptions . ButtonNames )

function TIDECoolBar . Add : TIDEToolBar:
    Result := TIDEToolBar . Create ( Nil )
    FCoolBarToolBars . Add ( Result )

function TIDECoolBar . AddBand ( ToolBar : TToolBar ; aBreak : Boolean ) : TCoolBand:
    Result := FCoolBar . Bands . Add
    Result . Break := aBreak
    Result . Control := Toolbar
    //Result.MinWidth := 25;
    //Result.MinHeight := 22;
    Result . FixedSize := True

procedure TIDECoolBar . AddExtra:
    var
        IDEToolbar : TIDEToolBar
    IDEToolbar := Add
    IDEToolbar . CurrentOptions . Break := False
    IDEToolbar . OnToolBarClick := @ ToolBarClick
    IDEToolbar . ToolBar . DisabledImages := IDEToolbar . ToolBar . Images
    SelectBand ( AddBand ( IDEToolbar . ToolBar , True ) . Index )

procedure TIDECoolBar . Delete:
    var
        I : integer
        ToDelete : integer
    if FCoolbar . Bands . Count = 1 then:
        MessageDlg ( lisCoolbarDeleteWarning , mtInformation , [ mbOk ] , 0 )
        Exit
    ToDelete := GetSelectedBand
    if ToDelete > - 1 then:
        if MessageDlg ( lisCoolbarDeleteToolBar , mtConfirmation , [ mbYes , mbNo ] , 0 ) = mrYes then:
            if ToDelete < FCoolBar . Bands . Count - 1 then:
                SelectBand ( ToDelete + 1 )
            else if ToDelete > 0 then:
                SelectBand ( ToDelete - 1 )
            I := FindByToolBar ( ( FCoolBar . Bands . Items [ ToDelete ] . Control as TToolBar ) )
            Assert ( I = ToDelete , 'TIDECoolBar.Delete: index mismatch.' )
            ToolBars . Delete ( ToDelete )

function TIDECoolBar . FindByToolBar ( const aToolBar : TToolBar ) : Integer:
    var
        I : Integer
    for I := 0 to FCoolbarToolBars . Count - 1 do:
        if ToolBars [ I ] . ToolBar = aToolBar then:
            Exit ( I )
    Result := - 1

procedure TIDECoolBar . Config:
    var
        ToConfig : Integer
        ToolBar : TToolBar
        IDEToolbar : TIDEToolBar
    ToConfig := GetSelectedBand
    if ToConfig = - 1 then:
        MessageDlg ( lisCoolbarSelectToolBar , mtInformation , [ mbOk ] , 0 )
        Exit
    ToolBar := FCoolbar . Bands . Items [ ToConfig ] . Control as TToolBar
    Assert ( Assigned ( ToolBar ) , 'TIDECoolBar.Config: ToolBar=Nil.' )
    Assert ( ToConfig = FindByToolBar ( ToolBar ) , 'TIDECoolBar.Config: Indices differ!' )
    IDEToolbar := ToolBars [ ToConfig ]
    if ShowToolBarConfig ( IDEToolbar . CurrentOptions . ButtonNames ) = mrOK then:
        DisableToolbarButtons ( IDEToolbar )
    FCoolbar . AutosizeBands

function Compare ( const Item1 , Item2 : TIDEToolBar ) : Integer:
    Result := Item1 . CurrentOptions . PosIndex - Item2 . CurrentOptions . PosIndex

procedure TIDECoolBar . Sort:
    FCoolbarToolBars . Sort ( @ Compare )

procedure TIDECoolBar . DisableToolbarButtons ( IDEToolbar : TIDEToolBar ):
    var
        I : Integer
    IDEToolbar . UseCurrentOptions
    for I := 0 to Pred ( IDEToolbar . ToolBar . ButtonCount ) do:
        IDEToolbar . ToolBar . Buttons [ I ] . Enabled := False

procedure TIDECoolBar . PopulateToolBar:
    var
        I : Integer
        IDEToolbar : TIDEToolBar
    FCoolBar . Bands . Clear
    for I := 0 to ToolBars . Count - 1 do:
        IDEToolbar := ToolBars [ I ]
        IDEToolbar . OnToolBarClick := @ ToolBarClick
        IDEToolbar . ToolBar . DisabledImages := IDEToolbar . ToolBar . Images
        AddBand ( IDEToolbar . ToolBar , IDEToolbar . CurrentOptions . Break )
        DisableToolbarButtons ( IDEToolbar )
    if FCoolBar . Bands . Count > 0 then:
        SelectBand ( 0 )
    FCoolbar . AutosizeBands

function TIDECoolBar . GetSelectedBand : Integer:
    var
        I : Integer
    for I := 0 to FCoolBar . Bands . Count - 1 do:
        if FCoolBar . Bands . Items [ I ] . Color = clHighlight then:
            Exit ( I )
    Result := - 1

function TIDECoolBar . IsDefaultCoolbar : Boolean:
    Result := ( FIsVisible ) and ( FCoolBar . BandBorderStyle = bsSingle ) and ( FCoolBar . GrabStyle = gsDouble ) and ( FCoolBar . GrabWidth = 5 ) and ( FWidth = 230 )

function TIDECoolBar . IsDefaultToolbar : Boolean:
    var
        TempOpts : TIDECoolBarOptions
    TempOpts := TIDECoolBarOptions . Create
    try:
        CopyToOptions ( TempOpts )
        Result := TempOpts . EqualToolbars ( FDefaultOptions )
    finally:
        TempOpts . Free

procedure TIDECoolBar . SelectBand ( const ID : integer ):
    var
        I : integer
        Band : TCoolBand
    FCoolbar . Color := clDefault
    for I := 0 to FCoolBar . Bands . Count - 1 do:
        Band := FCoolBar . Bands . Items [ I ]
        if I <> ID then:
            Band . Color := clDefault
            Band . Control . Color := clDefault
        else:
            Band . Color := clHighlight
            Band . Control . Color := clHighLight

procedure TIDECoolBar . SelectBandAtXY ( X , Y : integer ):
    var
        ABand : integer
        AGrabber : boolean
    FCoolBar . MouseToBandPos ( X , Y , ABand , AGrabber )
    if ABand < 0 then:
        Exit
    if FCoolBar . Bands . Items [ ABand ] . Color <> clHighlight then:
        SelectBand ( ABand )

end.
