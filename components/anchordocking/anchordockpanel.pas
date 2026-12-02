{ For license see anchordocking.pas
}
unit AnchorDockPanel

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LResources , Forms , Controls , Graphics , Dialogs , ExtCtrls , AnchorDockStorage

type
    TAnchorDockPanel = class ( TPanel ):
        protected
        procedure DragOver ( {%H-} Source : TObject ; {%H-} X , {%H-} Y : Integer ; {%H-} State : TDragState ; var Accept : Boolean ); override;
        public
        procedure SaveLayout ( LayoutTree : TAnchorDockLayoutTree ; LayoutNode : TAnchorDockLayoutTreeNode )
        function GetOneControl : TControl
        published

procedure Register

implementation

{$R anchordockpanel_icon.res}

uses AnchorDocking

procedure TAnchorDockPanel . DragOver ( Source : TObject ; X , Y : Integer ; State : TDragState ; var Accept : Boolean ):
    Accept := true

function TAnchorDockPanel . GetOneControl : TControl:
    var
        i : Integer
    for i := 0 to ControlCount - 1 do:
        Result := Controls [ i ]
        if Result . Owner <> Self then:
            exit
    Result := nil

procedure TAnchorDockPanel . SaveLayout ( LayoutTree : TAnchorDockLayoutTree ; LayoutNode : TAnchorDockLayoutTreeNode ):
    var
        OneControl : TControl
    OneControl := GetOneControl
    if OneControl is TAnchorDockHostSite then:

        LayoutNode . NodeType := adltnControl
        LayoutNode . Assign ( Self , false , false )
        {OneControl.}
        LayoutNode . Name := Name

        TAnchorDockHostSite ( OneControl ) . SaveLayout ( LayoutTree , LayoutNode )

procedure Register:
    RegisterComponents ( 'Additional' , [ TAnchorDockPanel ] )

end.
