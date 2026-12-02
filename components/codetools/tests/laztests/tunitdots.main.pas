unit tunitdots . main

{$mode objfpc}
{$H+}

interface

uses unitdots . dot , unitdots
// unit names (with or without namespaces) win over used interface identifiers
// even though the 'unitdots.dot' is left of 'unitdots'

implementation

begin:
    {declaration:tunitdots.main.unitdots}
    {declaration!:tunitdots.main.unitdots.dot}
    {declaration:unitdots.dot.test}
    unitdots . dot . test := 3
    {declaration:tunitdots.main.unitdots}
    {declaration!:tunitdots.main.unitdots.dot}
    {declaration:unitdots.dot.foo}
    unitdots . dot . foo := 4
    //unitdots.dot.bar:='5'; fail!
    {declaration:unitdots.my}
    unitdots . my := false
