program unitdots . tprogramdots1:
    // defines program namespace unitdots

    {$mode objfpc}
    {$H+}

    {declaration:unitdots.dot}
    {declaration:unitdots.tprogramdots1.unitdots}
    {declaration:unitdots.tprogramdots1.unitdots.nsA}
    {declaration:unitdots.tprogramdots1.unitdots.nsA.nsAA}
    {declaration:unitdots.nsA.nsAA.nsAAA}
    uses dot , unitdots . nsA . nsAA . nsAAA

    type
        {declaration:unitdots.dot.tcolor}
        TPrgColor = dot . tcolor
        {declaration:tprgcolor}
        TStrange = unitdots . tprogramdots1 . tprgcolor
