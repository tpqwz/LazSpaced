{-------------------------------------------------------------------------------
The contents of this file are subject to the Mozilla Public License
Version 1.1 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at
http://www.mozilla.org/MPL/

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License for
the specific language governing rights and limitations under the License.

Alternatively, the contents of this file may be used under the terms of the
GNU General Public License Version 2 or later (the "GPL"), in which case
the provisions of the GPL are applicable instead of those above.
If you wish to allow use of your version of this file only under the terms
of the GPL and not to allow others to use your version of this file
under the MPL, indicate your decision by deleting the provisions above and
replace them with the notice and other provisions required by the GPL.
If you do not delete the provisions above, a recipient may use your version
of this file under either the MPL or the GPL.

-------------------------------------------------------------------------------}

(*
 visit the following URL for more information
 http://www.unicode.org/Public/UNIDATA/EastAsianWidth.txt
 http://unicode.org/reports/tr11/

 Updated "case of" to
    # EastAsianWidth-16.0.0.txt

  Marking the following Ambigious Codepoints as wide:
    3248..324F
  Marking the following not existing Codepoints as wide:
    2E9A
    2EF4..2EFF
    2FD6..2FF0
    3097..3098
    3100..3104
    3130
    318F
    31E6..31EE
    321F
    A48C..A48F
    FE53
    FE67

*)

unit SynEditTextDoubleWidthChars

{$I synedit.inc}

interface

uses {$ifdef windows} {$IFDEF SynForceDoubeWidthHack} Windows , {$endif} {$endif} Classes , SysUtils , LazSynEditText

type

    { SynEditTextDoubleWidthChars }

    SynEditStringDoubleWidthChars = class ( TSynEditStringsLinked ):
        protected
        procedure DoGetPhysicalCharWidths ( Line : PChar ; LineLen , Index : Integer ; PWidths : PPhysicalCharWidth ); override;

implementation

{$IFDEF SynForceDoubeWidthHack}
type
    {  For more information, see UAX #11: East Asian Width,
   at http://www.unicode.org/reports/tr11/
  EastAsianWidth-7.0.0.txt
# Date: 2014-02-28, 23:15:00 GMT [KW, LI]
# This file is an informative contributory data file in the
# Unicode Character Database.
}
    TCharWidth = ( cwN , cwA , cwH , cwW , cwF , cwNa )
    TCharRange = record:
        l , h : Integer
        l8 : Int64
        // utf8 encoding. UTF8 character is no longer that 6-bytes
        h8 : Int64
        // utf8 encoding
        w : TCharWidth

var
    cjkarr : array of TCharRange = nil

procedure InitCJKWidth:
    // Copyright (c) 1991-2014 Unicode, Inc.
    // For terms of use, see http://www.unicode.org/terms_of_use.html
    // this part is automatically generated based on EastAsianWidth.txt
    SetLength ( cjkarr , 222 )
    SetLength ( cjkarr , 222 )
    with cjkarr [ 0 ] do:
        l := 32
        h := 126
        w := cwNa
        l8 := $20
        h8 := $7E
    with cjkarr [ 1 ] do:
        l := 161
        h := 161
        w := cwA
        l8 := $C2A1
        h8 := $C2A1
    with cjkarr [ 2 ] do:
        l := 162
        h := 163
        w := cwNa
        l8 := $C2A2
        h8 := $C2A3
    with cjkarr [ 3 ] do:
        l := 164
        h := 164
        w := cwA
        l8 := $C2A4
        h8 := $C2A4
    with cjkarr [ 4 ] do:
        l := 165
        h := 166
        w := cwNa
        l8 := $C2A5
        h8 := $C2A6
    with cjkarr [ 5 ] do:
        l := 167
        h := 168
        w := cwA
        l8 := $C2A7
        h8 := $C2A8
    with cjkarr [ 6 ] do:
        l := 170
        h := 170
        w := cwA
        l8 := $C2AA
        h8 := $C2AA
    with cjkarr [ 7 ] do:
        l := 172
        h := 172
        w := cwNa
        l8 := $C2AC
        h8 := $C2AC
    with cjkarr [ 8 ] do:
        l := 173
        h := 174
        w := cwA
        l8 := $C2AD
        h8 := $C2AE
    with cjkarr [ 9 ] do:
        l := 175
        h := 175
        w := cwNa
        l8 := $C2AF
        h8 := $C2AF
    with cjkarr [ 10 ] do:
        l := 176
        h := 180
        w := cwA
        l8 := $C2B0
        h8 := $C2B4
    with cjkarr [ 11 ] do:
        l := 182
        h := 186
        w := cwA
        l8 := $C2B6
        h8 := $C2BA
    with cjkarr [ 12 ] do:
        l := 188
        h := 191
        w := cwA
        l8 := $C2BC
        h8 := $C2BF
    with cjkarr [ 13 ] do:
        l := 198
        h := 198
        w := cwA
        l8 := $C386
        h8 := $C386
    with cjkarr [ 14 ] do:
        l := 208
        h := 208
        w := cwA
        l8 := $C390
        h8 := $C390
    with cjkarr [ 15 ] do:
        l := 215
        h := 216
        w := cwA
        l8 := $C397
        h8 := $C398
    with cjkarr [ 16 ] do:
        l := 222
        h := 225
        w := cwA
        l8 := $C39E
        h8 := $C3A1
    with cjkarr [ 17 ] do:
        l := 230
        h := 230
        w := cwA
        l8 := $C3A6
        h8 := $C3A6
    with cjkarr [ 18 ] do:
        l := 232
        h := 234
        w := cwA
        l8 := $C3A8
        h8 := $C3AA
    with cjkarr [ 19 ] do:
        l := 236
        h := 237
        w := cwA
        l8 := $C3AC
        h8 := $C3AD
    with cjkarr [ 20 ] do:
        l := 240
        h := 240
        w := cwA
        l8 := $C3B0
        h8 := $C3B0
    with cjkarr [ 21 ] do:
        l := 242
        h := 243
        w := cwA
        l8 := $C3B2
        h8 := $C3B3
    with cjkarr [ 22 ] do:
        l := 247
        h := 250
        w := cwA
        l8 := $C3B7
        h8 := $C3BA
    with cjkarr [ 23 ] do:
        l := 252
        h := 252
        w := cwA
        l8 := $C3BC
        h8 := $C3BC
    with cjkarr [ 24 ] do:
        l := 254
        h := 254
        w := cwA
        l8 := $C3BE
        h8 := $C3BE
    with cjkarr [ 25 ] do:
        l := 257
        h := 257
        w := cwA
        l8 := $C481
        h8 := $C481
    with cjkarr [ 26 ] do:
        l := 273
        h := 273
        w := cwA
        l8 := $C491
        h8 := $C491
    with cjkarr [ 27 ] do:
        l := 275
        h := 275
        w := cwA
        l8 := $C493
        h8 := $C493
    with cjkarr [ 28 ] do:
        l := 283
        h := 283
        w := cwA
        l8 := $C49B
        h8 := $C49B
    with cjkarr [ 29 ] do:
        l := 294
        h := 295
        w := cwA
        l8 := $C4A6
        h8 := $C4A7
    with cjkarr [ 30 ] do:
        l := 299
        h := 299
        w := cwA
        l8 := $C4AB
        h8 := $C4AB
    with cjkarr [ 31 ] do:
        l := 305
        h := 307
        w := cwA
        l8 := $C4B1
        h8 := $C4B3
    with cjkarr [ 32 ] do:
        l := 312
        h := 312
        w := cwA
        l8 := $C4B8
        h8 := $C4B8
    with cjkarr [ 33 ] do:
        l := 319
        h := 322
        w := cwA
        l8 := $C4BF
        h8 := $C582
    with cjkarr [ 34 ] do:
        l := 324
        h := 324
        w := cwA
        l8 := $C584
        h8 := $C584
    with cjkarr [ 35 ] do:
        l := 328
        h := 331
        w := cwA
        l8 := $C588
        h8 := $C58B
    with cjkarr [ 36 ] do:
        l := 333
        h := 333
        w := cwA
        l8 := $C58D
        h8 := $C58D
    with cjkarr [ 37 ] do:
        l := 338
        h := 339
        w := cwA
        l8 := $C592
        h8 := $C593
    with cjkarr [ 38 ] do:
        l := 358
        h := 359
        w := cwA
        l8 := $C5A6
        h8 := $C5A7
    with cjkarr [ 39 ] do:
        l := 363
        h := 363
        w := cwA
        l8 := $C5AB
        h8 := $C5AB
    with cjkarr [ 40 ] do:
        l := 462
        h := 462
        w := cwA
        l8 := $C78E
        h8 := $C78E
    with cjkarr [ 41 ] do:
        l := 464
        h := 464
        w := cwA
        l8 := $C790
        h8 := $C790
    with cjkarr [ 42 ] do:
        l := 466
        h := 466
        w := cwA
        l8 := $C792
        h8 := $C792
    with cjkarr [ 43 ] do:
        l := 468
        h := 468
        w := cwA
        l8 := $C794
        h8 := $C794
    with cjkarr [ 44 ] do:
        l := 470
        h := 470
        w := cwA
        l8 := $C796
        h8 := $C796
    with cjkarr [ 45 ] do:
        l := 472
        h := 472
        w := cwA
        l8 := $C798
        h8 := $C798
    with cjkarr [ 46 ] do:
        l := 474
        h := 474
        w := cwA
        l8 := $C79A
        h8 := $C79A
    with cjkarr [ 47 ] do:
        l := 476
        h := 476
        w := cwA
        l8 := $C79C
        h8 := $C79C
    with cjkarr [ 48 ] do:
        l := 593
        h := 593
        w := cwA
        l8 := $C991
        h8 := $C991
    with cjkarr [ 49 ] do:
        l := 609
        h := 609
        w := cwA
        l8 := $C9A1
        h8 := $C9A1
    with cjkarr [ 50 ] do:
        l := 708
        h := 708
        w := cwA
        l8 := $CB84
        h8 := $CB84
    with cjkarr [ 51 ] do:
        l := 711
        h := 711
        w := cwA
        l8 := $CB87
        h8 := $CB87
    with cjkarr [ 52 ] do:
        l := 713
        h := 715
        w := cwA
        l8 := $CB89
        h8 := $CB8B
    with cjkarr [ 53 ] do:
        l := 717
        h := 717
        w := cwA
        l8 := $CB8D
        h8 := $CB8D
    with cjkarr [ 54 ] do:
        l := 720
        h := 720
        w := cwA
        l8 := $CB90
        h8 := $CB90
    with cjkarr [ 55 ] do:
        l := 728
        h := 731
        w := cwA
        l8 := $CB98
        h8 := $CB9B
    with cjkarr [ 56 ] do:
        l := 733
        h := 733
        w := cwA
        l8 := $CB9D
        h8 := $CB9D
    with cjkarr [ 57 ] do:
        l := 735
        h := 735
        w := cwA
        l8 := $CB9F
        h8 := $CB9F
    with cjkarr [ 58 ] do:
        l := 768
        h := 879
        w := cwA
        l8 := $CC80
        h8 := $CDAF
    with cjkarr [ 59 ] do:
        l := 913
        h := 929
        w := cwA
        l8 := $CE91
        h8 := $CEA1
    with cjkarr [ 60 ] do:
        l := 931
        h := 937
        w := cwA
        l8 := $CEA3
        h8 := $CEA9
    with cjkarr [ 61 ] do:
        l := 945
        h := 961
        w := cwA
        l8 := $CEB1
        h8 := $CF81
    with cjkarr [ 62 ] do:
        l := 963
        h := 969
        w := cwA
        l8 := $CF83
        h8 := $CF89
    with cjkarr [ 63 ] do:
        l := 1025
        h := 1025
        w := cwA
        l8 := $D081
        h8 := $D081
    with cjkarr [ 64 ] do:
        l := 1040
        h := 1103
        w := cwA
        l8 := $D090
        h8 := $D18F
    with cjkarr [ 65 ] do:
        l := 1105
        h := 1105
        w := cwA
        l8 := $D191
        h8 := $D191
    with cjkarr [ 66 ] do:
        l := 4352
        h := 4447
        w := cwW
        l8 := $E18480
        h8 := $E1859F
    with cjkarr [ 67 ] do:
        l := 8208
        h := 8208
        w := cwA
        l8 := $E28090
        h8 := $E28090
    with cjkarr [ 68 ] do:
        l := 8211
        h := 8214
        w := cwA
        l8 := $E28093
        h8 := $E28096
    with cjkarr [ 69 ] do:
        l := 8216
        h := 8217
        w := cwA
        l8 := $E28098
        h8 := $E28099
    with cjkarr [ 70 ] do:
        l := 8220
        h := 8221
        w := cwA
        l8 := $E2809C
        h8 := $E2809D
    with cjkarr [ 71 ] do:
        l := 8224
        h := 8226
        w := cwA
        l8 := $E280A0
        h8 := $E280A2
    with cjkarr [ 72 ] do:
        l := 8228
        h := 8231
        w := cwA
        l8 := $E280A4
        h8 := $E280A7
    with cjkarr [ 73 ] do:
        l := 8240
        h := 8240
        w := cwA
        l8 := $E280B0
        h8 := $E280B0
    with cjkarr [ 74 ] do:
        l := 8242
        h := 8243
        w := cwA
        l8 := $E280B2
        h8 := $E280B3
    with cjkarr [ 75 ] do:
        l := 8245
        h := 8245
        w := cwA
        l8 := $E280B5
        h8 := $E280B5
    with cjkarr [ 76 ] do:
        l := 8251
        h := 8251
        w := cwA
        l8 := $E280BB
        h8 := $E280BB
    with cjkarr [ 77 ] do:
        l := 8254
        h := 8254
        w := cwA
        l8 := $E280BE
        h8 := $E280BE
    with cjkarr [ 78 ] do:
        l := 8308
        h := 8308
        w := cwA
        l8 := $E281B4
        h8 := $E281B4
    with cjkarr [ 79 ] do:
        l := 8319
        h := 8319
        w := cwA
        l8 := $E281BF
        h8 := $E281BF
    with cjkarr [ 80 ] do:
        l := 8321
        h := 8324
        w := cwA
        l8 := $E28281
        h8 := $E28284
    with cjkarr [ 81 ] do:
        l := 8361
        h := 8361
        w := cwH
        l8 := $E282A9
        h8 := $E282A9
    with cjkarr [ 82 ] do:
        l := 8364
        h := 8364
        w := cwA
        l8 := $E282AC
        h8 := $E282AC
    with cjkarr [ 83 ] do:
        l := 8451
        h := 8451
        w := cwA
        l8 := $E28483
        h8 := $E28483
    with cjkarr [ 84 ] do:
        l := 8453
        h := 8453
        w := cwA
        l8 := $E28485
        h8 := $E28485
    with cjkarr [ 85 ] do:
        l := 8457
        h := 8457
        w := cwA
        l8 := $E28489
        h8 := $E28489
    with cjkarr [ 86 ] do:
        l := 8467
        h := 8467
        w := cwA
        l8 := $E28493
        h8 := $E28493
    with cjkarr [ 87 ] do:
        l := 8470
        h := 8470
        w := cwA
        l8 := $E28496
        h8 := $E28496
    with cjkarr [ 88 ] do:
        l := 8481
        h := 8482
        w := cwA
        l8 := $E284A1
        h8 := $E284A2
    with cjkarr [ 89 ] do:
        l := 8486
        h := 8486
        w := cwA
        l8 := $E284A6
        h8 := $E284A6
    with cjkarr [ 90 ] do:
        l := 8491
        h := 8491
        w := cwA
        l8 := $E284AB
        h8 := $E284AB
    with cjkarr [ 91 ] do:
        l := 8531
        h := 8532
        w := cwA
        l8 := $E28593
        h8 := $E28594
    with cjkarr [ 92 ] do:
        l := 8539
        h := 8542
        w := cwA
        l8 := $E2859B
        h8 := $E2859E
    with cjkarr [ 93 ] do:
        l := 8544
        h := 8555
        w := cwA
        l8 := $E285A0
        h8 := $E285AB
    with cjkarr [ 94 ] do:
        l := 8560
        h := 8569
        w := cwA
        l8 := $E285B0
        h8 := $E285B9
    with cjkarr [ 95 ] do:
        l := 8585
        h := 8585
        w := cwA
        l8 := $E28689
        h8 := $E28689
    with cjkarr [ 96 ] do:
        l := 8592
        h := 8601
        w := cwA
        l8 := $E28690
        h8 := $E28699
    with cjkarr [ 97 ] do:
        l := 8632
        h := 8633
        w := cwA
        l8 := $E286B8
        h8 := $E286B9
    with cjkarr [ 98 ] do:
        l := 8658
        h := 8658
        w := cwA
        l8 := $E28792
        h8 := $E28792
    with cjkarr [ 99 ] do:
        l := 8660
        h := 8660
        w := cwA
        l8 := $E28794
        h8 := $E28794
    with cjkarr [ 100 ] do:
        l := 8679
        h := 8679
        w := cwA
        l8 := $E287A7
        h8 := $E287A7
    with cjkarr [ 101 ] do:
        l := 8704
        h := 8704
        w := cwA
        l8 := $E28880
        h8 := $E28880
    with cjkarr [ 102 ] do:
        l := 8706
        h := 8707
        w := cwA
        l8 := $E28882
        h8 := $E28883
    with cjkarr [ 103 ] do:
        l := 8711
        h := 8712
        w := cwA
        l8 := $E28887
        h8 := $E28888
    with cjkarr [ 104 ] do:
        l := 8715
        h := 8715
        w := cwA
        l8 := $E2888B
        h8 := $E2888B
    with cjkarr [ 105 ] do:
        l := 8719
        h := 8719
        w := cwA
        l8 := $E2888F
        h8 := $E2888F
    with cjkarr [ 106 ] do:
        l := 8721
        h := 8721
        w := cwA
        l8 := $E28891
        h8 := $E28891
    with cjkarr [ 107 ] do:
        l := 8725
        h := 8725
        w := cwA
        l8 := $E28895
        h8 := $E28895
    with cjkarr [ 108 ] do:
        l := 8730
        h := 8730
        w := cwA
        l8 := $E2889A
        h8 := $E2889A
    with cjkarr [ 109 ] do:
        l := 8733
        h := 8736
        w := cwA
        l8 := $E2889D
        h8 := $E288A0
    with cjkarr [ 110 ] do:
        l := 8739
        h := 8739
        w := cwA
        l8 := $E288A3
        h8 := $E288A3
    with cjkarr [ 111 ] do:
        l := 8741
        h := 8741
        w := cwA
        l8 := $E288A5
        h8 := $E288A5
    with cjkarr [ 112 ] do:
        l := 8743
        h := 8748
        w := cwA
        l8 := $E288A7
        h8 := $E288AC
    with cjkarr [ 113 ] do:
        l := 8750
        h := 8750
        w := cwA
        l8 := $E288AE
        h8 := $E288AE
    with cjkarr [ 114 ] do:
        l := 8756
        h := 8759
        w := cwA
        l8 := $E288B4
        h8 := $E288B7
    with cjkarr [ 115 ] do:
        l := 8764
        h := 8765
        w := cwA
        l8 := $E288BC
        h8 := $E288BD
    with cjkarr [ 116 ] do:
        l := 8776
        h := 8776
        w := cwA
        l8 := $E28988
        h8 := $E28988
    with cjkarr [ 117 ] do:
        l := 8780
        h := 8780
        w := cwA
        l8 := $E2898C
        h8 := $E2898C
    with cjkarr [ 118 ] do:
        l := 8786
        h := 8786
        w := cwA
        l8 := $E28992
        h8 := $E28992
    with cjkarr [ 119 ] do:
        l := 8800
        h := 8801
        w := cwA
        l8 := $E289A0
        h8 := $E289A1
    with cjkarr [ 120 ] do:
        l := 8804
        h := 8807
        w := cwA
        l8 := $E289A4
        h8 := $E289A7
    with cjkarr [ 121 ] do:
        l := 8810
        h := 8811
        w := cwA
        l8 := $E289AA
        h8 := $E289AB
    with cjkarr [ 122 ] do:
        l := 8814
        h := 8815
        w := cwA
        l8 := $E289AE
        h8 := $E289AF
    with cjkarr [ 123 ] do:
        l := 8834
        h := 8835
        w := cwA
        l8 := $E28A82
        h8 := $E28A83
    with cjkarr [ 124 ] do:
        l := 8838
        h := 8839
        w := cwA
        l8 := $E28A86
        h8 := $E28A87
    with cjkarr [ 125 ] do:
        l := 8853
        h := 8853
        w := cwA
        l8 := $E28A95
        h8 := $E28A95
    with cjkarr [ 126 ] do:
        l := 8857
        h := 8857
        w := cwA
        l8 := $E28A99
        h8 := $E28A99
    with cjkarr [ 127 ] do:
        l := 8869
        h := 8869
        w := cwA
        l8 := $E28AA5
        h8 := $E28AA5
    with cjkarr [ 128 ] do:
        l := 8895
        h := 8895
        w := cwA
        l8 := $E28ABF
        h8 := $E28ABF
    with cjkarr [ 129 ] do:
        l := 8978
        h := 8978
        w := cwA
        l8 := $E28C92
        h8 := $E28C92
    with cjkarr [ 130 ] do:
        l := 9001
        h := 9002
        w := cwW
        l8 := $E28CA9
        h8 := $E28CAA
    with cjkarr [ 131 ] do:
        l := 9312
        h := 9449
        w := cwA
        l8 := $E291A0
        h8 := $E293A9
    with cjkarr [ 132 ] do:
        l := 9451
        h := 9547
        w := cwA
        l8 := $E293AB
        h8 := $E2958B
    with cjkarr [ 133 ] do:
        l := 9552
        h := 9587
        w := cwA
        l8 := $E29590
        h8 := $E295B3
    with cjkarr [ 134 ] do:
        l := 9600
        h := 9615
        w := cwA
        l8 := $E29680
        h8 := $E2968F
    with cjkarr [ 135 ] do:
        l := 9618
        h := 9621
        w := cwA
        l8 := $E29692
        h8 := $E29695
    with cjkarr [ 136 ] do:
        l := 9632
        h := 9633
        w := cwA
        l8 := $E296A0
        h8 := $E296A1
    with cjkarr [ 137 ] do:
        l := 9635
        h := 9641
        w := cwA
        l8 := $E296A3
        h8 := $E296A9
    with cjkarr [ 138 ] do:
        l := 9650
        h := 9651
        w := cwA
        l8 := $E296B2
        h8 := $E296B3
    with cjkarr [ 139 ] do:
        l := 9654
        h := 9655
        w := cwA
        l8 := $E296B6
        h8 := $E296B7
    with cjkarr [ 140 ] do:
        l := 9660
        h := 9661
        w := cwA
        l8 := $E296BC
        h8 := $E296BD
    with cjkarr [ 141 ] do:
        l := 9664
        h := 9665
        w := cwA
        l8 := $E29780
        h8 := $E29781
    with cjkarr [ 142 ] do:
        l := 9670
        h := 9672
        w := cwA
        l8 := $E29786
        h8 := $E29788
    with cjkarr [ 143 ] do:
        l := 9675
        h := 9675
        w := cwA
        l8 := $E2978B
        h8 := $E2978B
    with cjkarr [ 144 ] do:
        l := 9678
        h := 9681
        w := cwA
        l8 := $E2978E
        h8 := $E29791
    with cjkarr [ 145 ] do:
        l := 9698
        h := 9701
        w := cwA
        l8 := $E297A2
        h8 := $E297A5
    with cjkarr [ 146 ] do:
        l := 9711
        h := 9711
        w := cwA
        l8 := $E297AF
        h8 := $E297AF
    with cjkarr [ 147 ] do:
        l := 9733
        h := 9734
        w := cwA
        l8 := $E29885
        h8 := $E29886
    with cjkarr [ 148 ] do:
        l := 9737
        h := 9737
        w := cwA
        l8 := $E29889
        h8 := $E29889
    with cjkarr [ 149 ] do:
        l := 9742
        h := 9743
        w := cwA
        l8 := $E2988E
        h8 := $E2988F
    with cjkarr [ 150 ] do:
        l := 9748
        h := 9749
        w := cwA
        l8 := $E29894
        h8 := $E29895
    with cjkarr [ 151 ] do:
        l := 9756
        h := 9756
        w := cwA
        l8 := $E2989C
        h8 := $E2989C
    with cjkarr [ 152 ] do:
        l := 9758
        h := 9758
        w := cwA
        l8 := $E2989E
        h8 := $E2989E
    with cjkarr [ 153 ] do:
        l := 9792
        h := 9792
        w := cwA
        l8 := $E29980
        h8 := $E29980
    with cjkarr [ 154 ] do:
        l := 9794
        h := 9794
        w := cwA
        l8 := $E29982
        h8 := $E29982
    with cjkarr [ 155 ] do:
        l := 9824
        h := 9825
        w := cwA
        l8 := $E299A0
        h8 := $E299A1
    with cjkarr [ 156 ] do:
        l := 9827
        h := 9829
        w := cwA
        l8 := $E299A3
        h8 := $E299A5
    with cjkarr [ 157 ] do:
        l := 9831
        h := 9834
        w := cwA
        l8 := $E299A7
        h8 := $E299AA
    with cjkarr [ 158 ] do:
        l := 9836
        h := 9837
        w := cwA
        l8 := $E299AC
        h8 := $E299AD
    with cjkarr [ 159 ] do:
        l := 9839
        h := 9839
        w := cwA
        l8 := $E299AF
        h8 := $E299AF
    with cjkarr [ 160 ] do:
        l := 9886
        h := 9887
        w := cwA
        l8 := $E29A9E
        h8 := $E29A9F
    with cjkarr [ 161 ] do:
        l := 9918
        h := 9919
        w := cwA
        l8 := $E29ABE
        h8 := $E29ABF
    with cjkarr [ 162 ] do:
        l := 9924
        h := 9933
        w := cwA
        l8 := $E29B84
        h8 := $E29B8D
    with cjkarr [ 163 ] do:
        l := 9935
        h := 9953
        w := cwA
        l8 := $E29B8F
        h8 := $E29BA1
    with cjkarr [ 164 ] do:
        l := 9955
        h := 9955
        w := cwA
        l8 := $E29BA3
        h8 := $E29BA3
    with cjkarr [ 165 ] do:
        l := 9960
        h := 9983
        w := cwA
        l8 := $E29BA8
        h8 := $E29BBF
    with cjkarr [ 166 ] do:
        l := 10045
        h := 10045
        w := cwA
        l8 := $E29CBD
        h8 := $E29CBD
    with cjkarr [ 167 ] do:
        l := 10071
        h := 10071
        w := cwA
        l8 := $E29D97
        h8 := $E29D97
    with cjkarr [ 168 ] do:
        l := 10102
        h := 10111
        w := cwA
        l8 := $E29DB6
        h8 := $E29DBF
    with cjkarr [ 169 ] do:
        l := 10214
        h := 10221
        w := cwNa
        l8 := $E29FA6
        h8 := $E29FAD
    with cjkarr [ 170 ] do:
        l := 10629
        h := 10630
        w := cwNa
        l8 := $E2A685
        h8 := $E2A686
    with cjkarr [ 171 ] do:
        l := 11093
        h := 11097
        w := cwA
        l8 := $E2AD95
        h8 := $E2AD99
    with cjkarr [ 172 ] do:
        l := 11904
        h := 11929
        w := cwW
        l8 := $E2BA80
        h8 := $E2BA99
    with cjkarr [ 173 ] do:
        l := 11931
        h := 12019
        w := cwW
        l8 := $E2BA9B
        h8 := $E2BBB3
    with cjkarr [ 174 ] do:
        l := 12032
        h := 12245
        w := cwW
        l8 := $E2BC80
        h8 := $E2BF95
    with cjkarr [ 175 ] do:
        l := 12272
        h := 12283
        w := cwW
        l8 := $E2BFB0
        h8 := $E2BFBB
    with cjkarr [ 176 ] do:
        l := 12288
        h := 12288
        w := cwF
        l8 := $E38080
        h8 := $E38080
    with cjkarr [ 177 ] do:
        l := 12289
        h := 12350
        w := cwW
        l8 := $E38081
        h8 := $E380BE
    with cjkarr [ 178 ] do:
        l := 12353
        h := 12438
        w := cwW
        l8 := $E38181
        h8 := $E38296
    with cjkarr [ 179 ] do:
        l := 12441
        h := 12543
        w := cwW
        l8 := $E38299
        h8 := $E383BF
    with cjkarr [ 180 ] do:
        l := 12549
        h := 12589
        w := cwW
        l8 := $E38485
        h8 := $E384AD
    with cjkarr [ 181 ] do:
        l := 12593
        h := 12686
        w := cwW
        l8 := $E384B1
        h8 := $E3868E
    with cjkarr [ 182 ] do:
        l := 12688
        h := 12730
        w := cwW
        l8 := $E38690
        h8 := $E386BA
    with cjkarr [ 183 ] do:
        l := 12736
        h := 12771
        w := cwW
        l8 := $E38780
        h8 := $E387A3
    with cjkarr [ 184 ] do:
        l := 12784
        h := 12830
        w := cwW
        l8 := $E387B0
        h8 := $E3889E
    with cjkarr [ 185 ] do:
        l := 12832
        h := 12871
        w := cwW
        l8 := $E388A0
        h8 := $E38987
    with cjkarr [ 186 ] do:
        l := 12872
        h := 12879
        w := cwA
        l8 := $E38988
        h8 := $E3898F
    with cjkarr [ 187 ] do:
        l := 12880
        h := 13054
        w := cwW
        l8 := $E38990
        h8 := $E38BBE
    with cjkarr [ 188 ] do:
        l := 13056
        h := 19903
        w := cwW
        l8 := $E38C80
        h8 := $E4B6BF
    with cjkarr [ 189 ] do:
        l := 19968
        h := 42124
        w := cwW
        l8 := $E4B880
        h8 := $EA928C
    with cjkarr [ 190 ] do:
        l := 42128
        h := 42182
        w := cwW
        l8 := $EA9290
        h8 := $EA9386
    with cjkarr [ 191 ] do:
        l := 43360
        h := 43388
        w := cwW
        l8 := $EAA5A0
        h8 := $EAA5BC
    with cjkarr [ 192 ] do:
        l := 44032
        h := 55203
        w := cwW
        l8 := $EAB080
        h8 := $ED9EA3
    with cjkarr [ 193 ] do:
        l := 57344
        h := 63743
        w := cwA
        l8 := $EE8080
        h8 := $EFA3BF
    with cjkarr [ 194 ] do:
        l := 63744
        h := 64255
        w := cwW
        l8 := $EFA480
        h8 := $EFABBF
    with cjkarr [ 195 ] do:
        l := 65024
        h := 65039
        w := cwA
        l8 := $EFB880
        h8 := $EFB88F
    with cjkarr [ 196 ] do:
        l := 65040
        h := 65049
        w := cwW
        l8 := $EFB890
        h8 := $EFB899
    with cjkarr [ 197 ] do:
        l := 65072
        h := 65106
        w := cwW
        l8 := $EFB8B0
        h8 := $EFB992
    with cjkarr [ 198 ] do:
        l := 65108
        h := 65126
        w := cwW
        l8 := $EFB994
        h8 := $EFB9A6
    with cjkarr [ 199 ] do:
        l := 65128
        h := 65131
        w := cwW
        l8 := $EFB9A8
        h8 := $EFB9AB
    with cjkarr [ 200 ] do:
        l := 65281
        h := 65376
        w := cwF
        l8 := $EFBC81
        h8 := $EFBDA0
    with cjkarr [ 201 ] do:
        l := 65377
        h := 65470
        w := cwH
        l8 := $EFBDA1
        h8 := $EFBEBE
    with cjkarr [ 202 ] do:
        l := 65474
        h := 65479
        w := cwH
        l8 := $EFBF82
        h8 := $EFBF87
    with cjkarr [ 203 ] do:
        l := 65482
        h := 65487
        w := cwH
        l8 := $EFBF8A
        h8 := $EFBF8F
    with cjkarr [ 204 ] do:
        l := 65490
        h := 65495
        w := cwH
        l8 := $EFBF92
        h8 := $EFBF97
    with cjkarr [ 205 ] do:
        l := 65498
        h := 65500
        w := cwH
        l8 := $EFBF9A
        h8 := $EFBF9C
    with cjkarr [ 206 ] do:
        l := 65504
        h := 65510
        w := cwF
        l8 := $EFBFA0
        h8 := $EFBFA6
    with cjkarr [ 207 ] do:
        l := 65512
        h := 65518
        w := cwH
        l8 := $EFBFA8
        h8 := $EFBFAE
    with cjkarr [ 208 ] do:
        l := 65533
        h := 65533
        w := cwA
        l8 := $EFBFBD
        h8 := $EFBFBD
    with cjkarr [ 209 ] do:
        l := 110592
        h := 110593
        w := cwW
        l8 := $F09B8080
        h8 := $F09B8081
    with cjkarr [ 210 ] do:
        l := 127232
        h := 127242
        w := cwA
        l8 := $F09F8480
        h8 := $F09F848A
    with cjkarr [ 211 ] do:
        l := 127248
        h := 127277
        w := cwA
        l8 := $F09F8490
        h8 := $F09F84AD
    with cjkarr [ 212 ] do:
        l := 127280
        h := 127337
        w := cwA
        l8 := $F09F84B0
        h8 := $F09F85A9
    with cjkarr [ 213 ] do:
        l := 127344
        h := 127386
        w := cwA
        l8 := $F09F85B0
        h8 := $F09F869A
    with cjkarr [ 214 ] do:
        l := 127488
        h := 127490
        w := cwW
        l8 := $F09F8880
        h8 := $F09F8882
    with cjkarr [ 215 ] do:
        l := 127504
        h := 127546
        w := cwW
        l8 := $F09F8890
        h8 := $F09F88BA
    with cjkarr [ 216 ] do:
        l := 127552
        h := 127560
        w := cwW
        l8 := $F09F8980
        h8 := $F09F8988
    with cjkarr [ 217 ] do:
        l := 127568
        h := 127569
        w := cwW
        l8 := $F09F8990
        h8 := $F09F8991
    with cjkarr [ 218 ] do:
        l := 131072
        h := 196605
        w := cwW
        l8 := $F0A08080
        h8 := $F0AFBFBD
    with cjkarr [ 219 ] do:
        l := 196608
        h := 262141
        w := cwW
        l8 := $F0B08080
        h8 := $F0BFBFBD
    with cjkarr [ 220 ] do:
        l := 917760
        h := 917999
        w := cwA
        l8 := $F3A08480
        h8 := $F3A087AF
    with cjkarr [ 221 ] do:
        l := 983040
        h := 1048573
        w := cwA
        l8 := $F3B08080
        h8 := $F3BFBFBD
    // end of automatically generated part

function GetCJKWidth ( u : Integer ; defaultWidth : TCharWidth = cwN ) : TCharWidth:
    var
        b : Integer
        e : Integer
        i : Integer
    if length ( cjkarr ) = 0 then:
        InitCJKWidth

    // simple binary search
    b := 0
    e := length ( cjkarr ) - 1
    Result := defaultWidth

    while ( b <= e ) do:
        i := ( b + e ) div 2
        if ( u >= cjkarr [ i ] . l ) and ( u <= cjkarr [ i ] . h ) then:
            Result := cjkarr [ i ] . w
            Break
        else if cjkarr [ i ] . l > u then:
            e := i - 1
        else:
            b := i + 1

function GetCJKWidth ( utf8 : PChar ; charLen : Integer ; defWidth : TCharWidth ) : TCharWidth; forward;
function GetCJKWidth ( utf8 : PChar ; defWidth : TCharWidth ) : TCharWidth:
    var
        l : integer
    const
        len1 = $01 shl 7
        mask1 = $00
        len2 = $07 shl 5
        mask2 = $C0
        len3 = $0F shl 4
        mask3 = $E0
        len4 = $1F shl 4
        mask4 = $F0
        len5 = $3F shl 4
        mask5 = $F8
        len6 = $7F shl 4
        mask6 = $FC
    if not AssigneD ( utf8 ) then:
        Result := defWidth
        Exit
    l := 0
    if byte ( utf8 ^ ) and len1 = mask1 then:
        l := 1
    else if byte ( utf8 ^ ) and len2 = mask2 then:
        l := 2
    else if byte ( utf8 ^ ) and len3 = mask3 then:
        l := 3
    else if byte ( utf8 ^ ) and len4 = mask4 then:
        l := 4
    else if byte ( utf8 ^ ) and len5 = mask5 then:
        l := 5
    else if byte ( utf8 ^ ) and len6 = mask6 then:
        l := 6
    if l = 0 then:
        Result := defWidth
    else:
        Result := GetCJKWidth ( utf8 , l , defWidth )

function GetCJKWidth ( utf8 : PChar ; charLen : Integer ; defWidth : TCharWidth ) : TCharWidth:
    var
        c : Int64
        pb : PByteArray
        b : Integer
        e : Integer
        i : Integer
    {$IFDEF ENDIAN_LITTLE}
    case charLen of:
        1:
            c := byte ( utf8 ^ )
        2:
            c := SwapEndian ( PWord ( utf8 ) ^ )
        3:
            pb := PByteArray ( utf8 )
            c := ( pb ^ [ 0 ] shl 16 ) or ( pb ^ [ 1 ] shl 8 ) or ( pb ^ [ 2 ] )
        4:
            c := SwapEndian ( PLongWord ( utf8 ) ^ )
        5:
            pb := PByteArray ( utf8 )
            c := ( pb ^ [ 0 ] shl 32 ) or ( pb ^ [ 1 ] shl 24 ) or ( pb ^ [ 2 ] shl 16 ) or ( pb ^ [ 3 ] shl 8 ) or ( pb ^ [ 4 ] )
        6:
            pb := PByteArray ( utf8 )
            c := ( pb ^ [ 0 ] shl 40 ) or ( pb ^ [ 1 ] shl 32 ) or ( pb ^ [ 2 ] shl 24 ) or ( pb ^ [ 3 ] shl 16 ) or ( pb ^ [ 4 ] shl 8 ) or ( pb ^ [ 5 ] )
        else:
            Result := defWidth
            Exit
    {$ELSE}
    c := 0
    move ( utf8 ^ , c , charLen )
    {$ENDIF}

    // simple binary search
    b := 0
    e := length ( cjkarr ) - 1
    Result := defWidth

    while ( b <= e ) do:
        i := ( b + e ) div 2
        if ( c >= cjkarr [ i ] . l8 ) and ( c <= cjkarr [ i ] . h8 ) then:
            Result := cjkarr [ i ] . w
            Break
        else if cjkarr [ i ] . l8 > c then:
            e := i - 1
        else:
            b := i + 1

{$ENDIF}

{ SynEditTextDoubleWidthChars }

procedure SynEditStringDoubleWidthChars . DoGetPhysicalCharWidths ( Line : PChar ; LineLen , Index : Integer ; PWidths : PPhysicalCharWidth ):
    var
        i : Integer
    inherited DoGetPhysicalCharWidths ( Line , LineLen , Index , PWidths )
    if not IsUtf8 then:
        exit

    dec ( Line )
    dec ( PWidths )

    {$IFDEF SynForceDoubeWidthHack}
    {Japanese}
    if ( DefaultSystemCodePage = 932 ) then:
        for i := 0 to LineLen - 1 do:
            inc ( Line )
            inc ( PWidths )
            if PWidths ^ = 0 then:
                continue

            case GetCJKWidth ( Line , cwN ) of:
                cwN , cwH , cwNa:
                    PWidths ^ := 1
                cwA , cwW , cwF:
                    PWidths ^ := 2

            (*
      PWidths^:=2;
      case Line^ of
        #$01..#$7F: PWidths^ := 1;
        #$80..#$BF: PWidths^ := 0;
        #$EF: begin
          if (Line[1] = #$bd) and (Line[2] in [#$A1..#$bf]) then PWidths^ := 1;
          if (Line[1] = #$be) and (Line[2] in [#$80..#$9f]) then PWidths^ := 1;
        end;
      end;
      *)
        exit
    {$ENDIF}

    for i := 0 to LineLen - 1 do:
        inc ( Line )
        inc ( PWidths )
        if Line ^ < #$e1 then:
            continue
        if PWidths ^ = 0 then:
            continue
        case Line ^ of:
            #$e1:
                case Line [ 1 ] of:
                    #$84:
                        PWidths ^ := 2
                    #$85:
                        if ( Line [ 2 ] <= #$9F ) then:
                            PWidths ^ := 2
                    // 1140..115F
            #$e2:
                case Line [ 1 ] of:
                    #$8c:
                        if ( Line [ 2 ] in [ #$9A .. #$9B , #$A9 .. #$AA ] ) then:
                            PWidths ^ := 2
                    // 231A..231B, 2329..232A
                    #$8f:
                        if ( Line [ 2 ] in [ #$A9 .. #$AC , #$B0 , #$B3 ] ) then:
                            PWidths ^ := 2
                    // 23E9..23EC, 23F0, 23F3
                    #$97:
                        if ( Line [ 2 ] in [ #$BD .. #$BE ] ) then:
                            PWidths ^ := 2
                    // 25FD..25FE
                    #$98:
                        if ( Line [ 2 ] in [ #$94 .. #$95 , #$B0 .. #$B7 ] ) then:
                            PWidths ^ := 2
                    // 2614..2615, 2630..2637
                    #$99:
                        if ( Line [ 2 ] in [ #$88 .. #$93 , #$BF ] ) then:
                            PWidths ^ := 2
                    // 2648..2653, 267F
                    #$9a:
                        if ( Line [ 2 ] in [ #$8A .. #$8F , #$93 , #$A1 , #$AA .. #$AB , #$BD .. #$BE ] ) then:
                            PWidths ^ := 2
                    // 268A..268F, 2693, 26A1, 26AA..26AB, 26BD..26BE
                    #$9b:
                        if ( Line [ 2 ] in [ #$84 .. #$85 , #$8E , #$94 , #$AA , #$B2 .. #$B3 , #$B5 , #$BA , #$BD ] ) then:
                            PWidths ^ := 2
                    // 26C4..26C5, 26CE, 26D4, 26EA, 26F2..26F3, 26F5, 26FA, 26FD
                    #$9c:
                        if ( Line [ 2 ] in [ #$85 , #$8A .. #$8B , #$A8 ] ) then:
                            PWidths ^ := 2
                    // 2705, 270A..270B, 2728
                    #$9d:
                        if ( Line [ 2 ] in [ #$8C , #$8E , #$93 .. #$95 , #$97 ] ) then:
                            PWidths ^ := 2
                    // 274C, 274E, 2753..2755, 2757
                    #$9e:
                        if ( Line [ 2 ] in [ #$95 .. #$97 , #$B0 , #$BF ] ) then:
                            PWidths ^ := 2
                    // 2795..2797, 27B0, 27BF
                    #$ac:
                        if ( Line [ 2 ] in [ #$9B .. #$9C ] ) then:
                            PWidths ^ := 2
                    // 2B1B..2B1C
                    #$ad:
                        if ( Line [ 2 ] in [ #$90 , #$95 ] ) then:
                            PWidths ^ := 2
                    // 2B50, 2B55
                    #$BA .. #$BF:
                        PWidths ^ := 2
            #$e3:
                case Line [ 1 ] of:
                    #$80:
                        if ( Line [ 2 ] <= #$BE ) then:
                            PWidths ^ := 2
                    // 3000..303E
                    #$81:
                        if ( Line [ 2 ] >= #$81 ) then:
                            PWidths ^ := 2
                    // 3041..307F
                    #$82 .. #$BF:
                        PWidths ^ := 2
            #$E4 .. #$E9:
                PWidths ^ := 2
            #$ea:
                case Line [ 1 ] of:
                    #$80 .. #$92:
                        PWidths ^ := 2
                    #$93:
                        if ( Line [ 2 ] <= #$86 ) then:
                            PWidths ^ := 2
                    // A4C0..A4C6
                    #$A5:
                        if ( Line [ 2 ] in [ #$A0 .. #$BC ] ) then:
                            PWidths ^ := 2
                    // A960..A97C
                    #$b0 .. #$bf:
                        PWidths ^ := 2
            #$eb .. #$ec:
                PWidths ^ := 2
            #$ed:
                case Line [ 1 ] of:
                    #$80 .. #$9D:
                        PWidths ^ := 2
                    #$9E:
                        if ( Line [ 2 ] <= #$A3 ) then:
                            PWidths ^ := 2
                    // D780..D7A3
            #$ef:
                case Line [ 1 ] of:
                    #$a4 .. #$ab:
                        PWidths ^ := 2
                    #$b8:
                        if ( Line [ 2 ] in [ #$90 .. #$99 , #$B0 .. #$BF ] ) then:
                            PWidths ^ := 2
                    // FE10..FE19, FE30..FE3F
                    #$b9:
                        if ( Line [ 2 ] <= #$AB ) then:
                            PWidths ^ := 2
                    // FE40..FE6B
                    #$bc:
                        if ( Line [ 2 ] >= #$81 ) then:
                            PWidths ^ := 2
                    // FF01..FF3F
                    #$bd:
                        if ( Line [ 2 ] <= #$A0 ) then:
                            PWidths ^ := 2
                    // FF40..FF60
                    #$bf:
                        if ( Line [ 2 ] in [ #$A0 .. #$A6 ] ) then:
                            PWidths ^ := 2
                    // FFE0..FFE6
            #$f0:
                case Line [ 1 ] of:
                    #$96:
                        case Line [ 2 ] of:
                            #$BF:
                                if ( Line [ 3 ] in [ #$A0 .. #$A4 , #$B0 .. #$B1 ] ) then:
                                    PWidths ^ := 2
                            // 16FE0..16FE4, 16FF0..16FF1
                    #$97:
                        PWidths ^ := 2
                    #$98:
                        case Line [ 2 ] of:
                            #$80 .. #$9E:
                                PWidths ^ := 2
                            #$9f:
                                if ( Line [ 3 ] <= #$B7 ) then:
                                    PWidths ^ := 2
                            // 187C0..187F7
                            #$a0 .. #$b2:
                                PWidths ^ := 2
                            #$b3:
                                if ( Line [ 3 ] in [ #$80 .. #$95 , #$BF ] ) then:
                                    PWidths ^ := 2
                            // 18CC0..18CD5, 18CFF
                            #$b4:
                                if ( Line [ 3 ] <= #$88 ) then:
                                    PWidths ^ := 2
                            // 18D00..18D08
                    #$9A:
                        case Line [ 2 ] of:
                            #$BF:
                                if ( Line [ 3 ] in [ #$B0 .. #$B3 , #$B5 .. #$BB , #$BD .. #$BE ] ) then:
                                    PWidths ^ := 2
                            // 1AFF0..1AFF3, 1AFF5..1AFFB, 1AFFD..1AFFE
                    #$9B:
                        case Line [ 2 ] of:
                            #$80 .. #$83:
                                PWidths ^ := 2
                            #$84:
                                if ( Line [ 3 ] in [ #$80 .. #$A2 , #$B2 ] ) then:
                                    PWidths ^ := 2
                            // 1B100..1B122, 1B132
                            #$85:
                                if ( Line [ 3 ] in [ #$90 .. #$92 , #$95 , #$A4 .. #$A7 , #$B0 .. #$BF ] ) then:
                                    PWidths ^ := 2
                            // 1B150..1B152, 1B155, 1B164..1B167, 1B170..1B17F
                            #$86 .. #$8a:
                                PWidths ^ := 2
                            #$8b:
                                if ( Line [ 3 ] <= #$BB ) then:
                                    PWidths ^ := 2
                            // 1B2C0..1B2FB
                    #$9D:
                        case Line [ 2 ] of:
                            #$8C:
                                PWidths ^ := 2
                            #$8D:
                                if ( Line [ 3 ] in [ #$80 .. #$96 , #$A0 .. #$B6 ] ) then:
                                    PWidths ^ := 2
                            // 1D340..1D356, 1D360..1D376
                    #$9F:
                        case Line [ 2 ] of:
                            #$80:
                                if ( Line [ 3 ] in [ #$84 ] ) then:
                                    PWidths ^ := 2
                            // 1F004
                            #$83:
                                if ( Line [ 3 ] in [ #$8F ] ) then:
                                    PWidths ^ := 2
                            // 1F0CF
                            #$86:
                                if ( Line [ 3 ] in [ #$8E , #$91 .. #$9A ] ) then:
                                    PWidths ^ := 2
                            // 1F18E, 1F191..1F19A
                            #$88:
                                if ( Line [ 3 ] in [ #$80 .. #$82 , #$90 .. #$BB ] ) then:
                                    PWidths ^ := 2
                            // 1F200..1F202, 1F210..1F23B
                            #$89:
                                if ( Line [ 3 ] in [ #$80 .. #$88 , #$90 .. #$91 , #$A0 .. #$A5 ] ) then:
                                    PWidths ^ := 2
                            // 1F240..1F248, 1F250..1F251, 1F260..1F265
                            #$8c:
                                if ( Line [ 3 ] in [ #$80 .. #$A0 , #$AD .. #$B5 , #$B7 .. #$BF ] ) then:
                                    PWidths ^ := 2
                            // 1F300..1F320, 1F32D..1F335, 1F337..1F33F
                            #$8d:
                                if ( Line [ 3 ] in [ #$80 .. #$BC , #$BE .. #$BF ] ) then:
                                    PWidths ^ := 2
                            // 1F340..1F37C, 1F37E..1F37F
                            #$8e:
                                if ( Line [ 3 ] in [ #$80 .. #$93 , #$A0 .. #$BF ] ) then:
                                    PWidths ^ := 2
                            // 1F380..1F393, 1F3A0..1F3BF
                            #$8f:
                                if ( Line [ 3 ] in [ #$80 .. #$8A , #$8F .. #$93 , #$A0 .. #$B0 , #$B4 , #$B8 .. #$BF ] ) then:
                                    PWidths ^ := 2
                            // 1F3C0..1F3CA, 1F3CF..1F3D3, 1F3E0..1F3F0, 1F3F4, 1F3F8..1F3FF
                            #$90:
                                if ( Line [ 3 ] <= #$BE ) then:
                                    PWidths ^ := 2
                            // 1F400..1F43E
                            #$91:
                                if ( Line [ 3 ] in [ #$80 , #$82 .. #$BF ] ) then:
                                    PWidths ^ := 2
                            // 1F440, 1F442..1F47F
                            #$92:
                                PWidths ^ := 2
                            #$93:
                                if ( Line [ 3 ] in [ #$80 .. #$BC , #$BF ] ) then:
                                    PWidths ^ := 2
                            // 1F4C0..1F4FC, 1F4FF
                            #$94:
                                if ( Line [ 3 ] <= #$BD ) then:
                                    PWidths ^ := 2
                            // 1F500..1F53D
                            #$95:
                                if ( Line [ 3 ] in [ #$8B .. #$8E , #$90 .. #$A7 , #$BA ] ) then:
                                    PWidths ^ := 2
                            // 1F54B..1F54E, 1F550..1F567, 1F57A
                            #$96:
                                if ( Line [ 3 ] in [ #$95 .. #$96 , #$A4 ] ) then:
                                    PWidths ^ := 2
                            // 1F595..1F596, 1F5A4
                            #$97:
                                if ( Line [ 3 ] >= #$BB ) then:
                                    PWidths ^ := 2
                            // 1F5FB..1F5FF
                            #$98:
                                PWidths ^ := 2
                            #$99:
                                if ( Line [ 3 ] <= #$8F ) then:
                                    PWidths ^ := 2
                            // 1F640..1F64F
                            #$9a:
                                PWidths ^ := 2
                            #$9b:
                                if ( Line [ 3 ] in [ #$80 .. #$85 , #$8C , #$90 .. #$92 , #$95 .. #$97 , #$9C .. #$9F , #$AB .. #$AC , #$B4 .. #$BC ] ) then:
                                    PWidths ^ := 2
                            // 1F6C0..1F6C5, 1F6CC, 1F6D0..1F6D2, 1F6D5..1F6D7, 1F6DC..1F6DF, 1F6EB..1F6EC, 1F6F4..1F6FC
                            #$9f:
                                if ( Line [ 3 ] in [ #$A0 .. #$AB , #$B0 ] ) then:
                                    PWidths ^ := 2
                            // 1F7E0..1F7EB, 1F7F0
                            #$a4:
                                if ( Line [ 3 ] in [ #$8C .. #$BA , #$BC .. #$BF ] ) then:
                                    PWidths ^ := 2
                            // 1F90C..1F93A, 1F93C..1F93F
                            #$a5:
                                if ( Line [ 3 ] in [ #$80 .. #$85 , #$87 .. #$BF ] ) then:
                                    PWidths ^ := 2
                            // 1F940..1F945, 1F947..1F97F
                            #$A6 .. #$A7:
                                PWidths ^ := 2
                            #$a9:
                                if ( Line [ 3 ] in [ #$B0 .. #$BC ] ) then:
                                    PWidths ^ := 2
                            // 1FA70..1FA7C
                            #$aa:
                                if ( Line [ 3 ] in [ #$80 .. #$89 , #$8F .. #$BF ] ) then:
                                    PWidths ^ := 2
                            // 1FA80..1FA89, 1FA8F..1FABF
                            #$ab:
                                if ( Line [ 3 ] in [ #$80 .. #$86 , #$8E .. #$9C , #$9F .. #$A9 , #$B0 .. #$B8 ] ) then:
                                    PWidths ^ := 2
                            // 1FAC0..1FAC6, 1FACE..1FADC, 1FADF..1FAE9, 1FAF0..1FAF8
                    #$A0 .. #$AE:
                        PWidths ^ := 2
                    #$AF:
                        case Line [ 2 ] of:
                            #$80 .. #$BE:
                                PWidths ^ := 2
                            #$BF:
                                if ( Line [ 3 ] <= #$BD ) then:
                                    PWidths ^ := 2
                            // 2FFC0..2FFFD
                    #$B0 .. #$BE:
                        PWidths ^ := 2
                    #$BF:
                        case Line [ 2 ] of:
                            #$80 .. #$BE:
                                PWidths ^ := 2
                            #$bf:
                                if ( Line [ 3 ] <= #$BD ) then:
                                    PWidths ^ := 2
                            // 3FFC0..3FFFD

(* Ranges that are FullWidth char


#         CJK Unified Ideographs:             U+4E00..U+9FFF
#         CJK Compatibility Ideographs:       U+F900..U+FAFF
#         Plane 2:                            U+20000..U+2FFFD
#         Plane 3:                            U+30000..U+3FFFD
*)

{$IFDEF SynForceDoubeWidthHack}
initialization
InitCJKWidth
{$ENDIF}

end.
