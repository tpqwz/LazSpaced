unit SynUniReg

(*

Tom Lisjac <vlx@users.sourceforge.net> http://theseus.sf.net
  Initially adapted for use with Lazarus and FPC - 2003-06-12
  Changes can be found by searching for: ////TL
  Issues that need review are flagged with one or more ! suffixes after TL
*)
interface

{$I SynEdit.inc}

uses componenteditors , Classes , SynUniHighlighter , SynUniDesigner , synunistrconst

type
    ////TL! TDefaultEditor doesn't appear to exist... changed to TDefaultComponentEditor
    ////TL! TSynUniEditor = class(TDefaultEditor)
    TSynUniEditor = class ( TDefaultComponentEditor ):
        procedure Edit; override;
        procedure ExecuteVerb ( Index : Integer ); override;
        function GetVerb ( Index : Integer ) : string; override;
        function GetVerbCount : Integer; override;

procedure Register

implementation

procedure Register:
    // ToDo: port the component editor to lazarus and register it
    //RegisterComponentEditor(TSynUniSyn, TSynUniEditor);

{ TSynUniEditor }

procedure TSynUniEditor . Edit:
    ////TL explicitly passed null string to the formerly optional parm
    TSynUniDesigner . EditHighlighter ( Component as TSynUniSyn , '' )

procedure TSynUniEditor . ExecuteVerb ( Index : Integer ):
    Edit

function TSynUniEditor . GetVerb ( Index : Integer ) : string:
    ////TL resourcestring
    ////TL  sEditUni = 'Edit ...';
    Result := sEditUni

function TSynUniEditor . GetVerbCount : Integer:
    Result := 1

end.
