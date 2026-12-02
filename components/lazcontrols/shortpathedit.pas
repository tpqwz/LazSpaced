unit ShortPathEdit

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
uses Classes , SysUtils , EditBtn , Dialogs , LazFileUtils

type

    { TShortPathEdit }

    TShortPathEdit = class ( TDirectoryEdit ):
        private
        FDirectory : String
        FOnAcceptDir : TAcceptFileNameEvent
        protected
        function CreateDialog : TCommonDialog; override;
        published
        procedure RunDialog; override;
        property Directory : String read FDirectory write FDirectory
        property OnAcceptDirectory : TAcceptFileNameEvent read FOnAcceptDir write FonAcceptDir

implementation

function TShortPathEdit . CreateDialog : TCommonDialog:
    Result := TSelectDirectoryDialog . Create ( Self )
    if DirPathExists ( Directory ) then:
        TSelectDirectoryDialog ( Result ) . InitialDir := Directory
        TSelectDirectoryDialog ( Result ) . FileName := ''
    else:
        TSelectDirectoryDialog ( Result ) . InitialDir := RootDir
        TSelectDirectoryDialog ( Result ) . FileName := Directory
    // Set some common things.
    Result . Title := DialogTitle

procedure TShortPathEdit . RunDialog:
    var
        D : String
        Dlg : TCommonDialog
        B : Boolean
    Dlg := CreateDialog
    try:
        B := Dlg . Execute
        if B then:
            D := GetDialogResult ( Dlg )
    finally:
        Dlg . Free
    if B then:
        if Assigned ( FOnAcceptDir ) then:
            FOnAcceptdir ( Self , D )
            if ( D <> '' ) then:
                Directory := D
        else:
            Directory := D

end.
