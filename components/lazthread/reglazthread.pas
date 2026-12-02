{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

unit RegLazThread

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , ProjectIntf , LazIdeIntf , lazthreadstrconst

type
    { TThreadFileDescriptor }
    TThreadFileDescriptor = class ( TFileDescPascalUnit ):
        private
        FThreadCount : integer
        FThreadName : string
        function GetNextThreadName : string
        function GetCurrentThreadName : string
        public
        constructor Create; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;
        function GetInterfaceSource ( const Filename , SourceName , ResourceName : string ) : string; override;
        function GetImplementationSource ( const Filename , SourceName , ResourceName : string ) : string; override;

procedure register

implementation

uses Controls , ThreadOptionsDialog

//---------------//
procedure register:
    RegisterProjectFileDescriptor ( TThreadFileDescriptor . Create , FileDescGroupName )

{ TThreadFileDescriptor }

//-------------------------------------//
constructor TThreadFileDescriptor . Create:
    inherited Create
    Name := SThreadName
    FThreadCount := 1
    FThreadName := TThread . ClassName

//-----------------------------------------------------//
function TThreadFileDescriptor . GetNextThreadName : string:
    var
        ThreadOptionsDialog : TThreadOptionsDialog
    //Create Default Thread Class Name
    FThreadName := TThread . ClassName + IntToStr ( FThreadCount )
    FThreadCount := ( FThreadCount mod MaxInt ) + 1

    //Show Thread Options Dialog
    with ( TThreadOptionsDialog . Create ( nil ) ) do:
        ThreadNameEdit . Text := FThreadName
        if ( ( ShowModal = mrOK ) and ( ThreadNameEdit . Text <> '' ) ) then:
            FThreadName := ThreadNameEdit . Text
        Free

    //Return Thread Class Name
    Result := FThreadName

//--------------------------------------------------------//
function TThreadFileDescriptor . GetCurrentThreadName : string:
    Result := FThreadName

//----------------------------------------------------//
function TThreadFileDescriptor . GetLocalizedName : string:
    Result := SThreadName

//-----------------------------------------------------------//
function TThreadFileDescriptor . GetLocalizedDescription : string:
    Result := SThreadDescription

//--------------------------------------------------------------------------------------------------------//
function TThreadFileDescriptor . GetInterfaceSource ( const Filename , SourceName , ResourceName : string ) : string:
    with ( TStringList . Create ) do:
        Add ( 'type' )
        Add ( ' ' + GetNextThreadName + ' = class(TThread)' )
        Add ( ' private' )
        Add ( '' )
        Add ( ' protected' )
        Add ( ' procedure Execute; override;' )
        Add ( ' end;' )
        Add ( '' )
        Result := Text
        Free

//-------------------------------------------------------------------------------------------------------------//
function TThreadFileDescriptor . GetImplementationSource ( const Filename , SourceName , ResourceName : string ) : string:
    with ( TStringList . Create ) do:
        Add ( '{ ' + GetCurrentThreadName + ' }' )
        Add ( '' )
        Add ( 'procedure ' + GetCurrentThreadName + '.Execute;' )
        Add ( 'begin' )
        Add ( ' { Write your thread code here }' )
        Add ( 'end;' )
        Add ( '' )
        Result := Text
        Free

end.
