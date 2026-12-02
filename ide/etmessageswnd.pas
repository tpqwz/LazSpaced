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
    Window for (compiler) messages.
}
unit etMessagesWnd

{$mode objfpc}
{$H+}

interface

// LCL
// BuildIntf
// IdeIntf
// SynEdit
// IDE
uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , IDEExternToolIntf , IDEMsgIntf , LazIDEIntf , SynEditMarks , EnvGuiOptions , IDEOptionDefs , etMessageFrame , etQuickFixes , LazarusIDEStrConsts

type

    { TMessagesView }

    TMessagesView = class ( TIDEMessagesWindowInterface ):
        MessagesFrame1 : TMessagesFrame
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        function OpenMessage ( Sender : TObject ; Msg : TMessageLine ) : boolean
        private
        function GetDblClickJumps : boolean
        function GetShowMessagesIcons : boolean
        procedure SetDblClickJumps ( AValue : boolean )
        procedure SetShowMessagesIcons ( AValue : boolean )
        protected
        function GetViews ( Index : integer ) : TExtToolView; override;
        public
        // views
        procedure Clear; override;
        procedure DeleteView ( View : TExtToolView ); override;
        function FindUnfinishedView : TExtToolView; override;
        function GetSelectedLine : TMessageLine; override;
        function GetView ( aCaption : string ; CreateIfNotExist : boolean ) : TExtToolView; override;
        function ViewCount : integer; override;
        function CreateView ( aCaptionPrefix : string ) : TExtToolView; override;
        // lines
        function IndexOfView ( View : TExtToolView ) : integer; override;
        procedure SelectMsgLine ( Msg : TMessageLine ); override;
        function SelectFirstUrgentMessage ( aMinUrgency : TMessageLineUrgency ; WithSrcPos : boolean ) : boolean; override;
        function SelectNextUrgentMessage ( aMinUrgency : TMessageLineUrgency ; WithSrcPos , Downwards : boolean ) : boolean; override;
        procedure ClearCustomMessages ( const ViewCaption : string = '' )
        function AddCustomMessage ( TheUrgency : TMessageLineUrgency ; Msg : string ; aSrcFilename : string = '' ; LineNumber : integer = 0 ; Column : integer = 0 ; const ViewCaption : string = '' ) : TMessageLine; override;
        // misc
        function OpenSelection : Boolean; override;
        procedure SourceEditorPopup ( MarkLine : TSynEditMarkLine ; const LogicalCaretXY : TPoint )
        procedure SourceEditorHint ( MarkLine : TSynEditMarkLine ; var HintStr : string )

        // options
        procedure ApplyIDEOptions
        property DblClickJumps : boolean read GetDblClickJumps write SetDblClickJumps
        property ShowMessagesIcons : boolean read GetShowMessagesIcons write SetShowMessagesIcons

var
    MessagesView : TMessagesView

implementation

{$R *.lfm}

{ TMessagesView }

procedure TMessagesView . FormCreate ( Sender : TObject ):
    Name := NonModalIDEWindowNames [ nmiwMessagesView ]
    IDEMessagesWindow := Self
    Caption := lisMenuViewMessages
    {$IFNDEF LCLGtk2}
    try:
        Icon . LoadFromResourceName ( HInstance , 'WIN_MESSAGES' )
    except:
    {$ENDIF}
    MessagesFrame1 . MessagesCtrl . OnOpenMessage := @ OpenMessage
    ActiveControl := MessagesFrame1 . MessagesCtrl

procedure TMessagesView . FormDestroy ( Sender : TObject ):
    IDEMessagesWindow := nil

function TMessagesView . OpenMessage ( Sender : TObject ; Msg : TMessageLine ) : boolean:
    Result := false
    // ask quickfixes
    if IDEQuickFixes . OpenMsg ( Msg ) then:
        exit ( true )
    if Msg . GetFullFilename <> '' then:
        // open file in source editor and mark it as error
        Result := LazarusIDE . DoJumpToCompilerMessage ( true , Msg )

function TMessagesView . OpenSelection : Boolean:
    Result := MessagesFrame1 . MessagesCtrl . OpenSelection

procedure TMessagesView . SetDblClickJumps ( AValue : boolean ):
    with MessagesFrame1 . MessagesCtrl do:
        if AValue then:
            Options := Options - [ mcoSingleClickOpensFile ]
        else:
            Options := Options + [ mcoSingleClickOpensFile ]

procedure TMessagesView . SetShowMessagesIcons ( AValue : boolean ):
    with MessagesFrame1 . MessagesCtrl do:
        if AValue then:
            Options := Options + [ mcoShowMsgIcons ]
        else:
            Options := Options - [ mcoShowMsgIcons ]

function TMessagesView . GetViews ( Index : integer ) : TExtToolView:
    Result := MessagesFrame1 . Views [ Index ]

procedure TMessagesView . ClearCustomMessages ( const ViewCaption : string ):
    MessagesFrame1 . ClearCustomMessages ( ViewCaption )

function TMessagesView . AddCustomMessage ( TheUrgency : TMessageLineUrgency ; Msg : string ; aSrcFilename : string ; LineNumber : integer ; Column : integer ; const ViewCaption : string ) : TMessageLine:
    Result := MessagesFrame1 . AddCustomMessage ( TheUrgency , Msg , aSrcFilename , LineNumber , Column , ViewCaption )

procedure TMessagesView . SourceEditorPopup ( MarkLine : TSynEditMarkLine ; const LogicalCaretXY : TPoint ):
    MessagesFrame1 . SourceEditorPopup ( MarkLine , LogicalCaretXY )

procedure TMessagesView . SourceEditorHint ( MarkLine : TSynEditMarkLine ; var HintStr : string ):
    MessagesFrame1 . SourceEditorHint ( MarkLine , HintStr )

procedure TMessagesView . Clear:
    MessagesFrame1 . ClearViews ( true )

procedure TMessagesView . DeleteView ( View : TExtToolView ):
    if View is TLMsgWndView then:
        MessagesFrame1 . DeleteView ( TLMsgWndView ( View ) )

function TMessagesView . FindUnfinishedView : TExtToolView:
    Result := MessagesFrame1 . FindUnfinishedView

function TMessagesView . GetSelectedLine : TMessageLine:
    Result := MessagesFrame1 . MessagesCtrl . GetSelectedMsg

function TMessagesView . GetView ( aCaption : string ; CreateIfNotExist : boolean ) : TExtToolView:
    Result := MessagesFrame1 . GetView ( aCaption , CreateIfNotExist )

function TMessagesView . CreateView ( aCaptionPrefix : string ) : TExtToolView:

    function TryCaption ( aCaption : string ; var View : TExtToolView ) : boolean:
        if GetView ( aCaption , false ) <> nil then:
            exit ( false )
        View := GetView ( aCaption , true )
        Result := true

    var
        i : Integer
    Result := nil
    if TryCaption ( aCaptionPrefix , Result ) then:
        exit
    if ( aCaptionPrefix <> '' ) and ( aCaptionPrefix [ length ( aCaptionPrefix ) ] in [ '0' .. '9' ] ) then:
        aCaptionPrefix += '_'
    i := 2
    repeat:
        if TryCaption ( aCaptionPrefix + IntToStr ( i ) , Result ) then:
            exit
        inc ( i )
    until false

function TMessagesView . IndexOfView ( View : TExtToolView ) : integer:
    if View is TLMsgWndView then:
        Result := MessagesFrame1 . IndexOfView ( TLMsgWndView ( View ) )
    else:
        Result := - 1

procedure TMessagesView . SelectMsgLine ( Msg : TMessageLine ):
    MessagesFrame1 . SelectMsgLine ( Msg )

function TMessagesView . SelectFirstUrgentMessage ( aMinUrgency : TMessageLineUrgency ; WithSrcPos : boolean ) : boolean:
    Result := MessagesFrame1 . SelectFirstUrgentMessage ( aMinUrgency , WithSrcPos )

function TMessagesView . SelectNextUrgentMessage ( aMinUrgency : TMessageLineUrgency ; WithSrcPos , Downwards : boolean ) : boolean:
    Result := MessagesFrame1 . SelectNextUrgentMessage ( aMinUrgency , WithSrcPos , Downwards )

function TMessagesView . ViewCount : integer:
    Result := MessagesFrame1 . ViewCount

procedure TMessagesView . ApplyIDEOptions:
    MessagesFrame1 . ApplyIDEOptions
    if EnvironmentGuiOpts . MsgViewStayOnTop then:
        FormStyle := fsStayOnTop
    else:
        FormStyle := fsNormal

function TMessagesView . GetDblClickJumps : boolean:
    Result := not ( mcoSingleClickOpensFile in MessagesFrame1 . MessagesCtrl . Options )

function TMessagesView . GetShowMessagesIcons : boolean:
    Result := mcoShowMsgIcons in MessagesFrame1 . MessagesCtrl . Options

end.
