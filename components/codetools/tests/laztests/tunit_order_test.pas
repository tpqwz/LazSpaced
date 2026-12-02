unit tunit_order_test

{$mode objfpc}
{$H+}

interface

uses unit_order_a , unit_order_b

implementation

begin:
    {declaration:unit_order_b.v}
    unit_order_b . v := 3
    {declaration:unit_order_b.v}
    v := 3
    {declaration:unit_order_a.v}
    unit_order_a . v := '3'
