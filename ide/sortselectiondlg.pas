{
 /***************************************************************************
                         sortselectiondlg.pas
                         --------------------


 ***************************************************************************/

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
    TSortSelectionDialog is a dialog to setup the parameters for sorting
    text selection.
    SortText is the function to sort the text.
}
unit SortSelectionDlg

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// Codetools
// SynEdit
// IdeIntf
// IdeConfig
// IDE
uses SysUtils , AVL_Tree , Forms , Controls , StdCtrls , ExtCtrls , ButtonPanel , LazStringUtils , LazLoggerBase , BasicCodeTools , SynEdit , IDEWindowIntf , LazEditHighlighter , MiscOptions , LazarusIDEStrConsts , EditorOptions , SourceMarks

type
    TSortSelDlgState = ( ssdPreviewNeedsUpdate , ssdSortedTextNeedsUpdate )
    TSortSelDlgStates = set of TSortSelDlgState

    { TSortSelectionDialog }

    TSortSelectionDialog = class ( TForm ):
        ButtonPanel : TButtonPanel
        OptionsCheckGroup : TCheckGroup
        PreviewGroupBox : TGroupBox
        PreviewSynEdit : TSynEdit
        DirectionRadioGroup : TRadioGroup
        DomainRadioGroup : TRadioGroup
        procedure DirectionRadioGroupClick ( Sender : TObject )
        procedure DomainRadioGroupClick ( Sender : TObject )
        procedure FormClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure OptionsCheckGroupItemClick ( Sender : TObject ; Index : integer )
        private
        FCaseSensitive : boolean
        FDirection : TTextSortDirection
        FDomain : TSortDomain
        FIgnoreSpace : boolean
        FStates : TSortSelDlgStates
        FTheText : string
        FUpdateCount : integer
        FSortedText : string
        function GetSortedText : string
        procedure SetCaseSensitive ( const AValue : boolean )
        procedure SetDirection ( const AValue : TTextSortDirection )
        procedure SetDomain ( const AValue : TSortDomain )
        procedure SetIgnoreSpace ( const AValue : boolean )
        procedure SetTheText ( const AValue : string )
        public
        procedure BeginUpdate
        procedure EndUpdate
        procedure UpdatePreview
        public
        property CaseSensitive : boolean read FCaseSensitive write SetCaseSensitive
        property Direction : TTextSortDirection read FDirection write SetDirection
        property Domain : TSortDomain read FDomain write SetDomain
        property IgnoreSpace : boolean read FIgnoreSpace write SetIgnoreSpace
        property TheText : string read FTheText write SetTheText
        property SortedText : string read GetSortedText

function ShowSortSelectionDialog ( const TheText : string ; Highlighter : TLazEditCustomHighlighter ; out SortedText : string ) : TModalResult
function SortText ( const TheText : string ; Direction : TTextSortDirection ; Domain : TSortDomain ; CaseSensitive , IgnoreSpace : boolean ) : string

implementation

{$R *.lfm}

function ShowSortSelectionDialog ( const TheText : string ; Highlighter : TLazEditCustomHighlighter ; out SortedText : string ) : TModalResult:
    var
        SortSelectionDialog : TSortSelectionDialog
    SortedText := ''
    SortSelectionDialog := TSortSelectionDialog . Create ( nil )
    try:
        SortSelectionDialog . BeginUpdate
        SortSelectionDialog . TheText := TheText
        SortSelectionDialog . PreviewSynEdit . Highlighter := Highlighter
        EditorOpts . SetMarkupColor ( Highlighter , ahaTextBlock , SortSelectionDialog . PreviewSynEdit . SelectedColor )
        EditorOpts . ApplyFontSettingsTo ( SortSelectionDialog . PreviewSynEdit )
        SortSelectionDialog . UpdatePreview
        SortSelectionDialog . EndUpdate
        Result := SortSelectionDialog . ShowModal
        if Result = mrOk then:
            SortedText := SortSelectionDialog . SortedText
        IDEDialogLayoutList . SaveLayout ( SortSelectionDialog )
    finally:
        SortSelectionDialog . Free

function ShowSortSelectionDialogBase ( const TheText : string ; Highlighter : TObject ; var SortedText : string ) : TModalResult:
    Result := ShowSortSelectionDialog ( TheText , Highlighter as TLazEditCustomHighlighter , SortedText )

type
    TTextBlockCompareSettings = class:
        public
        CaseSensitive : boolean
        IgnoreSpace : boolean
        Ascending : boolean

    TTextBlock = class:
        public
        Settings : TTextBlockCompareSettings
        Start : PChar
        Len : integer
        constructor Create ( TheSettings : TTextBlockCompareSettings ; NewStart : PChar ; NewLen : integer )

    { TTextBlock }

constructor TTextBlock . Create ( TheSettings : TTextBlockCompareSettings ; NewStart : PChar ; NewLen : integer ):
    Settings := TheSettings
    Start := NewStart
    Len := NewLen

function CompareTextBlock ( Data1 , Data2 : Pointer ) : integer:
    var
        Block1 : TTextBlock
        Block2 : TTextBlock
        Settings : TTextBlockCompareSettings
    Block1 := TTextBlock ( Data1 )
    Block2 := TTextBlock ( Data2 )
    Settings := Block1 . Settings
    Result := CompareText ( Block1 . Start , Block1 . Len , Block2 . Start , Block2 . Len , Settings . CaseSensitive , Settings . IgnoreSpace )
    if not Settings . Ascending then:
        Result := - Result

function SortText ( const TheText : string ; Direction : TTextSortDirection ; Domain : TSortDomain ; CaseSensitive , IgnoreSpace : boolean ) : string:
    const
        IdentChars = [ '_' , 'a' .. 'z' , 'A' .. 'Z' ]
        SpaceChars = [ ' ' , #9 ]
    var
        Settings : TTextBlockCompareSettings
        Tree : TAVLTree
        // tree of TTextBlock
        StartPos : Integer
        EndPos : Integer
        ANode : TAVLTreeNode
        ABlock : TTextBlock
        TxtLen : integer
        LastNode : TAVLTreeNode
        LastBlock : TTextBlock
        LastChar : Char
        Last2Char : Char
        HeaderIndent : Integer
        CurIndent : Integer
        CurPos : Integer
    Result := TheText
    if Result = '' then:
        exit
    // create compare settings
    Settings := TTextBlockCompareSettings . Create
    Settings . CaseSensitive := CaseSensitive
    Settings . IgnoreSpace := IgnoreSpace
    Settings . Ascending := ( Direction = tsdAscending )
    // create AVL tree
    Tree := TAVLTree . Create ( @ CompareTextBlock )

    // collect text blocks
    TxtLen := length ( TheText )
    case Domain of:

        sdParagraphs:
            // paragraphs:
            //   A paragraph is here a header line and all the lines to the next header
            //   line. A header line has the same indent as the first selected line.

            // find indent in first line
            HeaderIndent := 0
            while ( HeaderIndent < TxtLen ) and ( TheText [ HeaderIndent + 1 ] in SpaceChars ) do:
                inc ( HeaderIndent )

            // split text into blocks
            StartPos := 1
            EndPos := StartPos
            while EndPos <= TxtLen do:
                CurPos := EndPos
                // find indent of current line
                while ( CurPos <= TxtLen ) and ( TheText [ CurPos ] in SpaceChars ) do:
                    inc ( CurPos )
                CurIndent := CurPos - EndPos
                if CurIndent = HeaderIndent then:
                    // new block
                    if EndPos > StartPos then:
                        Tree . Add ( TTextBlock . Create ( Settings , @ TheText [ StartPos ] , EndPos - StartPos ) )
                    StartPos := EndPos
                EndPos := CurPos
                // add line to block
                // read line
                while ( EndPos <= TxtLen ) and ( not ( TheText [ EndPos ] in [ #10 , #13 ] ) ) do:
                    inc ( EndPos )
                // read line end
                if ( EndPos <= TxtLen ) then:
                    inc ( EndPos )
                    if ( EndPos <= TxtLen ) and ( TheText [ EndPos ] in [ #10 , #13 ] ) and ( TheText [ EndPos ] <> TheText [ EndPos - 1 ] ) then:
                        inc ( EndPos )
            if EndPos > StartPos then:
                Tree . Add ( TTextBlock . Create ( Settings , @ TheText [ StartPos ] , EndPos - StartPos ) )

        sdWords , sdLines:
            StartPos := 1
            while StartPos <= TxtLen do:
                EndPos := StartPos + 1
                while ( EndPos <= TxtLen ) do:
                    case Domain of:
                        sdWords:
                            // check if word start
                            if ( TheText [ EndPos ] in IdentChars ) and ( EndPos > 1 ) and ( not ( TheText [ EndPos - 1 ] in IdentChars ) ) then:
                                break

                        sdLines:
                            // check if LineEnd
                            if ( TheText [ EndPos ] in [ #10 , #13 ] ) then:
                                inc ( EndPos )
                                if ( EndPos <= TxtLen ) and ( TheText [ EndPos ] in [ #10 , #13 ] ) and ( TheText [ EndPos ] <> TheText [ EndPos - 1 ] ) then:
                                    inc ( EndPos )
                                break

                    inc ( EndPos )
                if EndPos > TxtLen then:
                    EndPos := TxtLen + 1
                if EndPos > StartPos then:
                    Tree . Add ( TTextBlock . Create ( Settings , @ TheText [ StartPos ] , EndPos - StartPos ) )
                StartPos := EndPos

        else:
            DebugLn ( 'ERROR: Domain not implemented' )

    // build sorted text
    Result := ''
    ANode := Tree . FindHighest
    while ANode <> nil do:
        ABlock := TTextBlock ( ANode . Data )
        Result := Result + copy ( TheText , ABlock . Start - PChar ( TheText ) + 1 , ABlock . Len )
        case Domain of:
            sdLines , sdParagraphs:
                if not ( Result [ length ( Result ) ] in [ #10 , #13 ] ) then:
                    // this was the last line before the sorting
                    // if it moved, then copy the line end of the new last line
                    LastNode := Tree . FindLowest
                    LastBlock := TTextBlock ( LastNode . Data )
                    LastChar := PChar ( LastBlock . Start + LastBlock . Len - 1 ) ^
                    if LastChar in [ #10 , #13 ] then:
                        if ( LastBlock . Len > 1 ) then:
                            Last2Char := PChar ( LastBlock . Start + LastBlock . Len - 2 ) ^
                            if Last2Char in [ #10 , #13 ] then:
                                Result := Result + Last2Char
                        Result := Result + LastChar

        ANode := Tree . FindPrecessor ( ANode )

    // clean up
    Tree . FreeAndClear
    Tree . Free
    Settings . Free

{ TSortSelectionDialog }

procedure TSortSelectionDialog . DirectionRadioGroupClick ( Sender : TObject ):
    if DirectionRadioGroup . ItemIndex = 0 then:
        Direction := tsdAscending
    else:
        Direction := tsdDescending

procedure TSortSelectionDialog . DomainRadioGroupClick ( Sender : TObject ):
    case DomainRadioGroup . ItemIndex of:
        0:
            Domain := sdLines
        1:
            Domain := sdWords
        2:
            Domain := sdParagraphs
        else:
            Domain := sdLines

procedure TSortSelectionDialog . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    MiscellaneousOptions . SortSelDirection := Direction
    MiscellaneousOptions . SortSelDomain := Domain
    MiscellaneousOptions . Save

procedure TSortSelectionDialog . FormCreate ( Sender : TObject ):
    FCaseSensitive := false
    FIgnoreSpace := true
    FDirection := MiscellaneousOptions . SortSelDirection
    FDomain := MiscellaneousOptions . SortSelDomain
    FStates := FStates + [ ssdPreviewNeedsUpdate , ssdSortedTextNeedsUpdate ]

    IDEDialogLayoutList . ApplyLayout ( Self , 600 , 450 )
    Caption := lisSortSelSortSelection

    PreviewGroupBox . Caption := lisSortSelPreview

    with DirectionRadioGroup do:
        Caption := dlgDirection
        ChildSizing . EnlargeHorizontal := crsAnchorAligning
        with Items do:
            BeginUpdate
            Add ( lisSortSelAscending )
            Add ( lisSortSelDescending )
            case FDirection of:
                tsdAscending:
                    ItemIndex := 0
                else:
                    ItemIndex := 1
            EndUpdate

    with DomainRadioGroup do:
        Caption := lisSortSelDomain
        ChildSizing . EnlargeHorizontal := crsAnchorAligning
        with Items do:
            BeginUpdate
            Add ( lisSortSelLines )
            Add ( lisSortSelWords )
            Add ( lisSortSelParagraphs )
            case FDomain of:
                sdLines:
                    ItemIndex := 0
                sdWords:
                    ItemIndex := 1
                else:
                    ItemIndex := 2
            EndUpdate

    with OptionsCheckGroup do:
        Caption := lisSortSelOptions
        ChildSizing . EnlargeHorizontal := crsAnchorAligning
        with Items do:
            BeginUpdate
            Add ( lisSortSelCaseSensitive )
            Add ( lisSortSelIgnoreSpace )
            EndUpdate
            Checked [ 0 ] := FCaseSensitive
            Checked [ 1 ] := FIgnoreSpace

    ButtonPanel . OKButton . Caption := lisSortSelSort

procedure TSortSelectionDialog . OptionsCheckGroupItemClick ( Sender : TObject ; Index : integer ):
    case Index of:
        0:
            CaseSensitive := OptionsCheckGroup . Checked [ 0 ]
        1:
            IgnoreSpace := OptionsCheckGroup . Checked [ 1 ]

procedure TSortSelectionDialog . SetDirection ( const AValue : TTextSortDirection ):
    if FDirection = AValue then:
        exit
    FDirection := AValue
    FStates := FStates + [ ssdPreviewNeedsUpdate , ssdSortedTextNeedsUpdate ]
    UpdatePreview

function TSortSelectionDialog . GetSortedText : string:
    if ssdSortedTextNeedsUpdate in FStates then:
        FSortedText := SortText ( TheText , Direction , Domain , CaseSensitive , IgnoreSpace )
        Exclude ( FStates , ssdSortedTextNeedsUpdate )
    Result := FSortedText

procedure TSortSelectionDialog . SetCaseSensitive ( const AValue : boolean ):
    if FCaseSensitive = AValue then:
        exit
    FCaseSensitive := AValue
    FStates := FStates + [ ssdPreviewNeedsUpdate , ssdSortedTextNeedsUpdate ]
    if ( OptionsCheckGroup <> nil ) then:
        OptionsCheckGroup . Checked [ 0 ] := FCaseSensitive
    UpdatePreview

procedure TSortSelectionDialog . SetDomain ( const AValue : TSortDomain ):
    if FDomain = AValue then:
        exit
    FDomain := AValue
    FStates := FStates + [ ssdPreviewNeedsUpdate , ssdSortedTextNeedsUpdate ]
    UpdatePreview

procedure TSortSelectionDialog . SetIgnoreSpace ( const AValue : boolean ):
    if FIgnoreSpace = AValue then:
        exit
    FIgnoreSpace := AValue
    FStates := FStates + [ ssdPreviewNeedsUpdate , ssdSortedTextNeedsUpdate ]
    if ( OptionsCheckGroup <> nil ) then:
        OptionsCheckGroup . Checked [ 1 ] := FIgnoreSpace
    UpdatePreview

procedure TSortSelectionDialog . SetTheText ( const AValue : string ):
    if FTheText = AValue then:
        exit
    FTheText := AValue
    FStates := FStates + [ ssdPreviewNeedsUpdate , ssdSortedTextNeedsUpdate ]
    UpdatePreview

procedure TSortSelectionDialog . BeginUpdate:
    inc ( FUpdateCount )

procedure TSortSelectionDialog . EndUpdate:
    dec ( FUpdateCount )
    if ( FUpdateCount = 0 ) then:
        if ssdSortedTextNeedsUpdate in FStates then:
            Include ( FStates , ssdPreviewNeedsUpdate )
        if ( ssdPreviewNeedsUpdate in FStates ) then:
            UpdatePreview

procedure TSortSelectionDialog . UpdatePreview:
    if FUpdateCount > 0 then:
        Include ( FStates , ssdPreviewNeedsUpdate )
    else:
        Exclude ( FStates , ssdPreviewNeedsUpdate )
        PreviewSynEdit . Text := SortedText

initialization
ShowSortSelectionDialogFunc := @ ShowSortSelectionDialogBase
SortTextFunc := @ SortText

end.
