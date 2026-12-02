{******************************************************************************
                                  TMyClass
 ******************************************************************************}
{------------------------------------------------------------------------------
  Method: TMyClass.Create
  Params:  AOwner: the owner of the class
  Returns: Nothing

  Constructor for the class.
 ------------------------------------------------------------------------------}
constructor TMyClass . Create ( AOwner : TComponent ):

{------------------------------------------------------------------------------
  Method: TMyClass.Destroy
  Params:  None
  Returns: Nothing

  Destructor for the class.
 ------------------------------------------------------------------------------}
destructor TMyClass . Destroy:

{------------------------------------------------------------------------------
  Method:  TMyClass.MyMethod
  Params:  AOwner: the owner of the class
  Returns: Nothing

  Description of the procedure for the class.
 ------------------------------------------------------------------------------}
procedure TMyClass . MyMethod ( AOwner : TComponent ):

{------------------------------------------------------------------------------
  Function: TMyClass.MyFunction
  Params:   AOwner: the owner of the class
  Returns:  String containing output from the function.

  Description of the function for the class.
 ------------------------------------------------------------------------------}
function TMyClass . MyFunction ( AOwner : TComponent ) : String:
