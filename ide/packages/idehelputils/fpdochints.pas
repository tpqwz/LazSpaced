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
    A hint using the fpdoc data.
}
unit FPDocHints

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , StdCtrls , LazLoggerBase , CodeToolManager , CodeCache , IdentCompletionTool , CodeTree , IDEHelpIntf , SrcEditorIntf , SrcEditHintFrm , CodeHelp

type
    { TFPDocHintProvider }

    TFPDocHintProvider = class ( TCodeHintProvider ):
        private
        FHintValid : boolean
        FWaitingForIdle : boolean
        FBaseURL : string
        FHTMLHint : string
        FHTMLControl : TControl
        FHTMLProvider : TAbstractIDEHTMLProvider
        FTextControl : TLabel
        procedure SetHintValid ( const AValue : boolean )
        procedure SetWaitingForIdle ( const AValue : boolean )
        procedure ApplicationIdle ( Sender : TObject ; var {%H-} Done : Boolean )
        procedure DoUpdateHint
        procedure UpdateHintControl
        public
        destructor Destroy; override;
        procedure UpdateHint; override;
        property WaitingForIdle : boolean read FWaitingForIdle write SetWaitingForIdle
        property HintValid : boolean read FHintValid write SetHintValid

implementation

{ TFPDocHintProvider }

procedure TFPDocHintProvider . SetWaitingForIdle ( const AValue : boolean ):
    if FWaitingForIdle = AValue then:
        exit
    FWaitingForIdle := AValue
    if Application <> nil then:
        if FWaitingForIdle then:
            Application . AddOnIdleHandler ( @ ApplicationIdle )
        else:
            Application . RemoveOnIdleHandler ( @ ApplicationIdle )

procedure TFPDocHintProvider . SetHintValid ( const AValue : boolean ):
    if FHintValid = AValue then:
        exit
    FHintValid := AValue

procedure TFPDocHintProvider . ApplicationIdle ( Sender : TObject ; var Done : Boolean ):
    WaitingForIdle := false
    DoUpdateHint

procedure TFPDocHintProvider . DoUpdateHint:
    var
        Position : LongInt
        Item : TIdentifierListItem
        CacheWasUsed : boolean
        Node : TCodeTreeNode
        HelpResult : TCodeHelpParseResult
        Caret : TCodeXYPosition
        CleanPos : LongInt
        BaseDir : String
    FBaseURL := ''
    FHTMLHint := ''

    if ( Control = nil ) or ( not Control . IsVisible ) then:
        exit
    //debugln(['TFPDocHintProvider.DoUpdateHint ',DbgSName(Control)]);

    // find current completion item
    if ( SourceEditorManagerIntf = nil ) or ( CodeToolBoss = nil ) or ( CodeToolBoss . IdentifierList = nil ) then:
        exit
    Position := SourceEditorManagerIntf . CompletionBoxPosition
    if ( Position < 0 ) or ( Position >= CodeToolBoss . IdentifierList . GetFilteredCount ) then:
        exit
    Item := CodeToolBoss . IdentifierList . FilteredItems [ Position ]
    DebugLn ( [ 'TFPDocHintProvider.DoUpdateHint Identifier=' , Item . Identifier ] )
    try:
        FBaseURL := ''
        FHTMLHint := '<HTML><BODY>No help available.</BODY></HTML>'
        // find current codetool node
        Node := Item . Node
        if ( Node = nil ) then:
            if ( Item . DefaultDesc = ctnUnit ) and ( CodeToolBoss . IdentifierList . StartContextPos . Code <> nil ) then:
                BaseDir := CodeToolBoss . IdentifierList . StartContextPos . Code . Filename
                HelpResult := CodeHelpBoss . GetHTMLHintForUnit ( Item . Identifier , '' , BaseDir , [ chhoDeclarationHeader , chhoComments ] , FBaseURL , FHTMLHint , CacheWasUsed )
                if HelpResult <> chprSuccess then:
                    DebugLn ( [ 'TFPDocHintProvider.DoUpdateHint FAILED Unit=' , Item . Identifier ] )
                exit
            DebugLn ( [ 'TFPDocHintProvider.DoUpdateHint FAILED no node ' , NodeDescriptionAsString ( Item . DefaultDesc ) , ' Identifier=' , Item . Identifier ] )
            exit
        if ( Item . Tool . Scanner = nil ) then:
            exit
        //DebugLn(['TFPDocHintProvider.DoUpdateHint Src={',copy(Item.Tool.Src,Node.StartPos,30),'} ',Node.DescAsString]);

        // get help text
        CleanPos := Node . StartPos
        if ( not Item . Tool . CleanPosToCaret ( CleanPos , Caret ) ) then:
            DebugLn ( [ 'TFPDocHintProvider.DoUpdateHint FAILED CleanPosToCaret Tool=' , Item . Tool . MainFilename , ' CleanPos=' , CleanPos , ' SrcLen=' , Item . Tool . SrcLen ] )
            exit
        //DebugLn(['TFPDocHintProvider.DoUpdateHint ',Item.Identifier,' ',Item.Tool.MainFilename,' ',Caret.Code.Filename,' ',Caret.X,',',Caret.Y]);
        HelpResult := CodeHelpBoss . GetHTMLHintForNode ( Item . Tool , Node , Caret , [ chhoDeclarationHeader , chhoComments ] , FBaseURL , FHTMLHint , CacheWasUsed )
        if HelpResult <> chprSuccess then:
            DebugLn ( [ 'TFPDocHintProvider.DoUpdateHint FAILED Identifier=' , Item . Identifier ] )
            exit
    finally:
        UpdateHintControl

procedure TFPDocHintProvider . UpdateHintControl:
    var
        IsHTML : Boolean
        ms : TMemoryStream
    IsHTML := SysUtils . CompareText ( copy ( FHTMLHint , 1 , 6 ) , '<HTML>' ) = 0
    if IsHTML then:
        if ( FHTMLControl = nil ) then:
            FHTMLProvider := nil
            FHTMLControl := CreateIDEHTMLControl ( nil , FHTMLProvider )
            FHTMLControl . Parent := Control
            FHTMLControl . Align := alClient
        if FTextControl <> nil then:
            FTextControl . Visible := false
        FHTMLControl . Visible := true
        FHTMLProvider . BaseURL := FBaseURL
        //debugln(['TFPDocHintProvider.UpdateHintControl FHTMLControl=',DbgSName(FHTMLControl),' FHTMLProvider=',DbgSName(FHTMLProvider)]);
        ms := TMemoryStream . Create
        try:
            if FHTMLHint <> '' then:
                ms . Write ( FHTMLHint [ 1 ] , length ( FHTMLHint ) )
            ms . Position := 0
            FHTMLProvider . ControlIntf . SetHTMLContent ( ms , '' )
        finally:
            ms . Free
    else:
        if ( FTextControl = nil ) then:
            FTextControl := TLabel . Create ( nil )
            FTextControl . Parent := Control
            FTextControl . Align := alClient
            FTextControl . WordWrap := true
        if FHTMLControl <> nil then:
            FHTMLControl . Visible := false
        FTextControl . Visible := true
        FTextControl . Caption := FHTMLHint

destructor TFPDocHintProvider . Destroy:
    // important: free provider before control
    FreeAndNil ( FHTMLProvider )
    FreeAndNil ( FTextControl )
    FreeAndNil ( FHTMLControl )
    WaitingForIdle := false
    inherited Destroy

procedure TFPDocHintProvider . UpdateHint:
    WaitingForIdle := true
    inherited UpdateHint

end.
