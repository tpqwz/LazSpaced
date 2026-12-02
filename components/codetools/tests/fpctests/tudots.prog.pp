{%norun}
program tudots . prog:

    {$mode delphi}

    uses tudots

    // this should not fail although we have a namespace tudots and a unit tudots
    { todo declaration:tudots.dot.test}
    tudots . dot . test := 1
