{
 *****************************************************************************
  This file is part of the SynEditSpellCheckerDsgn package from the Lazarus IDE.

  This content of this file is licensed: Modified LGPL-2
  Or at the users choice: Modified LGPL-3
  See the file COPYING.modifiedLGPL.txt, included in the Lazarus distribution,
  for details about the license.

  Alternatively, the contents of this file may be used under the terms of the
  Mozilla Public License Version 1.1 or 2.0 http://www.mozilla.org/MPL/

  A copy used under either License can have the other Licenses removed from this
  header. A note should be added that the original file is available with the
  above choice of License.
  Used units may have to be amended according to the choice.
 *****************************************************************************
}
unit SynSpellCheckDsgnRegister

{$mode objfpc}
{$H+}

interface

// FCL, LCL
// IdeIntf
// SynEdit, LazEdit
// SynSpellChecker
// SynSpellCheckerDsgn
uses Classes , SysUtils , Graphics , SrcEditorIntf , EditorSyntaxHighlighterDef , LazEditTextAttributes , LazEditHighlighter , SynEdit , SynEditMiscClasses , SynSpellCheckPlugin , SynSpellCheckWordBreaker , SynSpellDictionary , syn_spell_options , SynSpellCheckDsgnStrings , SynSpellCheckDsgnOptions

procedure Register

implementation

type

    { TSynSpellIdeEventsHandler }

    TSynSpellIdeEventsHandler = class:
        procedure DoNewEditor ( Sender : TObject )
        procedure DoEditorConf ( Sender : TObject )

var
    SpellErrorAttrib : TSynSelectedColor

procedure RegisterAttribs:
    var
        AttribGroupIdx , i : Integer
    SpellErrorAttrib := TSynSelectedColor . Create ( '' , '' , [ ] )
    SpellErrorAttrib . Clear
    SpellErrorAttrib . FrameColor := clRed
    SpellErrorAttrib . FrameEdges := sfeBottom
    SpellErrorAttrib . FrameStyle := slsWaved
    SpellErrorAttrib . Features := [ ]
    SpellErrorAttrib . InternalSaveDefaultValues

    // Register colors before the IDE loads them
    AttribGroupIdx := IdeColorSchemeList . RegisterAttributeGroup ( @ SynSpellOptSpellChecking )
    for i := 0 to IdeSyntaxHighlighters . Count - 1 do:
        if not ( IdeSyntaxHighlighters . SharedInstances [ i ] is TNonSrcIDEHighlighter ) then:
            IdeColorSchemeList . AddAttribute ( AttribGroupIdx , i , 'SynSpellerMarkupError' , @ AttribNameSpellError , [ hafBackColor .. hafFrameEdges , hafMarkupAllOverview ] , SpellErrorAttrib )

procedure FreeAttribs:
    SpellErrorAttrib . Free

procedure Register:
    RegisterAttribs
    syn_spell_options . Register
    // load config
    SourceEditorManagerIntf . RegisterChangeEvent ( semEditorCreate , @ TSynSpellIdeEventsHandler ( nil ) . DoNewEditor )
    SourceEditorManagerIntf . RegisterChangeEvent ( semEditorCloned , @ TSynSpellIdeEventsHandler ( nil ) . DoNewEditor )
    SourceEditorManagerIntf . RegisterChangeEvent ( semEditorReConfigured , @ TSynSpellIdeEventsHandler ( nil ) . DoEditorConf )

function TheDictionary : TSynSpellDictionaryASpell:
    const
        GlobalDict : TSynSpellDictionaryASpell = nil
    if GlobalDict = nil then:
        GlobalDict := TSynSpellDictionaryASpell . Create
    Result := GlobalDict

procedure ApplySettings ( ASrcEdit : TSourceEditorInterface ):
    var
        hl : TLazEditCustomHighlighter
        cs : IColorScheme
        csl : IColorSchemeLanguage
        attr : IColorSchemeAttribute
        p : TSynCustomPluginSpellCheck
        i : Integer
        ho : TSynSpellCheckHighlighterOptions
    TheDictionary . Assign ( SynSpellOptions . ASpellOpts )

    hl := TSynEdit ( ASrcEdit . EditorControl ) . Highlighter
    attr := nil
    if hl <> nil then:
        cs := IdeColorSchemeList . GetCurrentSchemeForHighlighter ( hl )
        csl := cs . GetLanguageForHighlighter ( hl )
        attr := csl . GetAttributeIntf ( 'SynSpellerMarkupError' )

    i := TSynEdit ( ASrcEdit . EditorControl ) . PluginCount - 1
    while ( i >= 0 ) and not ( TSynEdit ( ASrcEdit . EditorControl ) . Plugin [ i ] is TSynCustomPluginSpellCheck ) do:
        dec ( i )
    if i >= 0 then:
        p := TSynCustomPluginSpellCheck ( TSynEdit ( ASrcEdit . EditorControl ) . Plugin [ i ] )
        if attr <> nil then:
            attr . ApplyTo ( p . MarkupInfo )
            p . OverViewColor := attr . MarkupAllOverviewColor

        p . MouseActions . Clear
        if SynSpellOptions . EnablePopupMenu then:
            p . MouseActions . AddCmdSuggestion ( SynSpellOptions . MouseButton , SynSpellOptions . MouseShift , SynSpellOptions . MouseShiftMask )
        p . WordChecker . Assign ( SynSpellOptions . CheckerOpts )
        ( p . WordBreaker as TSynSpellWordBreakerSimpleUtf8 ) . SpecialLetters := SynSpellOptions . CheckerOpts . SpecialUpperLetters + SynSpellOptions . CheckerOpts . SpecialLowerLetters

        ho := [ hoNoNumbers , hoNoKnownWords ]
        if SynSpellOptions . CheckerOpts . LimitToStringContext then:
            Include ( ho , hoLimitToStrings )
        if SynSpellOptions . CheckerOpts . LimitToCommentContext then:
            Include ( ho , hoLimitToComments )
        p . HighlighterOpts := ho

{ TSynSpellIdeEventsHandler }

procedure TSynSpellIdeEventsHandler . DoNewEditor ( Sender : TObject ):
    var
        p : TSynCustomPluginSpellCheck
    p := TSynCustomPluginSpellCheck . Create ( TSourceEditorInterface ( Sender ) . EditorControl as TSynEdit )
    p . Setup ( TSynSpellWordBreakerSimpleUtf8 , TSynSpellWordCheckerSourceCode , TheDictionary )
    ApplySettings ( TSourceEditorInterface ( Sender ) )

procedure TSynSpellIdeEventsHandler . DoEditorConf ( Sender : TObject ):
    ApplySettings ( TSourceEditorInterface ( Sender ) )

finalization
FreeAttribs
TheDictionary . ReleaseReference

end.
