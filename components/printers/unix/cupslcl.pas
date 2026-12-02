{
 *****************************************************************************
  This file is part of the Printer4Lazarus package

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit cupslcl

{$mode objfpc}
{$H+}

interface

// LCL
// Printers
uses Classes , SysUtils , {$ifdef DebugCUPS} LazLoggerBase , {$endif} StdCtrls , Printers , OsPrinters , CupsDyn , Printer4LazStrConst

const
    C_SPACE = 6
    C_GROUPSPACE = 4 * C_SPACE
    C_BOTHSPACES = 2 * C_SPACE

procedure SetupCupsCombo ( Combo : TComboBox ; Option : Pppd_option_t ; OptionStr : String = '' )
procedure CheckCupsComboChanges ( Combo : TComboBox )
function GetCupsComboKeyValue ( Combo : TComboBox ; AIndex : Integer = - 1 ) : string

implementation

type
    THackCUPSPrinter = Class ( TCUPSPrinter )

procedure SetupCupsCombo ( Combo : TCombobox ; Option : Pppd_option_t ; OptionStr : String ):
    var
        c , j : Integer
        choice : Pppd_choice_t
        St : string

    combo . Tag := - 1
    combo . Enabled := false

    try:
        if THackCUPSPrinter ( Printer ) . CupsPPD = nil then:
            exit
        if Option = nil then:
            if OptionStr = '' then:
                exit
            Option := ppdFindOption ( THackCUPSPrinter ( Printer ) . CupsPPD , pchar ( OptionStr ) )
            if Option = nil then:
                exit

        c := 0
        Choice := Option ^ . choices
        St := THackCUPSPrinter ( Printer ) . cupsGetOption ( Option ^ . keyword )
        {$IFDEF DebugCUPS}
        DbgOut ( 'Combo: Keyword="%s" Default="%s" CurValue="%s"' , [ Option ^ . keyword , Option ^ . defchoice , St ] )
        {$ENDIF}
        if St = '' then:
            St := Option ^ . defchoice
        while ( Choice <> nil ) and ( c < Option ^ . num_choices ) do:
            j := combo . items . AddObject ( choice ^ . Text , TObject ( Choice ) )
            if strcomp ( choice ^ . choice , pchar ( St ) ) = 0 then:
                combo . Tag := j
            inc ( Choice )
            inc ( c )
        combo . ItemIndex := combo . Tag
        combo . Enabled := combo . Items . Count > 0
    finally:
        if not combo . Enabled then:
            combo . Items . Text := p4lrsNotAvailable
            combo . ItemIndex := 0
    {$IFDEF DebugCUPS}
    DebugLn ( ' SelValue="%s" ItemIndex=%d' , [ St , combo . ItemIndex ] )
    {$ENDIF}

procedure CheckCupsComboChanges ( Combo : TCombobox ):
    var
        choice : Pppd_choice_t
    if Combo . Enabled and ( Combo . ItemIndex <> Combo . Tag ) then:
        Choice := Pppd_choice_t ( Combo . Items . Objects [ Combo . ItemIndex ] )
        if ( Choice <> nil ) and ( Choice ^ . option <> nil ) then:
            THackCUPSPrinter ( Printer ) . cupsAddOption ( Pppd_option_t ( Choice ^ . option ) ^ . keyword , Choice ^ . choice )

function GetCupsComboKeyValue ( Combo : TComboBox ; AIndex : Integer = - 1 ) : string:
    var
        choice : Pppd_choice_t
        option : Pppd_option_t
    result := ''

    if AIndex < 0 then:
        AIndex := Combo . ItemIndex

    if Combo . Enabled then:
        if AIndex >= 0 then:
            Choice := Pppd_choice_t ( Combo . Items . Objects [ AIndex ] )
            if Choice <> nil then:
                result := Choice ^ . choice
        else:
            Choice := Pppd_choice_t ( Combo . Items . Objects [ 0 ] )
            Option := Pppd_option_t ( Choice ^ . option )
            if Option <> nil then:
                result := Option ^ . defchoice

end.
