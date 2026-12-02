{
 *****************************************************************************
 *                                                                           *
 *  This file is part of the Lazarus Component Library (LCL)                 *
 *                                                                           *
 *  See the file COPYING.LCL, included in this distribution,                 *
 *  for details about the copyright.                                         *
 *                                                                           *
 *  This program is distributed in the hope that it will be useful,          *
 *  but WITHOUT ANY WARRANTY; without even the implied warranty of           *
 *  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.                     *
 *                                                                           *
 *****************************************************************************
 
  LCL Test 1_2

  Showing a form at 0,0,320,240 with a single button at 100,80,75x25
}
program test1_2button:

    {$mode objfpc}
    {$H+}

    uses Interfaces , FPCAdds , LazLogger , LCLType , Classes , Controls , Forms , TypInfo , LMessages , stdctrls

    type

        { TForm1 }

        TForm1 = class ( TForm ):
            Button1 : TButton
            procedure Button1ChangeBounds ( Sender : TObject )
            procedure Button1Click ( Sender : TObject )
            procedure Button1Enter ( Sender : TObject )
            procedure Button1Exit ( Sender : TObject )
            procedure Button1KeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
            procedure Button1KeyPress ( Sender : TObject ; var Key : char )
            procedure Button1KeyUp ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
            procedure Button1MouseDown ( Sender : TOBject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer )
            procedure Button1MouseEnter ( Sender : TObject )
            procedure Button1MouseLeave ( Sender : TObject )
            procedure Button1MouseMove ( Sender : TObject ; Shift : TShiftState ; X , Y : Integer )
            procedure Button1MouseUp ( Sender : TOBject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer )
            procedure Button1Resize ( Sender : TObject )
            procedure Form1Activate ( Sender : TObject )
            procedure Form1ChangeBounds ( Sender : TObject )
            procedure Form1Click ( Sender : TObject )
            procedure Form1Close ( Sender : TObject ; var CloseAction : TCloseAction )
            procedure Form1CloseQuery ( Sender : TObject ; var CanClose : boolean )
            procedure Form1Create ( Sender : TObject )
            procedure Form1Deactivate ( Sender : TObject )
            procedure Form1Enter ( Sender : TObject )
            procedure Form1Exit ( Sender : TObject )
            function Form1Help ( Command : Word ; Data : PtrInt ; var CallHelp : Boolean ) : Boolean
            procedure Form1Hide ( Sender : TObject )
            procedure Form1KeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
            procedure Form1KeyPress ( Sender : TObject ; var Key : char )
            procedure Form1MouseDown ( Sender : TOBject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer )
            procedure Form1MouseEnter ( Sender : TObject )
            procedure Form1MouseLeave ( Sender : TObject )
            procedure Form1MouseMove ( Sender : TObject ; Shift : TShiftState ; X , Y : Integer )
            procedure Form1MouseUp ( Sender : TOBject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer )
            procedure Form1MouseWheel ( Sender : TObject ; Shift : TShiftState ; WheelDelta : Integer ; MousePos : TPoint ; var Handled : Boolean )
            procedure Form1MouseWheelDown ( Sender : TObject ; Shift : TShiftState ; MousePos : TPoint ; var Handled : Boolean )
            procedure Form1MouseWheelUp ( Sender : TObject ; Shift : TShiftState ; MousePos : TPoint ; var Handled : Boolean )
            procedure Form1Paint ( Sender : TObject )
            procedure Form1Resize ( Sender : TObject )
            procedure Form1Shortcut ( var Msg : TLMKey ; var Handled : Boolean )
            procedure Form1Show ( Sender : TObject )
            procedure Form1UTF8KeyPress ( Sender : TObject ; var UTF8Key : TUTF8Char )
            public
            constructor Create ( TheOwner : TComponent ); override;

        { TForm1 }

    procedure TForm1 . Button1ChangeBounds ( Sender : TObject ):
        debugln ( 'TForm1.Button1ChangeBounds ' , DbgSName ( Sender ) , ' Bounds=' , dbgs ( TControl ( Sender ) . BoundsRect ) )

    procedure TForm1 . Button1Click ( Sender : TObject ):
        debugln ( 'TForm1.Button1Click ' , DbgSName ( Sender ) )

    procedure TForm1 . Button1Enter ( Sender : TObject ):
        debugln ( 'TForm1.Button1Enter ' , DbgSName ( Sender ) )

    procedure TForm1 . Button1Exit ( Sender : TObject ):
        debugln ( 'TForm1.Button1Exit ' , DbgSName ( Sender ) )

    procedure TForm1 . Button1KeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
        Debugln ( 'TForm1.Button1KeyDown ' , DbgSName ( Sender ) , ' Key=' , dbgs ( Key ) , ' Shift=' , dbgs ( Shift ) )

    procedure TForm1 . Button1KeyPress ( Sender : TObject ; var Key : char ):
        debugln ( 'TForm1.Button1KeyPress ' , DbgSName ( Sender ) , ' Key=' , DbgStr ( Key ) )

    procedure TForm1 . Button1KeyUp ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
        Debugln ( 'TForm1.Button1KeyUp ' , DbgSName ( Sender ) , ' Key=' , dbgs ( Key ) , ' Shift=' , dbgs ( Shift ) )

    procedure TForm1 . Button1MouseDown ( Sender : TOBject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
        debugln ( 'TForm1.Button1MouseDown ' , DbgSName ( Sender ) , ' Button=' , GetEnumName ( TypeInfo ( TMouseButton ) , ord ( Button ) ) , ' X=' , dbgs ( X ) , ' Y=' , dbgs ( Y ) , ' Shift=' , dbgs ( Shift ) )

    procedure TForm1 . Button1MouseEnter ( Sender : TObject ):
        debugln ( 'TForm1.Button1MouseEnter ' , DbgSName ( Sender ) )

    procedure TForm1 . Button1MouseLeave ( Sender : TObject ):
        debugln ( 'TForm1.Button1MouseLeave ' , DbgSName ( Sender ) )

    procedure TForm1 . Button1MouseMove ( Sender : TObject ; Shift : TShiftState ; X , Y : Integer ):
        debugln ( 'TForm1.Button1MouseMove ' , DbgSName ( Sender ) , ' X=' , dbgs ( X ) , ' Y=' , dbgs ( Y ) , ' Shift=' , dbgs ( Shift ) )

    procedure TForm1 . Button1MouseUp ( Sender : TOBject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
        debugln ( 'TForm1.Button1MouseUp ' , DbgSName ( Sender ) , ' Button=' , GetEnumName ( TypeInfo ( TMouseButton ) , ord ( Button ) ) , ' X=' , dbgs ( X ) , ' Y=' , dbgs ( Y ) , ' Shift=' , dbgs ( Shift ) )

    procedure TForm1 . Button1Resize ( Sender : TObject ):
        debugln ( 'TForm1.Button1Resize ' , DbgSName ( Sender ) , ' Bounds=' , dbgs ( TControl ( Sender ) . BoundsRect ) )

    procedure TForm1 . Form1Activate ( Sender : TObject ):
        debugln ( 'TForm1.Form1Activate ' , DbgSName ( Sender ) )

    procedure TForm1 . Form1ChangeBounds ( Sender : TObject ):
        debugln ( 'TForm1.Form1ChangeBounds ' , DbgSName ( Sender ) , ' Bounds=' , dbgs ( BoundsRect ) )

    procedure TForm1 . Form1Click ( Sender : TObject ):
        debugln ( 'TForm1.Form1Click ' , DbgSName ( Sender ) )

    procedure TForm1 . Form1Close ( Sender : TObject ; var CloseAction : TCloseAction ):
        debugln ( 'TForm1.Form1Close ' , DbgSName ( Sender ) , ' CloseAction=' , GetEnumName ( TypeInfo ( TCloseAction ) , ord ( CloseAction ) ) )

    procedure TForm1 . Form1CloseQuery ( Sender : TObject ; var CanClose : boolean ):
        debugln ( 'TForm1.Form1CloseQuery ' , DbgSName ( Sender ) , ' CanClose' , dbgs ( CanClose ) )

    procedure TForm1 . Form1Create ( Sender : TObject ):
        debugln ( 'TForm1.Form1Create ' , DbgSName ( Sender ) )
        Button1 := TButton . Create ( Self )
        with Button1 do:
            Name := 'Button1'
            SetBounds ( 100 , 80 , 75 , 25 )
            Parent := Self
            OnChangeBounds := @ Button1ChangeBounds
            OnClick := @ Button1Click
            OnEnter := @ Button1Enter
            OnExit := @ Button1Exit
            OnKeyDown := @ Button1KeyDown
            OnKeyPress := @ Button1KeyPress
            OnKeyUp := @ Button1KeyUp
            OnMouseDown := @ Button1MouseDown
            OnMouseEnter := @ Button1MouseEnter
            OnMouseLeave := @ Button1MouseLeave
            OnMouseMove := @ Button1MouseMove
            OnMouseUp := @ Button1MouseUp
            OnResize := @ Button1Resize

    procedure TForm1 . Form1Deactivate ( Sender : TObject ):
        debugln ( 'TForm1.Form1Deactivate ' , DbgSName ( Sender ) )

    procedure TForm1 . Form1Enter ( Sender : TObject ):
        debugln ( 'TForm1.Form1Enter ' , DbgSName ( Sender ) )

    procedure TForm1 . Form1Exit ( Sender : TObject ):
        debugln ( 'TForm1.Form1Exit ' , DbgSName ( Sender ) )

    function TForm1 . Form1Help ( Command : Word ; Data : PtrInt ; var CallHelp : Boolean ) : Boolean:
        debugln ( 'TForm1.Form1Help Command=' , dbgs ( Command ) , ' Data=' , HexStr ( Cardinal ( Data ) , 8 ) , ' CallHelp=' , dbgs ( CallHelp ) )
        Result := false

    procedure TForm1 . Form1Hide ( Sender : TObject ):
        debugln ( 'TForm1.Form1Hide ' , DbgSName ( Sender ) )

    procedure TForm1 . Form1KeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
        Debugln ( 'TForm1.Form1KeyDown ' , DbgSName ( Sender ) , ' Key=' , dbgs ( Key ) , ' Shift=' , dbgs ( Shift ) )

    procedure TForm1 . Form1KeyPress ( Sender : TObject ; var Key : char ):
        debugln ( 'TForm1.Form1KeyPress ' , DbgSName ( Sender ) , ' Key=' , DbgStr ( Key ) )

    procedure TForm1 . Form1MouseDown ( Sender : TOBject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
        debugln ( 'TForm1.Form1MouseDown ' , DbgSName ( Sender ) , ' Button=' , GetEnumName ( TypeInfo ( TMouseButton ) , ord ( Button ) ) , ' X=' , dbgs ( X ) , ' Y=' , dbgs ( Y ) , ' Shift=' , dbgs ( Shift ) )

    procedure TForm1 . Form1MouseEnter ( Sender : TObject ):
        debugln ( 'TForm1.Form1MouseEnter ' , DbgSName ( Sender ) )

    procedure TForm1 . Form1MouseLeave ( Sender : TObject ):
        debugln ( 'TForm1.Form1MouseLeave ' , DbgSName ( Sender ) )

    procedure TForm1 . Form1MouseMove ( Sender : TObject ; Shift : TShiftState ; X , Y : Integer ):
        debugln ( 'TForm1.Form1MouseMove ' , DbgSName ( Sender ) , ' X=' , dbgs ( X ) , ' Y=' , dbgs ( Y ) , ' Shift=' , dbgs ( Shift ) )

    procedure TForm1 . Form1MouseUp ( Sender : TOBject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
        debugln ( 'TForm1.Form1MouseUp ' , DbgSName ( Sender ) , ' Button=' , GetEnumName ( TypeInfo ( TMouseButton ) , ord ( Button ) ) , ' X=' , dbgs ( X ) , ' Y=' , dbgs ( Y ) , ' Shift=' , dbgs ( Shift ) )

    procedure TForm1 . Form1MouseWheel ( Sender : TObject ; Shift : TShiftState ; WheelDelta : Integer ; MousePos : TPoint ; var Handled : Boolean ):
        debugln ( 'TForm1.Form1MouseWheel ' , DbgSName ( Sender ) , ' WheelDelta=' , dbgs ( WheelDelta ) , ' MousePos=' , dbgs ( MousePos ) , ' Handled=' , dbgs ( Handled ) , ' Shift=' , dbgs ( Shift ) )

    procedure TForm1 . Form1MouseWheelDown ( Sender : TObject ; Shift : TShiftState ; MousePos : TPoint ; var Handled : Boolean ):
        debugln ( 'TForm1.Form1MouseWheelDown ' , DbgSName ( Sender ) , ' MousePos=' , dbgs ( MousePos ) , ' Handled=' , dbgs ( Handled ) , ' Shift=' , dbgs ( Shift ) )

    procedure TForm1 . Form1MouseWheelUp ( Sender : TObject ; Shift : TShiftState ; MousePos : TPoint ; var Handled : Boolean ):
        debugln ( 'TForm1.Form1MouseWheelUp ' , DbgSName ( Sender ) , ' MousePos=' , dbgs ( MousePos ) , ' Handled=' , dbgs ( Handled ) , ' Shift=' , dbgs ( Shift ) )

    procedure TForm1 . Form1Paint ( Sender : TObject ):
        debugln ( 'TForm1.Form1Paint ' , DbgSName ( Sender ) )

    procedure TForm1 . Form1Resize ( Sender : TObject ):
        debugln ( 'TForm1.Form1Resize ' , DbgSName ( Sender ) , ' Bounds=' , dbgs ( TControl ( Sender ) . BoundsRect ) )

    procedure TForm1 . Form1Shortcut ( var Msg : TLMKey ; var Handled : Boolean ):
        debugln ( 'TForm1.Form1Shortcut Msg.CharCode=' , dbgs ( Msg . CharCode ) , ' Handled=' , dbgs ( Handled ) )

    procedure TForm1 . Form1Show ( Sender : TObject ):
        debugln ( 'TForm1.Form1Show ' , DbgSName ( Sender ) )

    procedure TForm1 . Form1UTF8KeyPress ( Sender : TObject ; var UTF8Key : TUTF8Char ):
        debugln ( 'TForm1.Form1UTF8KeyPress ' , DbgSName ( Sender ) , ' UTF8Key="' , DbgStr ( UTF8Key ) , '"' )

    constructor TForm1 . Create ( TheOwner : TComponent ):
        OnActivate := @ Form1Activate
        OnChangeBounds := @ Form1ChangeBounds
        OnClick := @ Form1Click
        OnClose := @ Form1Close
        OnCloseQuery := @ Form1CloseQuery
        OnCreate := @ Form1Create
        OnDeactivate := @ Form1Deactivate
        OnEnter := @ Form1Enter
        OnExit := @ Form1Exit
        OnHelp := @ Form1Help
        OnHide := @ Form1Hide
        OnKeyDown := @ Form1KeyDown
        OnKeyDown := @ Form1KeyDown
        OnKeyPress := @ Form1KeyPress
        OnMouseDown := @ Form1MouseDown
        OnMouseEnter := @ Form1MouseEnter
        OnMouseLeave := @ Form1MouseLeave
        OnMouseMove := @ Form1MouseMove
        OnMouseUp := @ Form1MouseUp
        OnMouseWheel := @ Form1MouseWheel
        OnMouseWheelDown := @ Form1MouseWheelDown
        OnMouseWheelUp := @ Form1MouseWheelUp
        OnPaint := @ Form1Paint
        OnResize := @ Form1Resize
        OnShortcut := @ Form1Shortcut
        OnShow := @ Form1Show
        OnUTF8KeyPress := @ Form1UTF8KeyPress
        inherited Create ( TheOwner )

        Name := 'Form1'
        Caption := 'test1_2button'
        SetBounds ( 100 , 90 , 200 , 250 )

    var
        Form1 : TForm1 = nil
    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
