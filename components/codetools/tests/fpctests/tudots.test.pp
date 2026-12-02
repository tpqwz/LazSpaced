{ %fail }
unit tudots . test

interface

// this must fail
var
    { todo declaration:-}
    test : tudots . dot . next . ttest

implementation

{declaration:tudots.dot.next}
uses tudots . dot . next

end.
