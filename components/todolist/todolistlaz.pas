{ This file was automatically created by Lazarus. Do not edit!
 This source is only used to compile and install the package.
 }

unit ToDoListLaz

{$warn 5023 off : no warning about unused units}
interface

uses ToDoDlg , ToDoList , ToDoListCore , ToDoListStrConsts , TodoSynMarkup , LazarusPackageIntf

implementation

procedure Register:
    RegisterUnit ( 'ToDoDlg' , @ ToDoDlg . Register )
    RegisterUnit ( 'TodoSynMarkup' , @ TodoSynMarkup . Register )

initialization
RegisterPackage ( 'ToDoListLaz' , @ Register )
end.
