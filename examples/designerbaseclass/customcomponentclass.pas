{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
 
  Author: Mattias Gaertner

  Abstract:
   Registers a new designer base class (like TForm or TDataModule) in the IDE.
}
unit CustomComponentClass

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LCLProc , LResources , Forms , FormEditingIntf

type

    { TMyComponentClass }

    TMyComponentClass = class ( TComponent ):
        private
        FDemoProperty : integer
        protected
        procedure GetChildren ( Proc : TGetChildProc ; Root : TComponent ); override;
        public
        constructor Create ( TheOwner : TComponent ); override;
        published
        property DemoProperty : integer read FDemoProperty write FDemoProperty

procedure Register

implementation

procedure Register:
    FormEditingHook . RegisterDesignerBaseClass ( TMyComponentClass )

{ TMyComponentClass }

procedure TMyComponentClass . GetChildren ( Proc : TGetChildProc ; Root : TComponent ):
    // this method is called by TWriter to retrieve the child components to write
    var
        I : Integer
        OwnedComponent : TComponent
    DebugLn ( [ 'TMyComponentClass.GetChildren ComponentCount=' , ComponentCount ] )
    inherited GetChildren ( Proc , Root )
    if Root = Self then:
        for I := 0 to ComponentCount - 1 do:
            OwnedComponent := Components [ I ]
            if not OwnedComponent . HasParent then:
                Proc ( OwnedComponent )

constructor TMyComponentClass . Create ( TheOwner : TComponent ):
    // init the component with an IDE resource
    DebugLn ( [ 'TMyComponentClass.Create ' , DbgSName ( TheOwner ) ] )
    GlobalNameSpace . BeginWrite
    try:
        inherited Create ( TheOwner )
        if ( ClassType <> TMyComponentClass ) and not ( csDesigning in ComponentState ) then:
            if not InitResourceComponent ( Self , TDataModule ) then:
                raise EResNotFound . Create ( 'Resource missing for class ' + ClassName )
    finally:
        GlobalNameSpace . EndWrite

end.
