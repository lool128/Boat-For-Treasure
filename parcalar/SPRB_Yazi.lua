-- SPRB_Yazi surum=7 api=1
-- Placer bunu kendisi indirir ve calistirir; tek basina calismaz. YAZI sekmesi: blokla yazi, BENI TAKIP ET
local A = ...
if type(A) ~= "table" or A.api ~= 1 then pcall(function() game:GetService("StarterGui"):SetCore("SendNotification", {Title = "SPRB", Text = "Once SPRB_Placer_v7b.lua acilmali", Duration = 8}) end) return end
local GENV, LP, WS, log = A.GENV, A.LP, A.WS, A.log
local K, SR, L, HS = GENV.SPRB_PKT, GENV.SPRB_SUR, GENV.SPRB_L, game:GetService("HttpService")
local UIS = game:GetService("UserInputService")
if not (K and K.yazi) then log("YAZI | placer eski, guncelle") return end
do
    -- ===== YAZI TIPLERI: buyuk harf boyu 21 birim, taban 0. ince/el: Hershey (kamu mali), cift: incenin dis cizgisi, piksel: Mr.Luk =====
local AL = "#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]^_`abcdefghijklmnopqrstuvwxyz{|}~"
local FN = {
    ince = {["!"]="7=j=M =A", ["\""]="C;j;[ KjK[", ["#"]="MIr;1 UrG1 ;WWW 9KUK", ["$"]="KCrC7 KrK7 UdQhKjCj=h9d9`=YQQUKUEQAK?C?=A9E", ["%"]="S^j9? CjGfGbE^A[=[9`;hCjMfSf^j UMQKOGOCS?[A^E^IYMUM", ["&"]="WbWbY^[QEI?A?=A9G;OKYO`MhIjEhCdEYWA`?bC", ["'"]="7=f;h=j?h?d;^", ["("]="?IrAh=`;U=CA;I1", [")"]="?9rAhE`GUECA;91", ["*"]="CC^CE 9WMK MW9K", ["+"]="WMdM? ;Q`Q", [","]="3=G;E9G;I=G=C9?", ["-"]="W;Q`Q", ["."]="3;G", ["/"]="O[r71", ["0"]="KEj?h;b9Q;G?AI?OASGUWSbOhEj", ["1"]="K?bIjI?", ["2"]="K;`?hCjKjQfS^MS9?U?", ["3"]="K=jSjGYMYQWSUUKSEOAI?=A9G", ["4"]="KMj9MWM MjM?", ["5"]="KQj=j;WC[OYSUUOSEOAC?=A9G", ["6"]="KSdQhKjAh=b;W;M=EAAG?OASEUKSSOWIYAW=S;M", ["7"]="KUjA? 9jUj", ["8"]="KCj=h;d=[OUUMUGSCK?C?=A9G9M?UMYQ[S`QhKjCj", ["9"]="KS[QUMQGO?Q;U9[;d?hGjMhQdS[SQQGMAC?=A;E", [":"]="3;U ;G", [";"]="3;U =G;E9G;I=G=C9?", ["<"]="S[d;Q[?", ["="]="W;W`W ;K`K", [">"]="S;d[Q;?", ["?"]="G9`;fAjIjOfQ^MWESEM EA", ["@"]="YWYU^Q`K`E[CUCOEKIIOISKUO K`G[EUEOII W`UK^IbMdSb^[fQjKjAf;^9Q=GEAQ?^E Y`WOWKYI", ["A"]="GEj5? EjU? ;MOM", ["B"]="M;j;? ;jMjUfW^SWMU ;UMUSSWMWGSAM?;?", ["C"]="MW`QhMjEj=d9Y9O=EAAE?M?QAWI", ["D"]="M;j;? ;jIjOhSdWYWOSEOAI?;?", ["E"]="I;j;? ;jUj ;UKU ;?U?", ["F"]="G;j;? ;jUj ;UKU", ["G"]="MW`QhMjEj=d9Y9O;I=EE?M?QAWIWO MOWO", ["H"]="O;j;? WjW? ;UWU", ["I"]="3;j;?", ["J"]="CKjKIICC?;A9C7M", ["K"]="M;j;? Wj;M EWW?", ["L"]="E;j;? ;?S?", ["M"]="S;j;? ;jK? [jK? [j[?", ["N"]="O;j;? ;jW? WjW?", ["O"]="OEjAh;`9Y9O=EAAE?M?QAWIYOYYUdQhMjEj", ["P"]="M;j;? ;jMjShWbW[SUMS;S", ["Q"]="OEjAh;`9Y9O=EAAE?M?QAWIYOYYUdQhMjEj KGW;", ["R"]="M;j;? ;jMjShWbW^SWMU;U IUW?", ["S"]="KUdQhKjCj=h9d9`=YQQUKUEQAK?C?=A9E", ["T"]="CCjC? 5jQj", ["U"]="O;j;K=EAAG?QAUEWKWj", ["V"]="G5jE? UjE?", ["W"]="S7jA? KjA? KjU? `jU?", ["X"]="K9jU? Uj9?", ["Y"]="G5jEUE? UjEU", ["Z"]="KUj9? 9jUj 9?U?", ["["]="?;r;1 =r=1 ;rIr ;1I1", ["\\"]="?3jO9", ["]"]="?ErE1 GrG1 9rGr 91G1", ["^"]="CCn3Q CnSQ", ["_"]="G31W1", ["`"]="3=`9[9W;U=W;Y9W", ["a"]="IQ[Q? QUI[C[;U9O;EC?I?QE", ["b"]="I;j;? ;UC[I[QUSOQEI?C?;E", ["c"]="GQUI[C[;U9O;EC?I?QE", ["d"]="IQjQ? QUI[C[;U9O;EC?I?QE", ["e"]="G9OQOOWI[C[;U9O;EC?I?QE", ["f"]=";Gj?h=b=? 7[E[", ["g"]="IQ[Q;O5I1C1?3 QUI[C[;U9O;EC?I?QE", ["h"]="I;j;? ;SE[K[OYQSQ?", ["i"]="3;j ;[;?", ["j"]="7?j ?[?9=351", ["k"]="E;j;? O[;G COQ?", ["l"]="3;j;?", ["m"]="`;[;? ;SE[K[OYQSQ? QS[[b[fYhSh?", ["n"]="I;[;? ;SE[K[OYQSQ?", ["o"]="IC[;U9K;E?AC?I?QESOQUMYI[C[", ["p"]="I;[;1 ;UC[I[QUSOQEI?C?;E", ["q"]="IQ[Q1 QUI[C[;U9O;EC?I?QE", ["r"]="=;[;? ;O=UAYE[K[", ["s"]="EOUMYG[;Y9U;QMKOEMAG?;A9E", ["t"]=";=j=G?AG? 7[E[", ["u"]="I;[;G=AA?G?QG Q[Q?", ["v"]="C7[C? O[C?", ["w"]="O9[A? I[A? I[Q? Y[Q?", ["x"]="E9[O? O[9?", ["y"]="C7[C? O[?7;351", ["z"]="EO[9? 9[O[ 9?O?", ["{"]="?ErAp=j=fC[CW?S Ap?hE^EYCU;QCMEIEE?;A3 ?OCKCG===9?5E1", ["|"]="3;r;1", ["}"]="?=rApEjEf?[?WCS ApCh=^=Y?UGQ?M=I=EC;A3 CO?K?GE=E9C5=1", ["~"]="S9K;U?WCWSM[O^S 9O;SCUOMWK[M^W", ["ı"]="3;[;?", ["İ"]="3;j;? ;p", ["ş"]="EOUMYG[;Y9U;QMKOEMAG?;A9E D?D:I8E2>2", ["Ş"]="KUdQhKjCj=h9d9`=YQQUKUEQAK?C?=A9E G?G:L8H2A2", ["ç"]="GQUI[C[;U9O;EC?I?QE E?E:J8F2?2", ["Ç"]="MW`QhMjEj=d9Y9O=EAAE?M?QAWI H?H:M8I2B2", ["ğ"]="IQ[Q;O5I1C1?3 QUI[C[;U9O;EC?I?QE <iAcIcNi", ["Ğ"]="MW`QhMjEj=d9Y9O;I=EE?M?QAWIWO MOWO ?vDpLpQv", ["ö"]="IC[;U9K;E?AC?I?QESOQUMYI[C[ @c Lc", ["Ö"]="OEjAh;`9Y9O=EAAE?M?QAWIYOYYUdQhMjEj Cp Op", ["ü"]="I;[;G=AA?G?QG Q[Q? @c Lc", ["Ü"]="O;j;K=EAAG?QAUEWKWj Cp Op", ["á"]="IQ[Q? QUI[C[;U9O;EC?I?QE BbIh", ["é"]="G9OQOOWI[C[;U9O;EC?I?QE BbIh", ["ó"]="IC[;U9K;E?AC?I?QESOQUMYI[C[ CbJh", ["ú"]="I;[;G=AA?G?QG Q[Q? CbJh", ["ñ"]="I;[;? ;SE[K[OYQSQ? >cBfJcNf", ["Á"]="GEj5? EjU? ;MOM BoIu", ["É"]="I;j;? ;jUj ;UKU ;?U? EoLu", ["Í"]="3;j;? 8o?u", ["Ó"]="OEjAh;`9Y9O=EAAE?M?QAWIYOYYUdQhMjEj FoMu", ["Ú"]="O;j;K=EAAG?QAUEWKWj FoMu", ["Ñ"]="O;j;? ;jW? WjW? ApEtMpQt", ["â"]="IQ[Q? QUI[C[;U9O;EC?I?QE =bEiMb", ["Â"]="GEj5? EjU? ;MOM =oEvMo", ["Î"]="3;j;? 3o;vCo", ["û"]="I;[;G=AA?G?QG Q[Q? >bFiNb", ["Û"]="O;j;K=EAAG?QAUEWKWj AoIvQo", ["í"]="3;[;? 9a?f", ["î"]="9>[>? 7b>iEb", ["₺"]="G?j?? ??G@OFSQ 7QK^ 7HKT", ["€"]="KUdMjEh?`=T?IEAM?UE 7XMX 7PKP", ["°"]="7=jBgBa=^8a8g=j", ["¿"]="GQAO;I7A7;;9C=IEMES E`", ["¡"]="7=7=S =`"},
    kalin = {["!"]="7=j=M =A", ["\""]="C;j;[ KjK[", ["#"]="MIr;1 UrG1 ;WWW 9KUK", ["$"]="KCrC7 KrK7 UdQhKjCj=h9d9`=YQQUKUEQAK?C?=A9E", ["%"]="S^j9? CjGfGbE^A[=[9`;hCjMfSf^j UMQKOGOCS?[A^E^IYMUM", ["&"]="WbWbY^[QEI?A?=A9G;OKYO`MhIjEhCdEYWA`?bC", ["'"]="7=f;h=j?h?d;^", ["("]="?IrAh=`;U=CA;I1", [")"]="?9rAhE`GUECA;91", ["*"]="CC^CE 9WMK MW9K", ["+"]="WMdM? ;Q`Q", [","]="3=G;E9G;I=G=C9?", ["-"]="W;Q`Q", ["."]="3;G", ["/"]="O[r71", ["0"]="KEj?h;b9Q;G?AI?OASGUWSbOhEj", ["1"]="K?bIjI?", ["2"]="K;`?hCjKjQfS^MS9?U?", ["3"]="K=jSjGYMYQWSUUKSEOAI?=A9G", ["4"]="KMj9MWM MjM?", ["5"]="KQj=j;WC[OYSUUOSEOAC?=A9G", ["6"]="KSdQhKjAh=b;W;M=EAAG?OASEUKSSOWIYAW=S;M", ["7"]="KUjA? 9jUj", ["8"]="KCj=h;d=[OUUMUGSCK?C?=A9G9M?UMYQ[S`QhKjCj", ["9"]="KS[QUMQGO?Q;U9[;d?hGjMhQdS[SQQGMAC?=A;E", [":"]="3;U ;G", [";"]="3;U =G;E9G;I=G=C9?", ["<"]="S[d;Q[?", ["="]="W;W`W ;K`K", [">"]="S;d[Q;?", ["?"]="G9`;fAjIjOfQ^MWESEM EA", ["@"]="YWYU^Q`K`E[CUCOEKIIOISKUO K`G[EUEOII W`UK^IbMdSb^[fQjKjAf;^9Q=GEAQ?^E Y`WOWKYI", ["A"]="GEj5? EjU? ;MOM", ["B"]="M;j;? ;jMjUfW^SWMU ;UMUSSWMWGSAM?;?", ["C"]="MW`QhMjEj=d9Y9O=EAAE?M?QAWI", ["D"]="M;j;? ;jIjOhSdWYWOSEOAI?;?", ["E"]="I;j;? ;jUj ;UKU ;?U?", ["F"]="G;j;? ;jUj ;UKU", ["G"]="MW`QhMjEj=d9Y9O;I=EE?M?QAWIWO MOWO", ["H"]="O;j;? WjW? ;UWU", ["I"]="3;j;?", ["J"]="CKjKIICC?;A9C7M", ["K"]="M;j;? Wj;M EWW?", ["L"]="E;j;? ;?S?", ["M"]="S;j;? ;jK? [jK? [j[?", ["N"]="O;j;? ;jW? WjW?", ["O"]="OEjAh;`9Y9O=EAAE?M?QAWIYOYYUdQhMjEj", ["P"]="M;j;? ;jMjShWbW[SUMS;S", ["Q"]="OEjAh;`9Y9O=EAAE?M?QAWIYOYYUdQhMjEj KGW;", ["R"]="M;j;? ;jMjShWbW^SWMU;U IUW?", ["S"]="KUdQhKjCj=h9d9`=YQQUKUEQAK?C?=A9E", ["T"]="CCjC? 5jQj", ["U"]="O;j;K=EAAG?QAUEWKWj", ["V"]="G5jE? UjE?", ["W"]="S7jA? KjA? KjU? `jU?", ["X"]="K9jU? Uj9?", ["Y"]="G5jEUE? UjEU", ["Z"]="KUj9? 9jUj 9?U?", ["["]="?;r;1 =r=1 ;rIr ;1I1", ["\\"]="?3jO9", ["]"]="?ErE1 GrG1 9rGr 91G1", ["^"]="CCn3Q CnSQ", ["_"]="G31W1", ["`"]="3=`9[9W;U=W;Y9W", ["a"]="IQ[Q? QUI[C[;U9O;EC?I?QE", ["b"]="I;j;? ;UC[I[QUSOQEI?C?;E", ["c"]="GQUI[C[;U9O;EC?I?QE", ["d"]="IQjQ? QUI[C[;U9O;EC?I?QE", ["e"]="G9OQOOWI[C[;U9O;EC?I?QE", ["f"]=";Gj?h=b=? 7[E[", ["g"]="IQ[Q;O5I1C1?3 QUI[C[;U9O;EC?I?QE", ["h"]="I;j;? ;SE[K[OYQSQ?", ["i"]="3;j ;[;?", ["j"]="7?j ?[?9=351", ["k"]="E;j;? O[;G COQ?", ["l"]="3;j;?", ["m"]="`;[;? ;SE[K[OYQSQ? QS[[b[fYhSh?", ["n"]="I;[;? ;SE[K[OYQSQ?", ["o"]="IC[;U9K;E?AC?I?QESOQUMYI[C[", ["p"]="I;[;1 ;UC[I[QUSOQEI?C?;E", ["q"]="IQ[Q1 QUI[C[;U9O;EC?I?QE", ["r"]="=;[;? ;O=UAYE[K[", ["s"]="EOUMYG[;Y9U;QMKOEMAG?;A9E", ["t"]=";=j=G?AG? 7[E[", ["u"]="I;[;G=AA?G?QG Q[Q?", ["v"]="C7[C? O[C?", ["w"]="O9[A? I[A? I[Q? Y[Q?", ["x"]="E9[O? O[9?", ["y"]="C7[C? O[?7;351", ["z"]="EO[9? 9[O[ 9?O?", ["{"]="?ErAp=j=fC[CW?S Ap?hE^EYCU;QCMEIEE?;A3 ?OCKCG===9?5E1", ["|"]="3;r;1", ["}"]="?=rApEjEf?[?WCS ApCh=^=Y?UGQ?M=I=EC;A3 CO?K?GE=E9C5=1", ["~"]="S9K;U?WCWSM[O^S 9O;SCUOMWK[M^W", ["ı"]="3;[;?", ["İ"]="3;j;? ;t", ["ş"]="EOUMYG[;Y9U;QMKOEMAG?;A9E E=E5=0", ["Ş"]="KUdQhKjCj=h9d9`=YQQUKUEQAK?C?=A9E H=H5@0", ["ç"]="GQUI[C[;U9O;EC?I?QE F=F5>0", ["Ç"]="MW`QhMjEj=d9Y9O=EAAE?M?QAWI I=I5A0", ["ğ"]="IQ[Q;O5I1C1?3 QUI[C[;U9O;EC?I?QE :p@gJgPp", ["Ğ"]="MW`QhMjEj=d9Y9O;I=EE?M?QAWIWO MOWO =}CtMtS}", ["ö"]="IC[;U9K;E?AC?I?QESOQUMYI[C[ >g Ng", ["Ö"]="OEjAh;`9Y9O=EAAE?M?QAWIYOYYUdQhMjEj At Qt", ["ü"]="I;[;G=AA?G?QG Q[Q? >g Ng", ["Ü"]="O;j;K=EAAG?QAUEWKWj At Qt", ["á"]="IQ[Q? QUI[C[;U9O;EC?I?QE BfIl", ["é"]="G9OQOOWI[C[;U9O;EC?I?QE BfIl", ["ó"]="IC[;U9K;E?AC?I?QESOQUMYI[C[ CfJl", ["ú"]="I;[;G=AA?G?QG Q[Q? CfJl", ["ñ"]="I;[;? ;SE[K[OYQSQ? >gBkJgNk", ["Á"]="GEj5? EjU? ;MOM BtIy", ["É"]="I;j;? ;jUj ;UKU ;?U? EtLy", ["Í"]="3;j;? 8t?y", ["Ó"]="OEjAh;`9Y9O=EAAE?M?QAWIYOYYUdQhMjEj FtMy", ["Ú"]="O;j;K=EAAG?QAUEWKWj FtMy", ["Ñ"]="O;j;? ;jW? WjW? AtExMtQx", ["â"]="IQ[Q? QUI[C[;U9O;EC?I?QE ;fEpOf", ["Â"]="GEj5? EjU? ;MOM ;sE}Os", ["Î"]="3;j;? 1s;}Es", ["û"]="I;[;G=AA?G?QG Q[Q? <fFpPf", ["Û"]="O;j;K=EAAG?QAUEWKWj ?sI}Ss", ["í"]="3;[;? 9a?f", ["î"]="9>[>? 7f>mEf", ["₺"]="G?j?? ??G@OFSQ 7QK^ 7HKT", ["€"]="KUdMjEh?`=T?IEAM?UE 7XMX 7PKP", ["°"]="7=jBgBa=^8a8g=j", ["¿"]="GQAO;I7A7;;9C=IEMES E`", ["¡"]="7=7=S =`"},
    cift = {["!"]="<CmCJ<J<mCm ?A", ["\""]="HAX:X:mAmAX QXJXJmQmQX", ["#"]="R[HRHL-F/KHFH@-:/?H8H8NANBT:T:ZCZIvOtJZOZUv[tVZ^Z^TTTSN[N[H GNMNNTHTGN", ["$"]="PI4B4B=>>7E;JBCBT=V8_8e>kBlBuIuImJmJuQuQlUk]dW_QfQVVT[L[DU>Q=Q4J4J<I<I4 Bf?c?aB[Bf IYJXJgIgIY IBJBJQIRIB TFTJQOQCTF", ["%"]="X^PdJdDa>T;NBNHQMWP^P VIUDVC[D]HZJVI 7?UcMdMaJ[DX>X8_;kDmEoGmPiUi^m`obnejehbg<:7? ?aA_E`FeDf@e?a", ["&"]="]EWBdEjKnRjU_NVTM_`h[hTaTaVXH[DaCcGiDd;X>UBL<C<=?8F;QEW IR@M?HBCDBJBQGIR J[NaMfKfIdJ[", ["'"]="<9h?oEiEc>Y9]=d9h", ["("]="DFfB_AUCDF=P1K-A9<B:U<aAjKvPrFf", [")"]="DFjJaMUKBF9<-71A=DDFUD_Af7r<vFj", ["*"]="HIBBBBK:G7L?Q7V:[BWBaIaIWP[TVLQTLPGIKIB", ["+"]="]S<L<LN:N:TLTLgSgSTfTfNSNS<", [","]="8;C7G=NDGCFCB;:7?;C", ["-"]="]:TfTfN:N:T", ["."]="8=G", ["/"]="Tcs;-50]vcs", ["0"]="PGmSkXc[WXFS>L<?>:F8Q:c?kGm HgCe@a?Q@HCDKBODRHTWRaOeHg", ["1"]="PMoOnO<H<HcA^=bMo", ["2"]="P?jEmNmVhY]RQCB[B[<7<6>MUR_QdLgFgDf?[9_?j", ["3"]="PP]UZXW[KXCS>L<>>7H<KADKBPDSGTKRTOVEVDXOg<g<mZmZkP]", ["4"]="PS<L<LJ7J6LLkLmNmOnSmSlTkSiSP^P^JSJS< L`BPLPL`", ["5"]="PBgA]E_S]XW[OXCS>E<=>7H<KADFBPDRGTOSSPVFX;R:S=mWmWgBg", ["6"]="P9K:W<cAkNmVkZcT`QeMgEeBaAYL]SZXU[KXCS>I<B>=C;K9K AMBGEDJBPDSGTKSQPTKVETBQAM", ["7"]="PE;?=Rg8g8mUmVn[m]l[gYgE;", ["8"]="P?X=Y:d=kEmNmVjY`VYTW[N[FXAN<E<=>8F8N?X JTCR?L?HADFBMBSETHTLORJT J[Q^R`QfMgFgBeAdB^J[", ["9"]="PROJL@N;S8[;f@kJmQkVfX^Y^YQVFQ>E<=>9F?IBDFBMDPHRO R[QbNeIgCe@b?[@WCTIRNTQWR[", [":"]="8=U =G", [";"]="8;C7G=NDGCFCB;:7?;C =U", ["<"]="XDQc@`;8P8R`hccDQ", ["="]="]fNfH:H:NfN fZfT:T:ZfZ", [">"]="XdRdP<;9@WQ9c<hdR", ["?"]="L;hBmLmThW]RUKQKJDJDUMYP_OdJgDg@d=[7^;h GA", ["@"]="_T<F>=E8Q:_AiMmTm`ig_jSgKcGeDT< _MbOcSa]`_^O^M_M VHRFLFKEIGEIBNBVE^MeOcTcVbWd[cSgNgEc@]?QBIIDSBZFVH VYS]O]LYKTKPMLSMUQVY", ["A"]="LKj]=V;PJ?J9;3=DjClElFnGmInJlLlKj MPGaAPMP", ["B"]="R^N^FW>P<:<:mPmZh^]XU^N OBSDVHVLSPORARABOB OXSZV_UdOgAgAXOX", ["C"]="RQeOgHgBb?X?PBGHBOBQDYM_JV>P<G<B>=C8N8Z=fFmPmVk__Y[Qe", ["D"]="RL<:<:mLmSkXf^Z^NXCS>L< ABKBPDSGVPVXSbPeKgAgAB", ["E"]="N[<:<:m[m[gAgAXQXQRARAB[B[<", ["F"]="LA<:<:m[m[gAgAXQXQRARA<", ["G"]="R^R^HV>P<F<=C:H8N8Z=fFmPmVk__Y[QeOgHgBb?X?P@JBGHBOBQDVJVLLLLR^R", ["H"]="TA<:<:mAmAXVXVm^m^<V<VRARA<", ["I"]="8AmA<:<:mAm", ["J"]="HQHNAF<<>8A6P<Q?DEBIEJJJmQmQH", ["K"]="R_>Y;GRALA<:<:L9M:N:mAmAUYo_jLW_>", ["L"]="JYBY<:<:mAmABYB", ["M"]="X:<:i9l:m?nAmAkMHZkZm]nbmclbib<Z<ZXQ?R=P=O;M<L;K=I=J?AXA<:<", ["N"]="T_>^=^<Y;X<V<V>A_A<:<:i9k:l:m>n?mAmAkVJVm^m^@_>", ["O"]="TGmPmUkZf`Z`N]GV>P<G<B>=C8N8Z;bAkGm HgFe@^?X?PBGEDHBOBQDWKXPXXUbReOgHg", ["P"]="RA<:<:mPmWk^c^ZWRPPAPA< AVOVSXV]VaSeOgAgAV", ["Q"]="T_;Y6S=P<G<B>=C8N8Z;bAkGmPmUkZf`Z`N]GXA_; NBIGMLSFWKXPXXUbOgHgFe@^?X?PBGHBNB", ["R"]="R_>X;JRARA<:<:mPmWk^c^]WTQR_> LYMXOXSZV_VaSeOgAgAXJXLY", ["S"]="PReMgFgAe?c?aB]VT[L[DU>N<E<>>7E;JADFBMBRDTFTJQN=V8_8e>kEmNmUk]dW_Re", ["T"]="HI<B<Bg4g4mWmWgIgI<", ["U"]="TALBGEDJBRDUGVLVm^m^JZCU>I<B>=C:J:mAmAL", ["V"]="LL=J=I;G<F;E=C=D?3l9nGHVn]lK?L=", ["W"]="XG=F;A;@=@?6l<nCMJjJlKnPnQlQjWM`nfl[?[=Z;U;T=T?M[G?G=", ["X"]="P]>W;IN<;7>FT7k<nIZWn]kMT]>", ["Y"]="LKTK<D<DS3j8nGZWn]jKT", ["Z"]="P[B[<=<<;8<8=7>8B:BQg8g8mVmWn[m[l]k[gYgAB[B", ["["]="DC.:.:uOuOoCoC. =1K1", ["\\"]="D7nV8P51k7n", ["]"]="DM.D.Do8o8uMuM. ;1I1", ["^"]="H7M1PBnAoDrGrJoInZPTMEh7M", ["_"]="L51Y1", ["`"]="88X8]?eD`@[DW=P7W8X", ["a"]="NXDWCW<P<P?L<D<;C8O;WD_L_P[P_W_WWXVWTWFXD FX@S?O@GFBJBPGPSJXFX", ["b"]="NL_VWYOVCL<D<A?A<:<:C9D:F:T9V:W:mAmA[D_L_ FBJBQGROQSJXFXASAGFB", ["c"]="LJXFX@S?O@GFBJBTIXDL<D<;C8O;WD_L_XVTQJX", ["d"]="NXDWCW<P<P?L<D<;C8O;WD_L_P[PmWmWWXVWTWFXD FX@S?O@GFBJBPGPSJXFX", ["e"]="L;C8R9R;WD_L_TYWL?L@GFBJBTIXDL<D<;C @ROROUJXFX@R", ["f"]="@DeC_K_KXCXC<<<<X6X6_<_<c?kLnMhDe", ["g"]="NT3L.E.=2@7F4J4O7P<P?L<D<;C8O;WD_L_P[P_W_WWXVWTWFXDWCW:T3 PSJXFX@S?O@GFBJBPGPS", ["h"]="NN_T[WTW<P<PROWMXIXAQA<:<:R9S:U:mAmAZF_N_", ["i"]="8A_A<:<:_A_ =n", ["j"]="<E8B05-43=6>:>_E_E8 An", ["k"]="JX?S:EJAFA<:<:F9G:H:mAmAOQaV[JOX?", ["l"]="8AmA<:<:mAm", ["m"]="eA<:<:R9S:U:_A_AZF_N_T[UX]_e_k[nTn<g<gRfWdX`XWQW<P<PROSPTOWIXAQA<", ["n"]="NA<:<:R9S:U:_A_AZF_N_T[WTW<P<PROWMXIXAQA<", ["o"]="ND_L_Q]VWYOVCL<E<@>;C8K;WD_ FX@S?K@GCDFBJBQGROQSNVKXFX", ["p"]="NA.:.:C9D:F:T9V:W:_A_A[D_L_VWYOVCL<D<A?A. AGFBJBQGROQSJXFXASAG", ["q"]="NW.P.P?L<D<;C8O;WD_L_P[P_W_WWXVWTWFXDWCW. PSJXFX@S?O@GFBJBPGPS", ["r"]="BA<:<:M9M:P:_A_A[G_Q_QXHXBSANA<", ["s"]="JMVIX@V?U@TRNUER>J<;>7F=I@DIBMDNEMH;N8U;]J_R]VTPQMV", ["t"]="@DDMAL;?><F<X6X6_<_<mCmC_K_KXCXCHDD", ["u"]="NBCHBPIP_W_WHXGWEW<P<P@K<C<=?:F:_A_AHBC", ["v"]="HJ=H=G;E<D;C=A=B?5^;`EGP`V^I?J=", ["w"]="TG=F;A;?=@?7^>`CKH[G^I`N`O^O[SKY``^W?W=V;Q;O=P?KOG?G=", ["x"]="JV>Q;FH<;7>BM7]<`FRQ`V]JMV>", ["y"]="H?05-33<6?9B@5^;`EHP`V^I?J=G<D5?0", ["z"]="JUBU<=<<;8<8=7>8B:BKX8X8_P_Q`U_U^V]UXSXBBUB", ["{"]="DF6L2H-D0A/<8<>BHBJ@L8P8R@VBXBZ<e<kAtCsIvLqFnEiK_KXHSEQHOKJKDE:F6", ["|"]="8AuA.:.:uAu", ["}"]="DEHK>K8F/C0?-;2A6B:<D<J?OBQ?S<X<_BiAn;q>vDsFtKkKeEZEXGVOROPGLEJEH", ["~"]="XAZFZVP[R^[dZcUeTaKZHPJER@P>G8H9M7N;WAZ", ["ı"]="8A_A<:<:_A_", ["İ"]="8AmA<:<:mAm =t", ["ş"]="JMVIX@V?U@TRNUER>J<;>7F=I@DIBMDNEMH;N8U;]J_R]VTPQMV F?F:K8G2A2", ["Ş"]="PReMgFgAe?c?aB]VT[L[DU>N<E<>>7E;JADFBMBRDTFTJQN=V8_8e>kEmNmUk]dW_Re I?I:N8J2D2", ["ç"]="LJXFX@S?O@GFBJBTIXDL<D<;C8O;WD_L_XVTQJX G?G:L8H2B2", ["Ç"]="RQeOgHgBb?X?PBGHBOBQDYM_JV>P<G<B>=C8N8Z=fFmPmVk__Y[Qe J?J:O8K2E2", ["ğ"]="NT3L.E.=2@7F4J4O7P<P?L<D<;C8O;WD_L_P[P_W_WWXVWTWFXDWCW:T3 PSJXFX@S?O@GFBJBPGPS >mCgKgPm", ["Ğ"]="R^R^HV>P<F<=C:H8N8Z=fFmPmVk__Y[QeOgHgBb?X?P@JBGHBOBQDVJVLLLLR^R AzFtNtSz", ["ö"]="ND_L_Q]VWYOVCL<E<@>;C8K;WD_ FX@S?K@GCDFBJBQGROQSNVKXFX Bg Og", ["Ö"]="TGmPmUkZf`Z`N]GV>P<G<B>=C8N8Z;bAkGm HgFe@^?X?PBGEDHBOBQDWKXPXXUbReOgHg Et Rt", ["ü"]="NBCHBPIP_W_WHXGWEW<P<P@K<C<=?:F:_A_AHBC Bg Og", ["Ü"]="TALBGEDJBRDUGVLVm^m^JZCU>I<B>=C:J:mAmAL Et Rt", ["á"]="NXDWCW<P<P?L<D<;C8O;WD_L_P[P_W_WWXVWTWFXD FX@S?O@GFBJBPGPSJXFX DfKk", ["é"]="L;C8R9R;WD_L_TYWL?L@GFBJBTIXDL<D<;C @ROROUJXFX@R DfKk", ["ó"]="ND_L_Q]VWYOVCL<E<@>;C8K;WD_ FX@S?K@GCDFBJBQGROQSNVKXFX EfLk", ["ú"]="NBCHBPIP_W_WHXGWEW<P<P@K<C<=?:F:_A_AHBC EfLk", ["ñ"]="NA<:<:R9S:U:_A_AZF_N_T[WTW<P<PROWMXIXAQA< @gEjLgPj", ["Á"]="LKj]=V;PJ?J9;3=DjClElFnGmInJlLlKj MPGaAPMP DsKy", ["É"]="N[<:<:m[m[gAgAXQXQRARAB[B[< GsNy", ["Í"]="8AmA<:<:mAm :sAy", ["Ó"]="TGmPmUkZf`Z`N]GV>P<G<B>=C8N8Z;bAkGm HgFe@^?X?PBGEDHBOBQDWKXPXXUbReOgHg HsOy", ["Ú"]="TALBGEDJBRDUGVLVm^m^JZCU>I<B>=C:J:mAmAL HsOy", ["Ñ"]="T_>^=^<Y;X<V<V>A_A<:<:i9k:l:m>n?mAmAkVJVm^m^@_> CtHwOtSw", ["â"]="NXDWCW<P<P?L<D<;C8O;WD_L_P[P_W_WWXVWTWFXD FX@S?O@GFBJBPGPSJXFX ?fGmOf", ["Â"]="LKj]=V;PJ?J9;3=DjClElFnGmInJlLlKj MPGaAPMP ?sGzOs", ["Î"]="8AmA<:<:mAm 5s=zEs", ["û"]="NBCHBPIP_W_WHXGWEW<P<P@K<C<=?:F:_A_AHBC @fHmPf", ["Û"]="TALBGEDJBRDUGVLVm^m^JZCU>I<B>=C:J:mAmAL CsKzSs", ["í"]="8A_A<:<:_A_ ;eAj", ["î"]=">D_D<=<=_D_ :f@mGf", ["₺"]="LOHSUZSTDK=><>G8D5I>O>P8M5R>X>mEmE[NbR]ETERNXRSEKECHCOH", ["€"]="PQSQMDMDJIDOBXI]DP<F>>H=M6M6S<S<U6U6[=[>aFkPm]eX`OgIeD_D[S[SUCUCTCSQS", ["°"]="<?nHiH_?Y7_7i?n ?f>e>c?bAcAe?f", ["¿"]="LT9L4B4;98D=KDODVKVKKBG?B@=D:J:O=QEWCT9 Gd", ["¡"]="<<4<VCVC4<4 ?d"},
    el = {["!"]="9CjAh=O Ch=O CjEh=O 9A", ["\""]="GAj=[ Cj=[ SjO[ UjO[", ["#"]="MIr;1 UrG1 ;WWW 9KUK", ["$"]="MKr;7 UrE7 WbU`W^Y`WfOjGjAh=d?[SM =`QQSGOAI?;A7G9K;I9G", ["%"]="S^j9? CjGfGbE^A[=[9`;hCjMfSf^j UMQKOGOCS?[A^E^IYMUM", ["&"]="WbY`WbUdWb[[YMEE?9A7I;OMWQ[SdQhMjIhGdKKOEW?[?^E ??;A9I=OIU G^KMOGWA[A^C", ["'"]="9CfAhCjEf?^", ["("]="AQrCf;W9E?1 Il?[;K;A?1", [")"]="AErK^IKA=31 ErIbIWEG;7", ["*"]="EGjGQ =dQW Qd=W", ["+"]="WMdM? ;Q`Q", [","]="99?7A9C;?57", ["-"]="W;Q`Q", ["."]="7=A", ["/"]="Odr/1", ["0"]="MKjEhAd=^9O;CA?KAOESKWYUfOjKj KjGh?^;O=CA? E?IAQKUYSfOj", ["1"]="MKbA? OjC? Oj?^ Md?^", ["2"]="MAbC`A^?`ChOjUhW`QW=K5? OjShU`OWCO 7C9E=EGAMAQCSG =EG?M?QASG", ["3"]="MAbC`A^?`AfIjUhWdU[IU OjShUdU`OW EUIUQQSMQCI?A?;A7G9K;I9G IUMSQMOCI?", ["4"]="MShG? UjI? Uj7KWK", ["5"]="MEj;U EjYj EhYj ;UCYOWSQSKQEMAG?;A7G9K;I9G IYOUQKOEG?", ["6"]="MUdSbU`WdUhQjEh=^9O9G=AA?MASISOOUEWAU;M KjGh?^;O;E=A G?KAQIQQOU", ["7"]="M?j;^ YjWdEKA? S^GQAG?? =dCjGjQd ?fGhUdYj", ["8"]="MIjCh?bAWEUSWW^UhIj IjEhAbA[EU KUQWU^UdShOj EU=S7K9A??G?QCSMQQKU EU?S9K9E;A?? G?MAQGQOOS", ["9"]="MU[SWKQAS=Y=`ChIjShWbWYSKKA??;A9E;I=G;E AS?W?`AdIj ShUdUYQKMEE?", [":"]="9?Y 9A", [";"]="9?Y 9?7A9C;?57", ["<"]="S[d;Q[?", ["="]="W;W`W ;K`K", [">"]="S;d[Q;?", ["?"]="MAbC`A^?`AfIjWhYdW[ESEOGMKM QjUhW`U[OW CA", ["@"]="YWYU^K`E[CUCOEKIIOISKUO K`G[EUEOII W`UK^IbMdSb^[fQjKjAf;^9Q=GEAQ?^E Y`WOWKYI", ["A"]="K3?7ACOQjQ?KKAS=S;Q;M=IGAM?W?", ["B"]="QMfOdO^IKAA=?9A=WGfQj[h^d[[OU MUWQYGWCQ?K?GAEE", ["C"]="KK^MYU[W`UhKjEhAd;Y9I;CA?KAQI", ["D"]="QMjIhGdCO?E7?3?1A1E3G7G?AE?QAUEYM[`WhMjIfK[SQ^K", ["E"]="KObQ^U^W`UhOjAh?^CWIU=S9M9G=AI?OAUI", ["F"]="KG^?`=d?hEjYh^j ShGECA;?7A5I7K?I EUWU", ["G"]="Q3??IESIbIhEjAdCYGWOWUYY`WIQAC?=A9E7M", ["H"]="SA[=^;b=hAjGhI`?C;?7?5A5E AQSW^^dfbj[fW^QGQAU?YA`I", ["I"]="EOIGSC^CdGjKjOdMSGECA??7A5I7K?I", ["J"]="AG9?I=U=b?hGjKbK[=-;)7'5)73;9ME", ["K"]="SA[=^;b=hAjGhI`?C;?7?5A5E dddh`j[hOYGW KWMSMEQ?WA^I", ["L"]="I;QGSQ[S`QjMjIdEOAE9?5?3A3E5G9GI?SAWE", ["M"]="f=[9^7b9h?jChEd=? AMKfQjWhY`Q? UM`fhjlhndhAj?pAvI", ["N"]="S=[9^7b9h?jChEd=? AMKfQjUjYh[dUAW?^AdI", ["O"]="MKjEh;Y9Q;CA?KAUOWWUfOjKjGfIYQO[I", ["P"]="UMfOdO^IKAA=?9A;QCbGfQj[j`hdbbW[SUSOW", ["Q"]="OM^IWAU?YAdEhKjUhWdUUQOCC9?5?3A3E5G9GI?UAYE", ["R"]="UMfOdO^IKAA=?9A;Q?[GfQjYj^hbbb[^UYSMUQOQESAW?[AbI", ["S"]="K3?;EI[KhGjCdC`E[SOUGQAC?=A9E7M", ["T"]="IG^?`=d?hEjYh^j ShGECA;?7A5I7K?I", ["U"]="S=[9^7b9h?jChEd?EAAI?OCSK^j Y[UAW?^AdI", ["V"]="Q=[9^7b9h?jChEd?IA?IASM[d[hWjSdS`UY^S", ["W"]="[=[9^7b9h?jChEdC? WjC? WjS? pjlh`YS?", ["X"]="SC^?^=`?hCjKhM^IEKAO?WAYIWKSK bdbh`jWhO^CE;?7?5A5E", ["Y"]="Q=[9^7b9h?jChEd?I?EC?G?OEUOY[ ^jK1G)C'A)C3G9M?^I", ["Z"]="MM^IWAU?YAdEhQjUhWdW[QMCA9?7A7E9G?GCEG?G9C/?);'9);3?9E?WI", ["["]="?;r;1 =r=1 ;rIr ;1I1", ["\\"]="?3jO9", ["]"]="?ErE1 GrG1 9rGr 91G1", ["^"]="C?^CdG^ 9WCbMW CbC?", ["_"]="C3;S;", ["`"]="9Ej?bA^C`Ab", ["a"]="CEKCO?Q7O3I3E5A9?AAGQEGEAG?MASI", ["b"]="?3I?^AdAh?j;h9d5M5A9?AECQGGOI", ["c"]="9AM?Q7O3I5A??ECII", ["d"]="CEKCO;Q7O3I5A9?AAOj GQEGEAG?MASI", ["e"]="75C9E=K=O9Q5O3K5A=?AAGI", ["f"]="33I?YCdChAj=h;d7S)-))+'/)1/3A5?9?=ACI", ["g"]="AEKCO;Q7O3I5A9?=?CC GQ;-9)5'3)53QI", ["h"]="A3I=YAdAh?j;h9d3? 3?7I;O?QCQEOCECAE?KAQI", ["i"]="1:Z 3I7Q3E3A5?;AAI", ["j"]="1:Z 3I7Q+-))%'#)%3AI", ["k"]="?3I=YAdAh?j;h9d3? 3?;OCQEOEK;I ;I?GC?IAOI", ["l"]="33I?^AdAh?j;h9d5M5A7?=ACI", ["m"]="U3I7O;Q=O9? ;EAOIQKMG? IEOOSQWQYOWEWAY?`AfI", ["n"]="G3I7O;Q=O9? ;EAOEQIQKOIEIAK?QAWI", ["o"]="??Q;Q5M3I5A=?CCEKCO?Q=O?GIEOI", ["p"]="A3I9S+' 7K9O=QEOGGEC?? 7AA?KCQI", ["q"]="AEKCO;Q7O3I5A9?AA GQ9-9);'?)A/A=QI", ["r"]="=3I9S9O?OAM?CA?GAMI", ["s"]="93I9S9O?E?A;? 3A7???CAII", ["t"]="53I;W Aj5A7?;??AEI 5YCY", ["u"]="A3I7Q3A5?9?=AEK GQCECAE?KAQI", ["v"]="A3I7Q5A7??ACEEQ EQIGQI", ["w"]="M9Q5M3G5?9?AE EQAEAAC?G?OEQQ QQUG^I", ["x"]="C3I7O?QAOAAC?I?OCSI MOKQGQ;?7?5A", ["y"]="A3I7Q3A5?9?=AEK GQ;-9)5'3)53QI", ["z"]="?3I7O;Q?QCMAE=A7?;==39)5'3)53OI", ["{"]="?ErAp=j=fC[CW?S Ap?hE^EYCU;QCMEIEE?;A3 ?OCKCG===9?5E1", ["|"]="3;r;1", ["}"]="?=rApEjEf?[?WCS ApCh=^=Y?UGQ?M=I=EC;A3 CO?K?GE=E9C5=1", ["~"]="S9K;U?WCWSM[O^S 9O;SCUOMWK[M^W", ["ı"]="13I7Q3E3A5?;AAI", ["İ"]="EOIGSC^CdGjKjOdMSGECA??7A5I7K?I Bp", ["ş"]="93I9S9O?E?A;? 3A7???CAII >?>:C8?282", ["Ş"]="K3?;EI[KhGjCdC`E[SOUGQAC?=A9E7M D?D:I8E2>2", ["ç"]="9AM?Q7O3I5A??ECII >?>:C8?282", ["Ç"]="KK^MYU[W`UhKjEhAd;Y9I;CA?KAQI H?H:M8I2B2", ["ğ"]="AEKCO;Q7O3I5A9?=?CC GQ;-9)5'3)53QI 9_>XFXK_", ["Ğ"]="Q3??IESIbIhEjAdCYGWOWUYY`WIQAC?=A9E7M =vBpJpOv", ["ö"]="??Q;Q5M3I5A=?CCEKCO?Q=O?GIEOI ;X GX", ["Ö"]="MKjEh;Y9Q;CA?KAUOWWUfOjKjGfIYQO[I Dp Pp", ["ü"]="A3I7Q3A5?9?=AEK GQCECAE?KAQI <X HX", ["Ü"]="S=[9^7b9h?jChEd?EAAI?OCSK^j Y[UAW?^AdI Gp Sp", ["á"]="CEKCO?Q7O3I3E5A9?AAGQEGEAG?MASI @WG^", ["é"]="75C9E=K=O9Q5O3K5A=?AAGI :WA^", ["ó"]="??Q;Q5M3I5A=?CCEKCO?Q=O?GIEOI >WE^", ["ú"]="A3I7Q3A5?9?=AEK GQCECAE?KAQI ?WF^", ["ñ"]="G3I7O;Q=O9? ;EAOEQIQKOIEIAK?QAWI =XA[IXM[", ["Á"]="K3?7ACOQjQ?KKAS=S;Q;M=IGAM?W? BoIu", ["É"]="KObQ^U^W`UhOjAh?^CWIU=S9M9G=AI?OAUI EoLu", ["Í"]="EOIGSC^CdGjKjOdMSGECA??7A5I7K?I ?oFu", ["Ó"]="MKjEh;Y9Q;CA?KAUOWWUfOjKjGfIYQO[I GoNu", ["Ú"]="S=[9^7b9h?jChEd?EAAI?OCSK^j Y[UAW?^AdI JoQu", ["Ñ"]="S=[9^7b9h?jChEd=? AMKfQjUjYh[dUAW?^AdI EpItQpUt", ["â"]="CEKCO?Q7O3I3E5A9?AAGQEGEAG?MASI ;WC_KW", ["Â"]="K3?7ACOQjQ?KKAS=S;Q;M=IGAM?W? =oEvMo", ["Î"]="EOIGSC^CdGjKjOdMSGECA??7A5I7K?I :oBvJo", ["û"]="A3I7Q3A5?9?=AEK GQCECAE?KAQI :WB_JW", ["Û"]="S=[9^7b9h?jChEd?EAAI?OCSK^j Y[UAW?^AdI EoMvUo", ["í"]="13I7Q3E3A5?;AAI 8V>[", ["î"]="76I:Q6E6A8?>ADI 6W=_DW", ["₺"]="G?j?? ??G@OFSQ 7QK^ 7HKT", ["€"]="KUdMjEh?`=T?IEAM?UE 7XMX 7PKP", ["°"]="7=jBgBa=^8a8g=j", ["¿"]="MW?UAWCYAW;O7A9?=AESMSQQSMS G7C9AACEII U`", ["¡"]="9;7=9AQ ;9AQ ;799AQ E`"},
    piksel = {["A"]="7233114115411051565151751", ["B"]="7031713516412165167121951", ["C"]="7136104151961", ["D"]="70317135164151951", ["E"]="70371041616411961", ["F"]="7037104161641", ["G"]="713610415463167131951", ["H"]="7031763171651", ["I"]="70371341609314931", ["J"]="7631607121951", ["K"]="603175311441135111621371148115911", ["L"]="703171961", ["M"]="70317631714115411251145113611", ["N"]="70317631714112511361147115811", ["O"]="71351041564151951", ["P"]="70317135164121651", ["Q"]="71351041564144711581119416911", ["R"]="70317135164121651371148115911", ["S"]="713510412165167121951", ["T"]="703713416", ["U"]="7031663161951", ["V"]="70314631417115711281148113911", ["W"]="70317631736112711471118115811", ["X"]="70311631114115411251145113611271147111811581109116911", ["Y"]="70311631114115411251145113614", ["Z"]="703715411451136112711181209112951", ["a"]="515314614173108111931", ["b"]="50317153146131931", ["c"]="5154106131941", ["d"]="54317153106131931", ["e"]="515310613461217311941", ["f"]="42321141605112521", ["g"]="515410613461519311b31", ["h"]="50317252116114614", ["i"]="313110521161409112911", ["j"]="43311252136150a111b21", ["k"]="5031745113611172138114911", ["l"]="30321141609112911", ["m"]="505151511351126144614", ["n"]="50515252116114614", ["o"]="51531061346131931", ["p"]="50517153146131931", ["q"]="51541061346161931", ["r"]="50515252116114611", ["s"]="515410611173148110941", ["t"]="513160511252148112921", ["u"]="50514451538111921", ["v"]="505134513181138112911", ["w"]="505144514271219113911", ["x"]="5051145111611361127111811381109114911", ["y"]="50513451618310a111b31", ["z"]="5055136112711181209112931", ["0"]="7135104156415551146113711281219113931", ["1"]="623171411051109213931", ["2"]="7135104116412165107131961", ["3"]="71351041164122641671208111951", ["4"]="70314541616416611", ["5"]="703710413165167120961", ["6"]="7234114110514165167121951", ["7"]="7037154114511361127111812", ["8"]="71351041264121651071267121951", ["9"]="7135104126414165158111941", ["!"]="103150911", ["\""]="303122312", ["#"]="723174317052135115521072137115721", ["$"]="5231714113421051116113611471108213811", ["%"]="703226311541246113711281158221911", ["&"]="723211411441125211621461366110712571319316911", ["'"]="10312", ["("]="423211411051318112921", [")"]="403212411351328110921", ["*"]="71411541135130631463118115811", ["+"]="5241506213621", [","]="217120911", ["-"]="70671", ["."]="10811", ["/"]="76311541145113611271118110911", [":"]="104110811", [";"]="2151118110911", ["<"]="65311341115110611171138115911", ["="]="505510751", [">"]="60311241145115611471128110911", ["?"]="71351041164115511362137113911", ["@"]="723311411541105133521651126115611372118112931", ["["]="2031713111911", ["\\"]="70311141125113611471158116911", ["]"]="2032114160911", ["^"]="523111411341105114511", ["_"]="70971", ["{"]="313132311061117132911", ["|"]="10317", ["}"]="303211412261117130911", ["~"]="61521551106113621", ["Ğ"]="710115011213113610415463167131951", ["Ş"]="7135104121651671219513a122b11", ["İ"]="731110371341609314931", ["Ö"]="7211141111351041564151951", ["Ç"]="71361041519613a122b11", ["Ü"]="721114111031663161951", ["ğ"]="502114211133115410613461519311b31", ["ş"]="5154106111731481109412a121b11", ["ı"]="30521161409112911", ["ö"]="5131133111531061346131931", ["ç"]="51541061319412a121b11", ["ü"]="5131133110514451538111921", ["Á"]="740113111233114115411051565151751", ["É"]="7401131110371041616411961", ["Í"]="7401131110371341609314931", ["Ó"]="7401131111351041564151951", ["Ú"]="740113111031663161951", ["Ñ"]="7112141210317631714112511361147115811", ["á"]="5331115314614173108111931", ["é"]="5331115310613461217311941", ["í"]="323110521161409112911", ["ó"]="533111531061346131931", ["ú"]="533110514451538111921", ["ñ"]="5132143110515252116114614", ["¿"]="73311351226111711081168111951", ["¡"]="103110515", ["Â"]="7301121114111233114115411051565151751", ["â"]="522111311331115314614173108111931", ["Î"]="73011211141110371341609314931", ["Û"]="7301121114111031663161951", ["î"]="31211031123110521161409112911", ["û"]="52211131133110514451538111921", ["₺"]="61317341125120611571148112921", ["€"]="62341141505112531071127312941", ["°"]="41321041134111521"},
}
    local NO = {}; for i = 1, #AL do NO[AL:byte(i)] = i - 1 end
    local GC = {}
    local function glif(f, ch)   -- {w, s = {{x, y, x, y...}}} ya da {w, r = {{x, y, w, h}}}
        local t = GC[f]; if not t then t = {}; GC[f] = t end
        if t[ch] ~= nil then return t[ch] or nil end
        local d = FN[f][ch]; if not d then t[ch] = false return nil end
        local g
        if f == "piksel" then
            g = {w = tonumber(d:sub(1, 1)) * 3 + 3, r = {}}
            for a, b, c, e in d:sub(2):gmatch("(%x)(%x)(%x)(%x)") do g.r[#g.r + 1] = {tonumber(a, 16) * 3, 30 - tonumber(b, 16) * 3, tonumber(c, 16) * 3, tonumber(e, 16) * 3} end
        else
            g = {w = NO[d:byte(1)] / 2, s = {}}
            for st in d:sub(2):gmatch("%S+") do local p = {}; for i = 1, #st - 1, 2 do p[#p + 1] = NO[st:byte(i)] / 2 - 8; p[#p + 1] = NO[st:byte(i + 1)] / 2 - 14 end g.s[#g.s + 1] = p end
        end
        t[ch] = g
        return g
    end
    local TIP = {{"ince", "\u{0130}NCE", "THIN", "FINA"}, {"kalin", "KALIN", "BOLD", "GRUESA"}, {"cift", "\u{00C7}\u{0130}FT", "DOUBLE", "DOBLE"}, {"el", "EL YAZISI", "SCRIPT", "CURSIVA"}, {"piksel", "P\u{0130}KSEL", "PIXEL", "P\u{00CD}XEL"}}
    local function C(r, g, b) return Color3.fromRGB(r, g, b) end
    local GEC = {   -- hazir renk gecisleri
        {"G\u{00F6}kku\u{015F}a\u{011F}\u{0131}", "Rainbow", "Arco\u{00ED}ris"},
        {"Ate\u{015F}", "Fire", "Fuego", {C(255, 225, 60), C(255, 130, 25), C(225, 35, 20)}},
        {"Buz", "Ice", "Hielo", {C(255, 255, 255), C(130, 215, 255), C(40, 110, 240)}},
        {"G\u{00FC}n bat\u{0131}m\u{0131}", "Sunset", "Atardecer", {C(255, 150, 40), C(255, 80, 140), C(130, 50, 200)}},
        {"Zehir", "Poison", "Veneno", {C(230, 255, 60), C(70, 220, 60), C(10, 110, 45)}},
        {"Galaksi", "Galaxy", "Galaxia", {C(50, 90, 255), C(140, 50, 230), C(255, 90, 200)}},
        {"Alt\u{0131}n", "Gold", "Oro", {C(255, 245, 170), C(245, 185, 40), C(140, 85, 25)}},
        {"Kendi ge\u{00E7}i\u{015F}in", "Your own", "El tuyo"},
    }
    local PAL = {C(255, 255, 255), C(20, 20, 24), C(235, 40, 40), C(255, 130, 25), C(255, 220, 40), C(60, 210, 70), C(20, 120, 60), C(60, 210, 235), C(45, 95, 240), C(140, 60, 230), C(255, 95, 190), C(120, 75, 40)}
    -- ===== AYARLAR =====
    local FA = "SPRB_Yazi.json"
    local O = {txt = "", tip = 1, boy = 3, kal = 0.25, gec = 1, c1 = 3, c2 = 9, tek = 1, yon = 1, blok = "Neon", levha = false, takip = true, bak = 1, yer = 1, yuk = 2, don = 0, canli = false, akan = false}
    pcall(function() if isfile(FA) then local d = HS:JSONDecode(readfile(FA)); for k, v in pairs(O) do if type(d[k]) == type(v) then O[k] = d[k] end end end end)
    local function sinir(v, a, b, d) return (type(v) == "number" and v == v) and math.clamp(v, a, b) or d end
    O.tip = math.floor(sinir(O.tip, 1, 5, 1)); O.boy = sinir(O.boy, 1, 12, 3); O.kal = sinir(O.kal, 0.2, 1.5, 0.25); O.gec = math.floor(sinir(O.gec, 0, 8, 1)); O.yuk = sinir(O.yuk, -5, 100, 2); O.don = math.floor(sinir(O.don, -180, 180, 0))
    O.yon = O.yon == 2 and 2 or 1; O.bak = O.bak == 2 and 2 or 1; O.yer = math.floor(sinir(O.yer, 1, 3, 1)); O.akan = false; O.canli = false
    for _, k in ipairs({"c1", "c2", "tek"}) do O[k] = math.floor(sinir(O[k], 1, #PAL, 1)) end
    -- ayri gelen isaretler (g + kisa cizgi gibi) tek harfe cevrilir; klavyenin kivrik tirnaklari duz olur
    local BIR = {[0x306] = {g = "\u{011F}", G = "\u{011E}"}, [0x307] = {I = "\u{0130}", i = "i"}, [0x308] = {o = "\u{00F6}", O = "\u{00D6}", u = "\u{00FC}", U = "\u{00DC}"},
        [0x327] = {s = "\u{015F}", S = "\u{015E}", c = "\u{00E7}", C = "\u{00C7}"}, [0x302] = {a = "\u{00E2}", A = "\u{00C2}", i = "\u{00EE}", I = "\u{00CE}", u = "\u{00FB}", U = "\u{00DB}"}}
    BIR[0x326] = BIR[0x327]; BIR[0x30C] = BIR[0x306]
    local ES = {}
    for k, v in pairs({["'"] = "\u{2019}\u{2018}\u{00B4}\u{02BC}\u{2032}", ['"'] = "\u{201C}\u{201D}\u{201E}\u{00AB}\u{00BB}", ["-"] = "\u{2013}\u{2014}\u{2212}", [" "] = "\u{00A0}\t", ["\u{015F}"] = "\u{0219}", ["\u{015E}"] = "\u{0218}", ["\u{011F}"] = "\u{01E7}", ["\u{011E}"] = "\u{01E6}",
        a = "\u{00E0}\u{00E4}\u{00E3}\u{00E5}\u{0259}", A = "\u{00C0}\u{00C4}\u{00C3}\u{00C5}\u{018F}", e = "\u{00E8}\u{00EA}\u{00EB}", E = "\u{00C8}\u{00CA}\u{00CB}", i = "\u{00EC}\u{00EF}", I = "\u{00CC}\u{00CF}", o = "\u{00F2}\u{00F4}\u{00F5}", O = "\u{00D2}\u{00D4}\u{00D5}", u = "\u{00F9}", U = "\u{00D9}", n = "\u{0144}", y = "\u{00FD}\u{00FF}", Y = "\u{00DD}"}) do
        for _, c in utf8.codes(v) do ES[utf8.char(c)] = k end
    end
    local function harfler(s)
        local l = {}
        pcall(function() for _, c in utf8.codes(s) do
            local b = BIR[c]
            if b then if b[l[#l]] then l[#l] = b[l[#l]] end
            elseif c == 0x2026 then for _ = 1, 3 do l[#l + 1] = "." end
            elseif (c >= 0x300 and c <= 0x36F) or (c >= 0x200B and c <= 0x200F) or c == 0xFE0F or c == 0xFEFF then   -- gorunmeyen isaret
            else local h = utf8.char(c); l[#l + 1] = ES[h] or h end
        end end)
        return l
    end
    local kay = 0
    local function kaydet() kay = kay + 1; local n = kay; task.delay(1, function() if n == kay then pcall(function() writefile(FA, HS:JSONEncode(O)) end) end end) end
    local Y = {p = {}, faz = 0}   -- p: anahtar -> {m = model, e = parca, c = renk}
    GENV.SPRB_YAZI = Y
    Y.O = O; Y.TIP = TIP; Y.GEC = GEC
    -- ===== YERLESIM: yazi -> parcalar. Sola dayali: sona harf eklenince eskiler yerinden oynamaz =====
    local function genis() local c = A.v2Ctx(); return c and math.min(c.zone.Size.X, c.zone.Size.Z) - 12 or 88 end
    local function plan(txt)
        local f = TIP[O.tip][1]; local ff = f
        local u = O.boy / 21
        local t = math.max(0.2, f == "kalin" and O.kal * 2.2 or f == "cift" and O.kal * 0.75 or O.kal)
        local ara = f == "kalin" and O.kal * 1.4 or 0
        local yl = {}; local mw, yok = O.boy * 24, 0   -- satir ~25 harf; uzun yazida genisler ki kule gibi olmasin
        do
            local tw = 0; for _, ch in ipairs(harfler(txt)) do local g = ch ~= " " and glif(ff, ch); tw = tw + (g and g.w * u + ara or 11 * u) end
            local h = math.sqrt(tw * O.boy * 1.75 * 2)   -- en = 2 x boy olacak genislik
            while mw < h do mw = mw * 1.5 end
            mw = math.min(mw, genis())
        end
        local sat, cur, x = {}, {}, 0
        local function yeni() sat[#sat + 1] = {l = cur, w = x}; cur = {}; x = 0 end
        local hl = harfler(txt)
        local function kelime(i)   -- i. harfin oldugu kelimenin eni
            local a, b = i, i; while hl[a - 1] and hl[a - 1] ~= " " and hl[a - 1] ~= "\n" do a = a - 1 end; while hl[b + 1] and hl[b + 1] ~= " " and hl[b + 1] ~= "\n" do b = b + 1 end
            local t2 = 0; for q = a, b do local g = glif(ff, hl[q]); if g then t2 = t2 + g.w * u + ara end end return t2
        end
        for hi, ch in ipairs(hl) do
            if ch == "\n" then yeni()
            elseif ch == " " then cur[#cur + 1] = {x = x, w = 11 * u, bos = true}; x = x + 11 * u
            elseif ch ~= "\r" then
                local g = glif(ff, ch)
                if g then
                    local w = g.w * u + ara
                    if x + w > mw and #cur > 0 then   -- satir doldu: son bosluktan, yoksa harften bol
                        local k; for i = #cur, 1, -1 do if cur[i].bos then k = i break end end
                        if k and kelime(hi) > mw then k = nil end   -- satirdan uzun kelime (link): bosluktan degil, harften bolunur
                        local kal = {}
                        if k then for i = k + 1, #cur do kal[#kal + 1] = cur[i] end; for i = #cur, k, -1 do cur[i] = nil end; x = #cur > 0 and cur[#cur].x + cur[#cur].w or 0 end
                        yeni()
                        for _, h in ipairs(kal) do h.x = x; cur[#cur + 1] = h; x = x + h.w end
                    end
                    cur[#cur + 1] = {x = x, w = w, g = g, ch = ch}; x = x + w
                else yok = yok + 1; if #yl < 8 and not table.find(yl, ch) then yl[#yl + 1] = ch end end
            end
        end
        yeni()
        local it, enw = {}, 0
        for _, s in ipairs(sat) do enw = math.max(enw, s.w) end
        local ny = O.blok .. "Block"
        local mnx, mxx, mny, mxy = 1e9, -1e9, 1e9, -1e9
        local function ekle(k, x0, y0, ang, w, h, z)
            local c, s = math.abs(math.cos(ang)), math.abs(math.sin(ang))
            local hx, hy = (c * w + s * h) / 2, (s * w + c * h) / 2
            mnx = math.min(mnx, x0 - hx); mxx = math.max(mxx, x0 + hx); mny = math.min(mny, y0 - hy); mxy = math.max(mxy, y0 + hy)
            it[#it + 1] = {k = k, n = ny, x = x0, y = y0, s = Vector3.new(math.max(0.2, w), math.max(0.2, h), 0.4), cf = CFrame.new(x0, y0, z) * CFrame.Angles(0, 0, ang)}
        end
        for si, s in ipairs(sat) do
            local ox, oy = (not O.canli and (enw - s.w) / 2 or 0), -(si - 1) * O.boy * 1.75
            for _, h in ipairs(s.l) do if h.g then
                local on = string.format("%s|%s|%.2f|%.2f|%s|%.2f|%.2f|", h.ch, f, O.boy, t, O.blok, ox + h.x, oy)
                local q = 0
                if h.g.r then
                    for _, r in ipairs(h.g.r) do q = q + 1; ekle(on .. q, ox + h.x + (r[1] + r[3] / 2) * u, oy + (r[2] - r[4] / 2) * u, 0, r[3] * u, r[4] * u, 0) end
                else
                    local bx = ox + h.x + ara / 2
                    for _, p in ipairs(h.g.s) do
                        local n = #p / 2
                        if n == 1 then q = q + 1; ekle(on .. q, bx + p[1] * u, oy + p[2] * u, 0, t * 1.2, t * 1.2, 0)
                        else
                            local kap = n > 3 and p[1] == p[n * 2 - 1] and p[2] == p[n * 2]
                            local function yn(i) return math.atan2(p[i * 2 + 2] - p[i * 2], p[i * 2 + 1] - p[i * 2 - 1]) end
                            local function uc(a, b) local d = math.abs((b - a + math.pi) % (2 * math.pi) - math.pi) / 2; return t / 2 * math.min(1, math.tan(math.min(d, 1.2))) end   -- koseler bosluksuz birlessin
                            for i = 1, n - 1 do
                                local x1, y1, x2, y2 = p[i * 2 - 1] * u, p[i * 2] * u, p[i * 2 + 1] * u, p[i * 2 + 2] * u
                                local L0 = math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2)
                                if L0 > 0.01 then
                                    local a = yn(i)
                                    local e1 = i > 1 and uc(yn(i - 1), a) or kap and uc(yn(n - 1), a) or 0
                                    local e2 = i < n - 1 and uc(a, yn(i + 1)) or kap and uc(a, yn(1)) or 0
                                    local dx, dy = (x2 - x1) / L0, (y2 - y1) / L0
                                    q = q + 1
                                    ekle(on .. q, bx + (x1 + x2) / 2 + dx * (e2 - e1) / 2, oy + (y1 + y2) / 2 + dy * (e2 - e1) / 2, a, L0 + e1 + e2, t, q % 2 * 0.02)
                                end
                            end
                        end
                    end
                end
            end end
        end
        if #it == 0 then return {it = it, yok = yok, yl = yl, harf = 0} end
        local nh = #it
        -- arka levha: butun harfleri tek parca yapar (tek tasiyici yeter). Kapaliyken gorunmez
        local pay = O.levha and O.boy * 0.22 or 0
        local lx0, lx1, ly0, ly1 = mnx - pay, mxx + pay, mny - pay, mxy + pay
        local n = math.max(1, math.ceil((lx1 - lx0) / 60))
        local w = (lx1 - lx0) / n
        for i = 1, n do
            local s = Vector3.new(math.max(0.2, w + (n > 1 and 0.4 or 0)), math.max(0.2, ly1 - ly0), 0.2)
            local p = Vector3.new(lx0 + w * (i - 0.5), (ly0 + ly1) / 2, -0.27)
            it[#it + 1] = {k = string.format("L|%.2f|%.2f|%.2f|%.2f|%s", p.X, p.Y, s.X, s.Y, tostring(O.levha)), lev = true, giz = not O.levha, s = s, cf = CFrame.new(p), x = p.X, y = p.Y}
        end
        return {it = it, yok = yok, yl = yl, harf = nh, x0 = mnx, x1 = mxx, y0 = mny, y1 = mxy, cx = (lx0 + lx1) / 2, by = ly0, h = ly1 - ly0, w = lx1 - lx0}
    end
    Y.plan = plan
    -- ===== RENK =====
    local function ara2(a, b, t) return Color3.new(a.R + (b.R - a.R) * t, a.G + (b.G - a.G) * t, a.B + (b.B - a.B) * t) end
    local function gecis(k, t, faz)
        if k == 0 then return PAL[O.tek] end
        if k == 1 then return Color3.fromHSV((t * 0.85 + faz) % 1, 0.9, 1) end
        local l = GEC[k][4] or {PAL[O.c1], PAL[O.c2]}
        local q = (t / 2 + faz) % 1; q = 1 - math.abs(2 * q - 1)   -- ucu ucuna bagli: akarken ziplamaz
        q = q * (#l - 1); local i = math.min(#l - 2, math.floor(q))
        return ara2(l[i + 1], l[i + 2], q - i)
    end
    local LEV = C(16, 17, 22)
    local function renk(e, P)
        if e.lev then return LEV end
        local t = O.yon == 2 and (P.y1 - e.y) / math.max(0.01, P.y1 - P.y0) or (e.x - P.x0) / math.max(0.01, P.x1 - P.x0)
        return gecis(O.gec, math.clamp(t, 0, 1), Y.faz)
    end
    local function b3(c) return {math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5)} end
    local function fark(a, b) return math.abs(a.R - b.R) + math.abs(a.G - b.G) + math.abs(a.B - b.B) > 0.012 end
    -- ===== DURUM =====
    local draw
    local function sayac() local n, ms = 0, {}; for k, v in pairs(Y.p) do if v.m.Parent and v.m:FindFirstChild("PPart") then n = n + 1; ms[n] = v.m else Y.p[k] = nil end end return n, ms end
    Y.say = sayac
    local function kendi()   -- script yeniden acildiysa eski yazinin bloklari (sadece silmek icin)
        local l, r = {}, A.infBlocks(); if not r then return l end
        local has = {}; for _, v in pairs(Y.p) do has[v.m] = true end
        for _, m in ipairs(r:GetChildren()) do if not has[m] and m:GetAttribute("SPRBYazi") then l[#l + 1] = m end end
        return l
    end
    local function dz(v) v = Vector3.new(v.X, 0, v.Z); return v.Magnitude > 0.01 and v.Unit or Vector3.new(0, 0, -1) end
    local function yawOf(v) return math.atan2(-v.X, -v.Z) end
    local function hedef()   -- yazinin alt ortasi nerede, hangi yone
        local ch = LP.Character; local r = ch and ch:FindFirstChild("HumanoidRootPart"); if not r then return nil end
        local f = dz(r.CFrame.LookVector)
        local cam = WS.CurrentCamera
        local p = r.Position + (O.yer == 1 and Vector3.new(0, 3 + O.yuk, 0) or f * (O.yer == 2 and 8 or -4) + Vector3.new(0, O.yuk - 3, 0))
        local y = O.bak == 1 and cam and yawOf(dz(cam.CFrame.LookVector)) or yawOf(O.yer == 3 and f or f * -1)
        return p, y + math.rad(O.don)
    end
    local function donEkle(d) O.don = (O.don + d + 180) % 360 - 180 end
    local function taban(P, p, y) return CFrame.new(p) * CFrame.Angles(0, y, 0) * CFrame.new(-P.cx, -P.by, 0) end   -- yazi uzayi -> dunya
    local function simdi()   -- duran yazinin tabani (bir bloktan okunur)
        for _, v in pairs(Y.p) do local pp = v.m.Parent and v.m:FindFirstChild("PPart"); if pp then return pp.CFrame * v.e.cf:Inverse() end end
    end
    -- takip: SURUS her karede bunu cagirir
    local function yz(S)
        local p1, B
        for _, v in pairs(Y.p) do local p = S.byM[v.m]; if p then B = p.rel * v.e.cf:Inverse() break end end
        if not B then return nil end
        local Bi = B:Inverse()
        local T0 = CFrame.new(S.pos) * CFrame.Angles(0, S.yaw, 0) * B
        local P = Y.P
        Y.cy = yawOf(T0.LookVector); p1 = (T0 * CFrame.new(P.cx, P.by, 0)).Position
        return function(S2, dt)
            local p, y = hedef(); if not p then return end
            if not (Y.kilit or UIS:GetFocusedTextBox()) then   -- Q / E: basili tutunca doner
                local q = ((SR.pad.Q or UIS:IsKeyDown(Enum.KeyCode.Q)) and 1 or 0) - ((SR.pad.E or UIS:IsKeyDown(Enum.KeyCode.E)) and 1 or 0)
                if q ~= 0 then donEkle(q * 130 * dt); y = y + math.rad(q * 130 * dt); Y.qe = true elseif Y.qe then Y.qe = nil; O.don = math.floor(O.don + 0.5); kaydet() end
            end
            if not Y.kilit then Y.cy = Y.cy + ((y - Y.cy + math.pi) % (2 * math.pi) - math.pi) * math.min(1, 12 * dt) end
            local d = p - p1; local m = d.Magnitude
            if m > 0.01 then p1 = p1 + d.Unit * math.min(m, math.min(m * 14, 2000) * dt) end
            local T = taban(P, p1, Y.cy) * Bi
            S2.pos = T.Position; S2.yaw = yawOf(T.LookVector)
        end
    end
    local function dur() if SR.run then local ok = SR.stop(); return ok end return true end
    local function takip()   -- basimin ustunde tasi (arkada calisir)
        if Y.tk then return end
        Y.tk = true; Y.hata = nil
        task.spawn(function()
            local _, ms = sayac()
            local ok, e = true, nil
            local u = Y.uc; Y.uc = nil
            if u and #ms > 0 then   -- yeni ve kayan harfler servoyla yerine ucar, sonra takip surer
                local rel, vardi = {}, false; for _, v in pairs(Y.p) do rel[v.m] = v.e.cf end
                ok, e = pcall(SR.go, ms, {name = L("YAZI", "TEXT", "TEXTO"), follow = true, yz = yz, hedef = {cf0 = u.B, rel = rel, duz = true, bitti = function(S2) if not S2.fixing then vardi = true; if (S2.left or 0) > 0 then u.ek = S2.left; SR.stop() elseif u.son then u.son() end end end}})
                if u.ek and not GENV.SPRB_HALT then   -- servoyla gelmeyen parca: Move Tool yerine koyar, takip surer
                    log("YAZI | servoyla gelmeyen " .. u.ek .. ": Move Tool ile tamamlaniyor"); local B2; for _, v in pairs(Y.p) do if v.m.Parent and SR.sonP and SR.sonP[v.m] then B2 = v.m.PPart.CFrame * v.e.cf:Inverse() break end end
                    Y.yedek(B2 or u.B); if u.son then u.son() end
                    ok, e = pcall(SR.go, ms, {name = L("YAZI", "TEXT", "TEXTO"), follow = true, yz = yz})
                end
                if ok and not vardi and not GENV.SPRB_HALT and SR.eksik then   -- servo yetmedi: Move Tool yedek
                    log("YAZI | servo yetmedi, harfler Move Tool ile"); Y.yedek(u.B); if u.son then u.son() end
                    ok, e = pcall(SR.go, ms, {name = L("YAZI", "TEXT", "TEXTO"), follow = true, yz = yz})
                end
            elseif #ms > 0 then ok, e = pcall(SR.go, ms, {name = L("YAZI", "TEXT", "TEXTO"), follow = true, yz = yz}) end
            if not ok then log("YAZI HATASI (takip): " .. tostring(e)) end
            Y.tk = nil; if draw then draw() end
        end)
    end
    -- ===== KURMA =====
    local function levhaBlok(need)   -- levha icin elde olan ilk siradan blok
        for _, n in ipairs({"Plastic", "SmoothWood", "Wood", "Concrete", "Stone", O.blok}) do if GENV.SPRB_Avail(n .. "Block") >= need then return n .. "Block" end end
        return O.blok .. "Block"
    end
    local function abs3(c, s) local r, u, l = c.RightVector, c.UpVector, c.LookVector
        return Vector3.new(math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z, math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z, math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) * 0.5 end
    -- parcalari arsada, verilen donusle (arsaya gore) kur. donus: {parca -> model}, taban (dunya), eksik
    local function arsada(add, R, P)
        local c = A.v2Ctx(); if not c then return nil, L("Arsa yok", "No plot", "Sin parcela") end
        local a, b = Vector3.new(1e9, 1e9, 1e9), Vector3.new(-1e9, -1e9, -1e9)
        for _, e in ipairs(add) do
            local cf = R * e.cf; local h, p = abs3(cf, e.s), cf.Position; local u, w = p - h, p + h
            a = Vector3.new(math.min(a.X, u.X), math.min(a.Y, u.Y), math.min(a.Z, u.Z)); b = Vector3.new(math.max(b.X, w.X), math.max(b.Y, w.Y), math.max(b.Z, w.Z))
        end
        local box = b - a
        if box.X > c.zone.Size.X - 6 or box.Z > c.zone.Size.Z - 6 then return nil, L("Yaz\u{0131} arsaya s\u{0131}\u{011F}m\u{0131}yor, boyu k\u{00FC}\u{00E7}\u{00FC}lt", "Text does not fit the plot, make it smaller", "No cabe en la parcela, hazlo m\u{00E1}s peque\u{00F1}o") end
        local l = K.yazi.yer({box = box}, c.zone, math.clamp(1170 - box.Y, 300, 1000))   -- cok yukarda kurulur: kimsenin yapisina degmez
        local zl = CFrame.new(l.Position - Vector3.new((a.X + b.X) / 2, a.Y, (a.Z + b.Z) / 2)) * R
        do   -- blok yetmiyorsa eksigi bastan tek seferde INF uretir
            local ih = {}
            for _, e in ipairs(add) do if not e.lev then ih[e.n] = (ih[e.n] or 0) + math.max(1, math.ceil(e.s.X * e.s.Y * e.s.Z / 8 - 0.001)) end end
            for nm, k in pairs(ih) do local av = math.max(0, GENV.SPRB_Avail(nm))
                if av < k and GENV.SPRB_RunInf then
                    log(string.format("YAZI | %s: %d gerekli, elde %d -> INF", nm, k, av))
                    A.notify(string.format(L("%d blok eksik, INF ile \u{00FC}retiliyor", "%d blocks missing, making them with INF", "Faltan %d bloques, INF"), k - av))
                    A.busy = true; local ok, er = pcall(GENV.SPRB_RunInf, nm, k - av, "YAZI INF"); A.busy = false
                    if not ok then log("YAZI HATASI (INF): " .. tostring(er)) end
                    A.waitFor(function() return GENV.SPRB_Avail(nm) >= k or GENV.SPRB_HALT end, 4)
                end
            end
        end
        local got, eks = {}, 0
        for s0 = 1, #add, 200 do
            Y.ilr = #add > 200 and math.floor((s0 - 1) / #add * 100) or nil
            if GENV.SPRB_HALT and s0 > 1 then eks = eks + #add - s0 + 1 break end
            local y = {ad = "yazi_g", baslik = "YAZI", tip = "surus", blocks = {}, rel = {}, box = box, org = Vector3.new(0, 0, 0)}
            local g = {}
            for i = s0, math.min(#add, s0 + 199) do
                local e = add[i]
                if e.lev then e.n = levhaBlok(math.ceil(e.s.X * e.s.Y * e.s.Z / 8)) end
                local j = #g + 1; g[j] = e
                y.blocks[j] = {n = e.n, s = {e.s.X, e.s.Y, e.s.Z}, c = b3(renk(e, P)), lcf = {e.cf:GetComponents()}}; y.rel[j] = e.cf
            end
            local r = K.yazi.kur(y, zl) or {}
            for j, e in ipairs(g) do local m = r[j]; if m and m.Parent and m:FindFirstChild("PPart") then got[e] = m; pcall(function() m:SetAttribute("SPRBYazi", e.k) end) else eks = eks + 1 end end
        end
        Y.ilr = nil
        return got, c.zone.CFrame * zl, eks
    end
    local function ozellik(got)   -- carpisma kapali, kapali levha gorunmez
        local cc, gz = {}, {}
        for e, m in pairs(got) do if m.Parent then if m.PPart.CanCollide then cc[#cc + 1] = m end; if e.giz then gz[#gz + 1] = m end end end
        if #cc > 0 then SR.props(cc, "Collision") end
        if #gz > 0 then SR.props(gz, "Transparency", "100") end
        A.waitFor(function() for _, m in ipairs(cc) do if m.Parent and m.PPart.CanCollide then return false end end return true end, 3)
        local n = 0; for _, m in ipairs(cc) do if m.Parent and m.PPart.CanCollide then n = n + 1 end end
        if n > 0 then log("YAZI | carpismasi kapanmayan " .. n) end
    end
    local function sil(l)
        if #l == 0 then return true end
        A.ensure("DeleteTool"); GENV.SPRB_V2.delete(A.v2Ctx(), l)
        return A.waitFor(function() for _, m in ipairs(l) do if m.Parent then return false end end return true end, 5 + #l * 0.02)
    end
    -- arsada kurulan yeni harfleri havadaki yazinin yanina gotur (donmeden, sadece kayma)
    local function gotur(got, B0, B1)
        local rf = A.rfOf("TrowelTool", "OperationRF"); if not rf then return 0 end
        local sh, l = B1.Position - B0.Position, {}
        for e, m in pairs(got) do local cf = m.PPart.CFrame; l[#l + 1] = {m = m, cf = cf, w = cf.Position + sh} end
        if sh.Magnitude < 0.05 then return 0 end
        A.ensure("TrowelTool")
        local function kalan() local r = {}; for _, q in ipairs(l) do if q.m.Parent and (q.m.PPart.Position - q.w).Magnitude > 1 then r[#r + 1] = q end end return r end
        local r = l
        for tur = 1, 2 do
            for i = 1, #r, 100 do
                local ms = {}; for j = i, math.min(#r, i + 99) do ms[#ms + 1] = r[j].m end
                local q, fin = r[i], nil
                task.spawn(function() pcall(function() rf:InvokeServer(ms, q.cf, q.cf + sh, "Move") end); fin = true end)
                A.waitFor(function() return fin end, 2)
            end
            A.waitFor(function() return #kalan() == 0 end, 1.5)
            r = kalan(); if #r == 0 then break end
        end
        return #r, r
    end
    local function boya()   -- rengi degisen bloklar tek istekte
        local pk, up = {}, {}
        for _, v in pairs(Y.p) do if v.m.Parent then local c = renk(v.e, Y.P); if fark(c, v.c) then pk[#pk + 1] = {v.m, c}; up[#up + 1] = {v, c} end end end
        if #pk == 0 then return 0 end
        A.ensure("PaintingTool"); local rf = A.rfOf("PaintingTool"); if not rf then return 0 end
        local ok = pcall(function() for i = 1, #pk, 500 do rf:InvokeServer(#pk <= 500 and pk or table.move(pk, i, math.min(#pk, i + 499), 1, {})) end end)
        if ok then for _, u in ipairs(up) do u[1].c = u[2] end end
        return #pk
    end
    -- anahtar: sekil|x|y|sira. ayni sekildeki harf baska yere kaydiysa yeniden kurulmaz, tasinir
    local function ayir(k) local a, x, y, q = k:match("^(.*)|(%-?%d+%.%d+)|(%-?%d+%.%d+)|(%d+)$"); return a, x, y, q end
    local function harfEsle(add, P)   -- donus: {{v = eski kayit, k = eski anahtar, e = yeni parca}}
        local want = {}; for _, e in ipairs(P.it) do want[e.k] = true end
        local es, sr = {}, {}
        for k, v in pairs(Y.p) do if not want[k] then
            local a, x, y, q = ayir(k)
            if a then local g = a .. "|" .. x .. "|" .. y; local h = es[g]; if not h then h = {a = a, x = tonumber(x), y = tonumber(y), q = {}, n = 0}; es[g] = h; sr[#sr + 1] = h end; h.q[q] = {v = v, k = k}; h.n = h.n + 1 end
        end end
        if #sr == 0 then return {} end
        local kv = {}; for _, o in ipairs(sr) do kv[o.a] = kv[o.a] or {}; table.insert(kv[o.a], o) end
        local yn, ys = {}, {}
        for _, e in ipairs(add) do
            local a, x, y, q = ayir(e.k)
            if a then local g = a .. "|" .. x .. "|" .. y; local h = yn[g]; if not h then h = {a = a, x = tonumber(x), y = tonumber(y), q = {}, n = 0}; yn[g] = h; ys[#ys + 1] = h end; h.q[q] = e; h.n = h.n + 1 end
        end
        local out = {}
        for _, h in ipairs(ys) do
            local b, bd
            for _, o in ipairs(kv[h.a] or {}) do if not o.al and o.n == h.n then local d = math.abs(o.x - h.x) + math.abs(o.y - h.y) * 3; if not bd or d < bd then b, bd = o, d end end end
            if b then
                local ok = true; for q in pairs(h.q) do if not b.q[q] then ok = false end end
                if ok then b.al = true; for q, e in pairs(h.q) do out[#out + 1] = {v = b.q[q].v, k = b.q[q].k, e = e, dx = h.x - b.x, dy = h.y - b.y} end end
            end
        end
        return out
    end
    local function harfTasi(l, B)   -- ayni miktar kayanlar tek istekte. donus: yerine gelmeyen sayisi
        local rf = A.rfOf("TrowelTool", "OperationRF"); if not rf then return #l end
        A.ensure("TrowelTool")
        local function yerde(t) local pp = t.v.m.Parent and t.v.m:FindFirstChild("PPart"); return pp and (pp.Position - (B * t.e.cf).Position).Magnitude < 0.15 end
        for tur = 1, 3 do
            local g, s = {}, {}
            for _, t in ipairs(l) do if t.v.m.Parent and not yerde(t) then local k = string.format("%.2f %.2f", t.dx, t.dy); if not g[k] then g[k] = {}; s[#s + 1] = g[k] end table.insert(g[k], t) end end
            if #s == 0 then break end
            for _, q in ipairs(s) do for i = 1, #q, 100 do
                local ms = {}; for j = i, math.min(#q, i + 99) do ms[#ms + 1] = q[j].v.m end
                local cf = q[i].v.m.PPart.CFrame; local sh = (B * q[i].e.cf).Position - cf.Position
                local fin; task.spawn(function() pcall(function() rf:InvokeServer(ms, cf, cf + sh, "Move") end); fin = true end)
                A.waitFor(function() return fin and yerde(q[i]) end, 1.2)
            end end
        end
        local n = 0
        for _, t in ipairs(l) do Y.p[t.k] = nil end
        for _, t in ipairs(l) do if yerde(t) then t.v.e = t.e; Y.p[t.e.k] = t.v; pcall(function() t.v.m:SetAttribute("SPRBYazi", t.e.k) end) else n = n + 1; t.kotu = true end end
        return n
    end
    local function yerles(l)   -- kayan harflerin kaydi yeni yerine gecer
        for _, t in ipairs(l) do Y.p[t.k] = nil end
        for _, t in ipairs(l) do t.v.e = t.e; Y.p[t.e.k] = t.v; pcall(function() t.v.m:SetAttribute("SPRBYazi", t.e.k) end) end
    end
    Y.yedek = function(B)   -- butun parcalari olmasi gereken yere Move Tool ile (ayni miktar kayanlar tek istekte, istekler ust uste)
        local rf = A.rfOf("TrowelTool", "OperationRF"); if not rf then return end
        A.ensure("TrowelTool")
        for tur = 1, 3 do
            local g, s, uc = {}, {}, 0
            for _, v in pairs(Y.p) do local pp = v.m.Parent and v.m:FindFirstChild("PPart"); if pp then local d = (B * v.e.cf).Position - pp.Position; if d.Magnitude > 0.15 then local k = string.format("%.1f %.1f %.1f", d.X, d.Y, d.Z); local q = g[k]; if not q or #q >= 100 then q = {d = d, cf = pp.CFrame}; g[k] = q; s[#s + 1] = q end q[#q + 1] = v.m end end end
            if #s == 0 then break end
            for _, q in ipairs(s) do A.waitFor(function() return uc < (tur == 1 and 16 or 2) end, 2); uc = uc + 1; task.spawn(function() pcall(function() rf:InvokeServer(q, q.cf, q.cf + q.d, "Move") end); uc = uc - 1 end) end
            A.waitFor(function() return uc == 0 end, 3); task.wait(0.15)
        end
    end
    local function sahiplen(P)   -- script yeniden acildi: duran yazinin parcalari tekrar kullanilir. donus: silinecek artiklar
        local l = kendi(); if #l == 0 then return {} end
        local want = {}; for _, e in ipairs(P.it) do want[e.k] = e end
        local B, art, n = nil, {}, 0
        for _, m in ipairs(l) do
            local pp, k = m:FindFirstChild("PPart"), m:GetAttribute("SPRBYazi"); local e = want[k]
            if pp and e and not Y.p[k] then
                local b = pp.CFrame * e.cf:Inverse()
                if not B then B = b end
                if (B.Position - b.Position).Magnitude < 0.4 and B.LookVector:Dot(b.LookVector) > 0.99 and B.UpVector:Dot(b.UpVector) > 0.99 then Y.p[k] = {m = m, e = e, c = pp.Color}; n = n + 1 else art[#art + 1] = m end
            else art[#art + 1] = m end
        end
        if n > 0 and n < 3 then for k, v in pairs(Y.p) do art[#art + 1] = v.m; Y.p[k] = nil end n = 0 end
        log(string.format("YAZI | duran yazi bulundu: %d parca tekrar kullaniliyor, %d artik", n, #art))
        return art
    end
    local function uygula(P)   -- istenen yazi ile duran yaziyi karsilastir, sadece farki yap
        local t0 = os.clock()
        local n0 = sayac()
        local art = {}
        if n0 == 0 then art = sahiplen(P); n0 = sayac(); if n0 > 0 then Y.P = P end end
        local want, add, rem = {}, {}, {}
        for _, e in ipairs(P.it) do want[e.k] = e; if not Y.p[e.k] then add[#add + 1] = e end end
        local kay = harfEsle(add, P); local kayE, kayV = {}, {}
        do   -- cok farkli yone kayma: tek tek tasimak yeniden kurmaktan uzun surerse azlar yeniden kurulur
            local g, n = {}, 0
            for _, t in ipairs(kay) do local k = string.format("%.2f %.2f", t.dx, t.dy); if not g[k] then g[k] = 0; n = n + 1 end g[k] = g[k] + 1; t.gk = k end
            if n > 40 then local k2 = {}; for _, t in ipairs(kay) do if g[t.gk] >= 40 then k2[#k2 + 1] = t end end kay = k2 end
        end
        for _, t in ipairs(kay) do kayE[t.e] = true; kayV[t.v] = true end
        if #kay > 0 then local a2 = {}; for _, e in ipairs(add) do if not kayE[e] then a2[#a2 + 1] = e end end add = a2 end
        for k, v in pairs(Y.p) do if want[k] then v.e = want[k] elseif not kayV[v] then rem[#rem + 1] = v.m end end
        local kalir = n0 - #rem   -- tekrar kullanilan parca
        for _, m in ipairs(art) do rem[#rem + 1] = m end
        if #add == 0 and #rem == 0 and #kay == 0 then Y.P = P; boya(); return true end
        local c = A.v2Ctx(); if not c then return nil, L("Arsa yok", "No plot", "Sin parcela") end
        local yeni = kalir <= 0   -- eskiden kalan yok: bastan
        local eskiB = n0 > 0 and not Y.tk and simdi() or nil
        local ePx = Y.P
        local got, B, eks
        if yeni then
            if not dur() then return nil, L("Durdurulamad\u{0131}", "Could not stop", "No se pudo parar") end
            if #rem > 0 then A.busy = true; sil(rem); A.busy = false end
            got, B, eks = arsada(add, CFrame.new(), P)
            if not got then return nil, B end
        else
            local bizim = Y.tk
            Y.kilit = true
            local ok, e = pcall(function()
                local R = bizim and CFrame.Angles(0, Y.cy or 0, 0) or (function() local s = simdi(); return CFrame.new(s.Position):Inverse() * s end)()
                local z = c.zone.CFrame
                if #add == 0 then got, B, eks = {}, CFrame.new(), 0 return end
                got, B, eks = arsada(add, (CFrame.new(z.Position):Inverse() * z):Inverse() * R, P)
            end)
            if not ok then log("YAZI HATASI: " .. tostring(e)) got, B = nil, "?" end
            if bizim and not dur() then Y.kilit = nil return nil, L("Durdurulamad\u{0131}", "Could not stop", "No se pudo parar") end
            Y.kilit = nil
            if not got then return nil, B end
            local B1 = simdi()
            local kal, kl = 0, nil
            if SR.tasi and (#add > 0 or #kay > 0) then   -- servoyla: hepsi ayni anda
                local hd, sab = {}, {}
                for _, v in pairs(Y.p) do hd[v.m] = B1 * v.e.cf end
                for _, t in ipairs(kay) do hd[t.v.m] = B1 * t.e.cf end
                for e2, m in pairs(got) do hd[m] = B1 * e2.cf end
                if O.takip then
                    local no = SR.ayir(hd)   -- yapisik harfler toplu istekle ayrilir
                    local k1, k2 = {}, {}; for _, t in ipairs(kay) do if no[t.v.m] then k2[#k2 + 1] = t else k1[#k1 + 1] = t end end   -- k2: ayrilamayan, Move Tool yedek
                    if #k2 > 0 then local n = harfTasi(k2, B1); eks = eks + n; for _, t in ipairs(k2) do if t.kotu then rem[#rem + 1] = t.v.m end end end
                    yerles(k1); kay = {}
                    Y.uc = {B = B1}; log(string.format("YAZI | servoyla ucacak: yeni %d, kayan %d, Move Tool %d", #add - eks, #k1, #k2))
                else
                    local h2 = {}; for _, t in ipairs(kay) do h2[t.v.m] = hd[t.v.m] end; for _, m in pairs(got) do h2[m] = hd[m] end
                    local no = {}; for _, m in ipairs(SR.tasi(h2, L("YAZI", "TEXT", "TEXTO"))) do no[m] = true end
                    local g2, n = {}, 0; for e2, m in pairs(got) do if no[m] then g2[e2] = m; n = n + 1 end end
                    if n > 0 then for e2, m in pairs(g2) do local pp = m.Parent and m:FindFirstChild("PPart"); if pp then kal, kl = gotur(g2, pp.CFrame * e2.cf:Inverse(), B1) break end end end
                end
            elseif #add > 0 then kal, kl = gotur(got, B, B1) end
            if kal > 0 then local l, no = {}, {}; for _, q in ipairs(kl) do l[#l + 1] = q.m; no[q.m] = true end; A.busy = true; sil(l); A.busy = false; for e2, m in pairs(got) do if no[m] then got[e2] = nil end end; eks = eks + kal end
            if #kay > 0 then local k2 = harfTasi(kay, B1); eks = eks + k2; for _, t in ipairs(kay) do if t.kotu then rem[#rem + 1] = t.v.m end end end
            if #rem > 0 then A.busy = true; sil(rem); A.busy = false end
        end
        for e, m in pairs(got) do Y.p[e.k] = {m = m, e = e, c = renk(e, P)} end
        Y.P = P
        ozellik(got)
        if not yeni then boya() end
        K.yazi.birak(Y.el)
        log(string.format("YAZI | %s | ayni kalan %d, kayan %d, +%d -%d blok, eksik %d, toplam %d | %.1f sn", yeni and "bastan" or "guncelleme", math.max(0, kalir - #kay), #kay, #add - eks, #rem, eks, (sayac()), os.clock() - t0))
        if eks > 0 then A.notify(eks .. L(" par\u{00E7}a konamad\u{0131}, tekrar YAP'a bas", " pieces missing, press BUILD again", " piezas faltan, pulsa CREAR")) end
        if yeni and not O.takip then   -- takip kapali: bir kere yerine goturulur, orada kalir
            local p, y = hedef()
            local G = eskiB and ePx and (eskiB * CFrame.new(ePx.cx, ePx.by, 0) * CFrame.new(-P.cx, -P.by, 0)) or p and taban(P, p, y)
            local _, ms = sayac(); local ev; for _, v in pairs(Y.p) do ev = v break end
            if G and ev then SR.go(ms, {name = L("YAZI", "TEXT", "TEXTO"), to = {ev.m, G * ev.e.cf}}) end
        end
        return true
    end
    -- duran yaziyi (takip kapali) oldugu yerde dondur: art arda basislar birikir
    local bek = 0
    local function sabitDon(d)
        bek = bek + d; local n = (Y.dn or 0) + 1; Y.dn = n
        task.delay(0.6, function()
            if n ~= Y.dn then return end
            local a = bek; bek = 0
            if a % 360 == 0 or sayac() == 0 or Y.tk or not Y.P then return end
            if Y.is or A.busy or SR.run then A.notify(L("\u{00D6}nce koyma bitsin ya da DURDUR", "Wait or press STOP", "Espera o DETENER")) return end
            Y.is = true; if draw then draw() end
            local ok, e = pcall(function()
                if not GENV.SPRB_NEED("Surus") then return end
                local P, B = Y.P, simdi(); local M = CFrame.new(P.cx, P.by, 0)
                local _, ms = sayac(); local ev; for _, v in pairs(Y.p) do ev = v break end
                if B and ev then SR.go(ms, {name = L("YAZI", "TEXT", "TEXTO"), to = {ev.m, B * M * CFrame.Angles(0, math.rad(a), 0) * M:Inverse() * ev.e.cf}}) end
            end)
            if not ok then log("YAZI HATASI (dondur): " .. tostring(e)) end
            Y.is = nil; if draw then draw() end
        end)
    end
    local function dondur(d) donEkle(d); kaydet(); if draw then draw() end if not Y.tk then sabitDon(d) end end
    Y.dondur = dondur
    -- ===== YAZI TAKIP: her asama kac sn surdu, nerede cok beklendi, hangi harfin hangi parcasi yanlis =====
    local IZ = {kay = {}}   -- son 10 kayit (metin)
    Y.IZ = IZ
    local iz   -- suren kayit
    local FR = "SPRB_Yazi_rapor.txt"
    local function saat() local ok, s = pcall(os.date, "%H:%M:%S"); return ok and tostring(s) or string.format("%.0f", os.clock()) end
    local function izOlay(s) if iz and #iz.ol < 40 then iz.ol[#iz.ol + 1] = string.format("%.1f sn: %s", os.clock() - iz.t0, s) end end
    local function harfAd(k) if k:match("^L|.*|%a+$") then return L("arka levha", "back plate", "placa") end local a, _, _, q = ayir(k); if not a then return k end local c = a:match("^(.[\128-\191]*)|") or "?"; return "\"" .. c .. "\" " .. L("par\u{00E7}a ", "piece ", "pieza ") .. q end
    -- duran / takip eden yaziyi olc. donus: hata listesi, sayilar
    local function denetle()
        local P = Y.P; if not P then return {}, {} end
        local v0 = {}; for k, v in pairs(Y.p) do local pp = v.m.Parent and v.m:FindFirstChild("PPart"); if pp then v0[#v0 + 1] = {k = k, v = v, pp = pp, cf = pp.CFrame} end end
        local n = {konan = #v0, istenen = #P.it, yok = 0, kayik = 0, boy = 0, renk = 0, carp = 0, enk = 0}
        local l = {}
        for _, e in ipairs(P.it) do local v = Y.p[e.k]; if not (v and v.m.Parent) then n.yok = n.yok + 1; if #l < 12 then l[#l + 1] = harfAd(e.k) .. ": " .. L("YOK", "MISSING", "FALTA") end end end
        if #v0 == 0 then return l, n end
        -- en cok parcanin uydugu taban dogru sayilir
        local B, bn = nil, -1
        for i = 1, math.min(7, #v0) do
            local q = v0[math.floor((i - 0.5) * #v0 / math.min(7, #v0)) + 1]; local b, c = q.cf * q.v.e.cf:Inverse(), 0
            for _, w in ipairs(v0) do if (w.cf.Position - (b * w.v.e.cf).Position).Magnitude < 0.15 then c = c + 1 end end
            if c > bn then B, bn = b, c end
        end
        for _, w in ipairs(v0) do
            local h, e = B * w.v.e.cf, w.v.e
            local d = (w.cf.Position - h.Position).Magnitude
            local don = math.deg(math.acos(math.clamp(w.cf.RightVector:Dot(h.RightVector), -1, 1)))
            n.enk = math.max(n.enk, d)
            local s = {}
            if d > 0.15 then n.kayik = n.kayik + 1; s[#s + 1] = string.format("%.1f stud ", d) .. L("kaym\u{0131}\u{015F}", "off", "movida") elseif don > 3 then n.kayik = n.kayik + 1; s[#s + 1] = string.format("%.0f\u{00B0} ", don) .. L("d\u{00F6}nm\u{00FC}\u{015F}", "turned", "girada") end
            local bf = w.pp.Size - e.s
            if math.max(math.abs(bf.X), math.abs(bf.Y), math.abs(bf.Z)) > 0.06 then n.boy = n.boy + 1; s[#s + 1] = L("boyu yanl\u{0131}\u{015F} ", "wrong size ", "tama\u{00F1}o mal ") .. string.format("(%.1f %.1f %.1f)", w.pp.Size.X, w.pp.Size.Y, w.pp.Size.Z) end
            local c = w.pp.Color; if not e.giz and math.abs(c.R - w.v.c.R) + math.abs(c.G - w.v.c.G) + math.abs(c.B - w.v.c.B) > 0.08 then n.renk = n.renk + 1; s[#s + 1] = L("rengi yanl\u{0131}\u{015F}", "wrong colour", "color mal") end
            if w.pp.CanCollide and not Y.tk then n.carp = n.carp + 1 end
            if #s > 0 and #l < 12 then l[#l + 1] = harfAd(w.k) .. ": " .. table.concat(s, ", ") end
        end
        return l, n
    end
    Y.denetle = denetle
    local function izMetin(z)
        local t = {string.format("== %s | \"%s\" | %s", z.saat, (z.txt:gsub("\n", " / ")), z.son or L("s\u{00FC}r\u{00FC}yor", "running", "en curso"))}
        if #z.as > 0 then
            t[#t + 1] = L("A\u{015F}amalar:", "Steps:", "Pasos:")
            for _, a in ipairs(z.as) do if a.sn >= 0.05 or a.ek then t[#t + 1] = string.format("  %s: %.1f sn%s%s", a.ad, a.sn, a.ek or "", a.sn > a.lim and "   <<< " .. L("\u{00C7}OK BEKLED\u{0130}", "WAITED TOO LONG", "ESPER\u{00D3} MUCHO") or "") end end
        end
        if z.n and z.n.istenen then
            local n = z.n
            t[#t + 1] = string.format(L("Kontrol: %d / %d par\u{00E7}a yerinde, eksik %d, kaym\u{0131}\u{015F} %d, boyu yanl\u{0131}\u{015F} %d, rengi yanl\u{0131}\u{015F} %d", "Check: %d / %d pieces placed, missing %d, moved %d, wrong size %d, wrong colour %d", "Control: %d / %d piezas, faltan %d, movidas %d, tama\u{00F1}o %d, color %d"), n.konan - n.kayik, n.istenen, n.yok, n.kayik, n.boy, n.renk)
            if #z.l == 0 then t[#t + 1] = "  " .. L("Hata yok", "No errors", "Sin errores") else for _, s in ipairs(z.l) do t[#t + 1] = "  - " .. s end end
        end
        if #z.ol > 0 then t[#t + 1] = L("Olaylar:", "Events:", "Eventos:"); for _, s in ipairs(z.ol) do t[#t + 1] = "  " .. s end end
        return table.concat(t, "\n")
    end
    local yz0 = 0
    local function izYaz(z)
        z.m = izMetin(z)
        local n = yz0 + 1; yz0 = n
        task.delay(1, function() if n == yz0 then pcall(function() local t = {}; for i = #IZ.kay, 1, -1 do t[#t + 1] = IZ.kay[i].m or "" end writefile(FR, table.concat(t, "\n\n")) end) end end)
        if Y.rapCiz then pcall(Y.rapCiz) end
    end
    local function izBas()
        iz = {t0 = os.clock(), saat = saat(), txt = O.txt, as = {}, ol = {}, l = {}}
        IZ.kay[#IZ.kay + 1] = iz; while #IZ.kay > 10 do table.remove(IZ.kay, 1) end
        return iz
    end
    local function asama(ad, lim, f)   -- isi olcen sarmalayici. lim: bundan uzunsa cok bekledi (sayi ya da islev)
        return function(...)
            local z, t = iz, os.clock()
            local r = table.pack(pcall(f, ...))
            if z then z.as[#z.as + 1] = {ad = type(ad) == "function" and ad() or ad, sn = os.clock() - t, lim = type(lim) == "function" and lim(...) or lim, ek = not r[1] and "  " .. L("HATA: ", "ERROR: ", "ERROR: ") .. tostring(r[2]) or nil} end
            if not r[1] then error(r[2], 0) end
            return table.unpack(r, 2, r.n)
        end
    end
    arsada = asama(function() return L("Bloklar\u{0131} koyma ve boyutlama", "Placing and sizing blocks", "Poner bloques") end, function(add) return 1.5 + #add * 0.012 end, arsada)
    gotur = asama(function() return L("Yeni harfleri yerine ta\u{015F}\u{0131}ma", "Moving new letters", "Mover letras nuevas") end, 1.5, gotur)
    harfTasi = asama(function() return L("Duran harfleri kayd\u{0131}rma", "Shifting old letters", "Desplazar letras") end, 2, harfTasi)
    sil = asama(function() return L("Eski par\u{00E7}alar\u{0131} silme", "Deleting old pieces", "Borrar piezas") end, function(l) return 1 + #l * 0.01 end, sil)
    ozellik = asama(function() return L("\u{00C7}arp\u{0131}\u{015F}ma ve saydaml\u{0131}k", "Collision and transparency", "Colisi\u{00F3}n") end, 1.5, ozellik)
    dur = asama(function() return L("Takibi durdurma", "Stopping follow", "Parar") end, 2, dur)
    do   -- boya: akan renkte her 3 sn'de cagrilir, kayda yazilmaz
        local f = boya; boya = function() local t = os.clock(); local n = f(); if iz and Y.is and n > 0 then iz.as[#iz.as + 1] = {ad = L("Boyama", "Painting", "Pintar"), sn = os.clock() - t, lim = 1.5, ek = " (" .. n .. ")"} end return n end
    end
    do   -- kurma isi: basla, bitince denetle
        local f = uygula
        uygula = function(P)
            local z = izBas(); izYaz(z)
            local ok, a, b = pcall(f, P)
            if ok and a and Y.uc then z.l, z.n = {}, {}; Y.uc.son = function() z.l, z.n = denetle(); izYaz(z); if #z.l > 0 then log("YAZI TAKIP | ucus sonrasi " .. #z.l .. " sorun: " .. table.concat(z.l, " ; ")) end end else z.l, z.n = denetle() end
            z.son = not ok and L("HATA: ", "ERROR: ", "ERROR: ") .. tostring(a) or not a and L("YAPILAMADI: ", "FAILED: ", "FALL\u{00D3}: ") .. tostring(b) or string.format("%.1f sn", os.clock() - z.t0)
            izYaz(z)
            if #z.l > 0 then log("YAZI TAKIP | " .. #z.l .. " sorun: " .. table.concat(z.l, " ; ")) end
            for _, s in ipairs(z.as) do if s.sn > s.lim then log(string.format("YAZI TAKIP | cok bekledi: %s %.1f sn", s.ad, s.sn)) end end
            if not ok then error(a, 0) end
            return a, b
        end
    end
    do   -- takip: baslama suresi, neden bitti
        local f = takip
        takip = function()
            if Y.tk then return end
            if not iz then izBas() end
            local z, t = iz, os.clock()
            f()
            task.spawn(function()
                while Y.tk and not SR.S do task.wait(0.05) end
                if SR.S then z.as[#z.as + 1] = {ad = L("Takibi ba\u{015F}latma (servo)", "Starting follow (servo)", "Iniciar (servo)"), sn = os.clock() - t, lim = 4}
                else izOlay(L("Takip BA\u{015E}LAMADI", "Follow did NOT start", "NO empez\u{00F3} a seguir")); log("YAZI TAKIP | takip baslamadi") end
                izYaz(z)
            end)
        end
        Y.takip = takip
    end
    -- takip ederken izle: geride kalma, parca kopmasi, dusuk FPS
    task.spawn(function()
        local kare, tk = 0, os.clock()
        table.insert(A.conns, A.RunS.Heartbeat:Connect(function() kare = kare + 1 end))
        local ger, tG, es, tD = nil, 0, nil, 0
        while A.gui.Parent do
            task.wait(0.5)
            local now = os.clock(); local fps = kare / math.max(0.01, now - tk); kare = 0; tk = now
            local S = SR.S
            if iz and Y.tk and S and S.follow and S.yz and not S.uc and not Y.is and Y.P then
                pcall(function()
                    local p = hedef()
                    local ev; for _, v in pairs(Y.p) do if v.m.Parent and v.m:FindFirstChild("PPart") then ev = v break end end
                    if not (p and ev) then return end
                    local g = (ev.m.PPart.CFrame * ev.e.cf:Inverse() * CFrame.new(Y.P.cx, Y.P.by, 0)).Position
                    local d = (g - p).Magnitude
                    if d > 8 then if not ger then ger = {t = now, d = d} else ger.d = math.max(ger.d, d) end
                    elseif ger then if now - ger.t > 1.5 then izOlay(string.format(L("yaz\u{0131} %.1f sn geride kald\u{0131}, en \u{00E7}ok %.0f stud", "text lagged %.1f s, max %.0f studs", "retraso %.1f s, m\u{00E1}x %.0f studs"), now - ger.t, ger.d)); izYaz(iz) end ger = nil end
                    if now - tD > 4 then
                        tD = now
                        local l, n = denetle(); local k = n.yok .. "," .. n.kayik .. "," .. n.boy
                        if es and k ~= es and (n.yok > 0 or n.kayik > 0 or n.boy > 0) then izOlay(string.format(L("takipte bozulma: eksik %d, kaym\u{0131}\u{015F} %d (en \u{00E7}ok %.1f stud), boyu yanl\u{0131}\u{015F} %d", "damaged while following: missing %d, moved %d (max %.1f studs), size %d", "da\u{00F1}o: faltan %d, movidas %d (m\u{00E1}x %.1f), tama\u{00F1}o %d"), n.yok, n.kayik, n.enk, n.boy) .. (l[1] and " | " .. l[1] or "")); izYaz(iz) end
                        es = k; iz.l, iz.n = l, n
                    end
                    if fps < 15 and now - tG > 20 then tG = now; izOlay(string.format("FPS %.0f", fps)); izYaz(iz) end
                end)
            else ger = nil; es = nil; tD = now end
        end
    end)
    Y.rapor = function() local z = IZ.kay[#IZ.kay]; if not z then return L("Hen\u{00FC}z yaz\u{0131} yap\u{0131}lmad\u{0131}", "No text built yet", "A\u{00FA}n no hay texto") end izYaz(z); return z.m end
    Y.raporHepsi = function() local t = {}; for i = #IZ.kay, 1, -1 do t[#t + 1] = izMetin(IZ.kay[i]) end return table.concat(t, "\n\n") end
    -- tek is parcacigi: istekler birikir, sonuncusu yapilir
    local function calis()
        if Y.is then Y.yine = true return end
        Y.is = true; if draw then draw() end
        task.spawn(function()
            repeat
                Y.yine = nil
                local ok, r, w = pcall(function()
                    if not GENV.SPRB_HRK or not GENV.SPRB_NEED("Surus") then return nil, L("Par\u{00E7}a inmedi", "Module not loaded", "M\u{00F3}dulo no cargado") end
                    if A.busy or GENV.SPRB_PREINF then return nil, L("\u{00D6}nce koyma bitsin ya da DURDUR", "Wait or press STOP", "Espera o DETENER") end
                    local P = plan(O.txt)
                    if P.harf == 0 then
                        local n, ms = sayac()
                        if n > 0 then if not dur() then return nil, "?" end A.busy = true; sil(ms); A.busy = false; sayac() end
                        return true
                    end
                    if SR.run and not Y.tk then if not dur() then return nil, L("Durdurulamad\u{0131}", "Could not stop", "No se pudo parar") end end
                    Y.el = K.yazi.el(); GENV.SPRB_HALT = nil
                    local a, b = uygula(P)
                    Y.kilit = nil; A.busy = false
                    if a and O.takip and not Y.tk and not GENV.SPRB_HALT then takip() end
                    return a, b
                end)
                Y.kilit = nil
                if not ok then A.busy = false; log("YAZI HATASI: " .. tostring(r)); w = "?" end
                if not ok or not r then Y.yine = nil; A.notify(L("Yaz\u{0131} yap\u{0131}lamad\u{0131}: ", "Text not built: ", "Texto no creado: ") .. tostring(w)) end
            until not Y.yine
            Y.is = nil; if draw then draw() end
        end)
    end
    Y.yap = calis
    Y.sil = function()
        if Y.is then return end
        Y.is = true; O.canli = false
        task.spawn(function()
            pcall(function()
                if A.busy then A.notify(L("\u{00D6}nce koyma bitsin ya da DURDUR", "Wait or press STOP", "Espera o DETENER")) return end
                if Y.tk and not dur() then return end
                local _, ms = sayac(); for _, m in ipairs(kendi()) do ms[#ms + 1] = m end
                if #ms == 0 then A.notify(L("Silinecek yaz\u{0131} yok", "No text to delete", "No hay texto")) return end
                local h = K.yazi.el()
                A.busy = true; local ok = sil(ms); A.busy = false; sayac(); K.yazi.birak(h)
                log("YAZI | silinen " .. #ms .. " tamam " .. tostring(ok))
                A.notify(ok and L("Yaz\u{0131} silindi", "Text deleted", "Texto borrado") or L("Bir k\u{0131}sm\u{0131} silinemedi", "Some were not deleted", "Algunos no se borraron"))
            end)
            A.busy = false; Y.is = nil; if draw then draw() end
        end)
    end
    local function renkle()   -- renk ayari degisti: duran yazi hemen boyanir
        kaydet(); if draw then draw() end
        if sayac() == 0 or Y.is or A.busy or not Y.P then return end
        local h = K.yazi.el(); pcall(boya); K.yazi.birak(h)
    end
    Y.renkle = renkle
    -- AKAN RENK: 3 sn'de bir tek boya istegi; elinde baska alet varken durur
    task.spawn(function()
        while A.gui.Parent do
            task.wait(3)
            if O.akan and O.gec > 0 and Y.P and not Y.is and not A.busy and not (SR.S and SR.S.fixing) and sayac() > 0 then
                local h = K.yazi.el()
                if not h or h.Name == "PaintingTool" then Y.faz = (Y.faz + 0.07) % 1; pcall(boya); Y.boyaEl = true end
            elseif Y.boyaEl and not O.akan then Y.boyaEl = nil; if not A.busy then K.yazi.birak(nil) end end
        end
    end)
    -- ===== ONIZLEME: sadece ben gorurum =====
    local PV
    local function onKapat() if PV then local p = PV; PV = nil; pcall(function() p.c:Disconnect() end); pcall(function() p.f:Destroy() end) end end
    Y.onKapat = onKapat
    local function onKur()
        onKapat()
        local P = plan(O.txt); if P.harf == 0 then return end
        local f = Instance.new("Folder"); f.Name = "SPRB_YaziOn"; f.Parent = WS:FindFirstChild("SPRB_Ghosts") or WS
        local pr, cf = {}, {}
        for i, e in ipairs(P.it) do if not e.giz then
            local g = Instance.new("Part"); g.Anchored = true; g.CanCollide = false; g.CanQuery = false; g.CanTouch = false; g.CastShadow = false
            pcall(function() g.Material = (not e.lev and O.blok == "Neon") and Enum.Material.Neon or Enum.Material.SmoothPlastic end)
            g.Size = e.s; g.Color = renk(e, P); g.Transparency = e.lev and 0.3 or 0.15; g.Parent = f
            pr[#pr + 1] = g; cf[#cf + 1] = e.cf
        end end
        local function yaz()
            local p, y = hedef(); if not p then return end
            local B, t = taban(P, p, y), {}
            for i, c in ipairs(cf) do t[i] = B * c end
            if not pcall(function() WS:BulkMoveTo(pr, t, Enum.BulkMoveMode.FireCFrameChanged) end) then for i, g in ipairs(pr) do g.CFrame = t[i] end end
        end
        yaz()
        PV = {f = f, c = A.RunS.Heartbeat:Connect(function() local n = os.clock(); if #pr > 1500 and n - (PV and PV.t or 0) < 0.2 then return end if PV then PV.t = n end pcall(yaz) end), n = #pr}
        table.insert(A.conns, PV.c)
    end
    Y.on = function() if PV then onKapat() else onKur() end if draw then draw() end return PV end
    local function tazele() kaydet(); if PV then onKur() end if draw then draw() end end
    -- ===== SEKME =====
    Y.embed = function(par)
        local GRN, BLU, DRK, RED = C(45, 120, 70), C(50, 80, 130), C(45, 48, 60), C(130, 50, 50)
        local sf = Instance.new("ScrollingFrame", par); sf.Size = UDim2.new(1, -8, 1, -8); sf.Position = UDim2.new(0, 4, 0, 4); sf.BackgroundTransparency = 1; sf.BorderSizePixel = 0; sf.CanvasSize = UDim2.new(0, 0, 0, 0); sf.AutomaticCanvasSize = Enum.AutomaticSize.Y; sf.ScrollBarThickness = 4
        local ll = Instance.new("UIListLayout", sf); ll.Padding = UDim.new(0, 4); ll.SortOrder = Enum.SortOrder.LayoutOrder
        local sira = 0
        local function row(h) sira = sira + 1; local r = Instance.new("Frame", sf); r.BackgroundTransparency = 1; r.Size = UDim2.new(1, -8, 0, h or 26); r.LayoutOrder = sira return r end
        local function bt(p, x, w, txt, c, fn)
            local b = Instance.new("TextButton", p); b.Position = UDim2.new(x, 1, 0, 0); b.Size = UDim2.new(w, -3, 1, 0); b.BackgroundColor3 = c; b.BorderSizePixel = 0; b.Font = Enum.Font.GothamBold; b.TextSize = 11; b.TextColor3 = C(255, 255, 255); b.Text = txt; b.TextWrapped = true
            A.corner(b, UDim.new(0, 6)); b.MouseButton1Click:Connect(function() task.spawn(fn) end)
            return b
        end
        local function lab(p, x, w, sz) local t = Instance.new("TextLabel", p); t.Position = UDim2.new(x, 2, 0, 0); t.Size = UDim2.new(w, -4, 1, 0); t.BackgroundTransparency = 1; t.Font = Enum.Font.GothamBold; t.TextSize = sz or 11; t.TextColor3 = C(200, 205, 220); t.TextXAlignment = Enum.TextXAlignment.Left; t.TextWrapped = true; t.Text = "" return t end
        local tb = Instance.new("TextBox", row(50)); tb.Name = "Yazi"; tb.Size = UDim2.new(1, -3, 1, 0); tb.BackgroundColor3 = C(30, 32, 41); tb.BorderSizePixel = 0; tb.TextColor3 = C(255, 255, 255); tb.Font = Enum.Font.GothamBold; tb.TextSize = 15; tb.TextWrapped = true; tb.MultiLine = true; tb.ClearTextOnFocus = false; tb.TextXAlignment = Enum.TextXAlignment.Left; tb.TextYAlignment = Enum.TextYAlignment.Top
        tb.PlaceholderText = L("Yaz\u{0131}n\u{0131} buraya yaz...", "Type your text here...", "Escribe tu texto aqu\u{00ED}..."); tb.Text = O.txt; A.corner(tb, UDim.new(0, 6))
        Y.tb = tb
        local st = lab(row(28), 0, 1)
        local r1 = row(32)
        local bY = bt(r1, 0, 0.4, "", GRN, function() if Y.is then return end if PV then onKapat() end calis() end); bY.TextSize = 13
        local bO = bt(r1, 0.4, 0.34, "", BLU, function() Y.on() end)
        bt(r1, 0.74, 0.26, L("S\u{0130}L", "DELETE", "BORRAR"), RED, function() onKapat(); Y.sil() end)
        local r2 = row(28)
        local bT = bt(r2, 0, 0.5, "", DRK, function()
            if Y.is then return end
            O.takip = not O.takip; kaydet(); draw()
            if sayac() == 0 then return end
            if not O.takip then if Y.tk then dur() end
            elseif not Y.tk then if A.busy then A.notify(L("\u{00D6}nce koyma bitsin ya da DURDUR", "Wait or press STOP", "Espera o DETENER")) return end if not GENV.SPRB_NEED("Surus") then return end if SR.run then dur() end takip() end
        end)
        local bC = bt(r2, 0.5, 0.5, "", DRK, function() O.canli = not O.canli; draw(); if O.canli and O.txt ~= "" then Y.degT = os.clock(); Y.deg = true end end)
        local r3 = row(28); local tB = {}
        for i, t in ipairs(TIP) do tB[i] = bt(r3, (i - 1) / 5, 1 / 5, L(t[2], t[3], t[4]), DRK, function() O.tip = i; tazele() end); tB[i].TextSize = 10 end
        local function ayar(p, x, w, ad, k, adim, a, b, son)
            local t = lab(p, x, w * 0.5)
            bt(p, x + w * 0.5, w * 0.25, "-", BLU, function() O[k] = math.clamp(math.floor((O[k] - adim) * 100 + 0.5) / 100, a, b); son() end)
            bt(p, x + w * 0.75, w * 0.25, "+", BLU, function() O[k] = math.clamp(math.floor((O[k] + adim) * 100 + 0.5) / 100, a, b); son() end)
            return function() t.Text = ad() .. "\n" .. tostring(O[k]) end
        end
        local function kd() kaydet(); draw() end
        local r4 = row(28)
        local a1 = ayar(r4, 0, 0.5, function() return L("Boy", "Size", "Tama\u{00F1}o") end, "boy", 0.5, 1, 12, tazele)
        local a2 = ayar(r4, 0.5, 0.5, function() return L("Kal\u{0131}nl\u{0131}k", "Stroke", "Grosor") end, "kal", 0.05, 0.2, 1.5, tazele)
        local r5 = row(28)
        local a3 = ayar(r5, 0, 0.5, function() return L("Y\u{00FC}kseklik", "Height", "Altura") end, "yuk", 1, -5, 100, kd)
        local bP = bt(r5, 0.5, 0.5, "", DRK, function() O.yer = O.yer % 3 + 1; kd() end)
        local r6 = row(28)
        local bB = bt(r6, 0, 0.5, "", DRK, function() O.bak = 3 - O.bak; kd() end)
        local bL = bt(r6, 0.5, 0.5, "", DRK, function() O.levha = not O.levha; tazele() end)
        local rD = row(28)
        bt(rD, 0, 0.3, "\u{25C4} " .. L("D\u{00D6}ND\u{00DC}R", "TURN", "GIRAR"), BLU, function() dondur(15) end)
        local bZ = bt(rD, 0.3, 0.4, "", DRK, function() dondur(-O.don) end)
        bt(rD, 0.7, 0.3, L("D\u{00D6}ND\u{00DC}R", "TURN", "GIRAR") .. " \u{25BA}", BLU, function() dondur(-15) end)
        local r7 = row(28)
        local function blokGit(d) local M = K.yazi.mat; local i = table.find(M, O.blok) or 1; O.blok = M[(i - 1 + d) % #M + 1]; tazele() end
        bt(r7, 0, 0.12, "<", BLU, function() blokGit(-1) end)
        local tM = lab(r7, 0.12, 0.76); tM.TextXAlignment = Enum.TextXAlignment.Center
        bt(r7, 0.88, 0.12, ">", BLU, function() blokGit(1) end)
        lab(row(14), 0, 1).Text = L("RENK GE\u{00C7}\u{0130}\u{015E}LER\u{0130}", "COLOUR BLENDS", "DEGRADADOS")
        local gB = {}
        for s = 0, 1 do local r = row(30); for j = 1, 4 do
            local i = s * 4 + j; local g = GEC[i]
            local b = bt(r, (j - 1) / 4, 1 / 4, L(g[1], g[2], g[3]), C(255, 255, 255), function() O.gec = i; if PV then onKur() end renkle() end); b.TextSize = 10; b.TextStrokeTransparency = 0.3
            local ug = Instance.new("UIGradient", b); local us = Instance.new("UIStroke", b); us.Thickness = 2; us.Color = C(120, 255, 160); us.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; us.Enabled = false
            gB[i] = {b = b, g = ug, s = us}
        end end
        local function gradCiz()
            for i, e in ipairs(gB) do pcall(function()
                local k = {}; for q = 0, 6 do local t = q / 6; k[#k + 1] = ColorSequenceKeypoint.new(t, gecis(i, t, 0)) end
                e.g.Color = ColorSequence.new(k)
            end) end
        end
        local tR = lab(row(14), 0, 1)
        local rk = {}
        for s = 0, 1 do local r = row(24); for j = 1, 6 do
            local i = s * 6 + j
            local b = bt(r, (j - 1) / 6, 1 / 6, "", PAL[i], function()
                if O.gec == 8 then if Y.ik then O.c2 = i else O.c1 = i end Y.ik = not Y.ik; gradCiz() else O.gec = 0; O.tek = i end
                if PV then onKur() end renkle()
            end)
            b.TextStrokeTransparency = 0.2; rk[i] = b
        end end
        local r8 = row(28)
        local bD = bt(r8, 0, 0.5, "", DRK, function() O.yon = 3 - O.yon; if PV then onKur() end renkle() end)
        local bA = bt(r8, 0.5, 0.5, "", DRK, function() O.akan = not O.akan; if not O.akan then Y.faz = 0 end renkle() end)
        local rR = row(28); local rf
        local bR = bt(rR, 0, 0.6, "", BLU, function() Y.rapAc = not Y.rapAc; Y.rapCiz() end)
        local bRk = bt(rR, 0.6, 0.4, "", DRK, function()
            local ok = pcall(function() setclipboard(Y.raporHepsi()) end)
            A.notify(ok and L("Rapor kopyaland\u{0131}", "Report copied", "Informe copiado") or L("Kopyalanamad\u{0131}, dosyada: ", "Could not copy, see file: ", "No se copi\u{00F3}, archivo: ") .. FR)
        end)
        rf = row(0); rf.AutomaticSize = Enum.AutomaticSize.Y; rf.Visible = false
        local rt = Instance.new("TextLabel", rf); rt.Name = "Rapor"; rt.Size = UDim2.new(1, -3, 0, 0); rt.AutomaticSize = Enum.AutomaticSize.Y; rt.BackgroundColor3 = C(20, 22, 28); rt.BorderSizePixel = 0; rt.Font = Enum.Font.Code; rt.TextSize = 11; rt.TextColor3 = C(210, 215, 225); rt.TextXAlignment = Enum.TextXAlignment.Left; rt.TextYAlignment = Enum.TextYAlignment.Top; rt.TextWrapped = true; rt.Text = ""
        local cz
        Y.rapCiz = function() rf.Visible = Y.rapAc and true or false; if Y.rapAc and not cz then cz = true; pcall(function() local z = IZ.kay[#IZ.kay]; rt.Text = z and izMetin(z) or Y.rapor() end); cz = nil end end
        local nt = lab(row(84), 0, 1, 10); nt.TextColor3 = C(150, 155, 170); nt.TextYAlignment = Enum.TextYAlignment.Top
        local function ac(v) return v and L("A\u{00C7}IK", "ON", "SI") or L("KAPALI", "OFF", "NO") end
        local son, sonP
        draw = function()
            local im = O.txt .. "|" .. O.tip .. "|" .. O.boy .. "|" .. O.kal .. "|" .. tostring(O.levha) .. O.blok .. tostring(O.canli)
            if im ~= son then son = im; sonP = plan(O.txt) end
            local n = sayac()
            local nh = #harfler(O.txt)
            st.Text = Y.is and L("Yap\u{0131}l\u{0131}yor...", "Building...", "Creando...") .. (Y.ilr and " %" .. Y.ilr or "")
                or nh .. L(" harf", " letters", " letras") .. "   " .. L("Gereken blok: ", "Blocks needed: ", "Bloques: ") .. #sonP.it .. "   " .. L("Sende: ", "You have: ", "Tienes: ") .. math.max(0, GENV.SPRB_Avail(O.blok .. "Block"))
                    .. (sonP.yok > 0 and "\n" .. sonP.yok .. L(" harf yaz\u{0131}lam\u{0131}yor: ", " characters not supported: ", " letras no disponibles: ") .. table.concat(sonP.yl, " ") or #sonP.it > 700 and "\n" .. L("\u{00C7}ok blok: kurmak uzun s\u{00FC}rer", "Many blocks: takes longer", "Muchos bloques: tarda m\u{00E1}s") or Y.tk and "\n" .. L("Seni takip ediyor", "Following you", "Te sigue") or n > 0 and "\n" .. L("Yerinde duruyor", "Standing still", "Est\u{00E1} quieto") or "")
            bY.Text = Y.is and "..." or n > 0 and L("G\u{00DC}NCELLE", "UPDATE", "ACTUALIZAR") or L("YAP", "BUILD", "CREAR")
            tb.PlaceholderText = L("Yaz\u{0131}n\u{0131} buraya yaz...", "Type your text here...", "Escribe tu texto aqu\u{00ED}...")
            bO.Text = L("\u{00D6}N\u{0130}ZLEME", "PREVIEW", "VISTA PREVIA"); bO.BackgroundColor3 = PV and GRN or BLU
            bT.Text = L("BEN\u{0130} TAK\u{0130}P ET: ", "FOLLOW ME: ", "S\u{00CD}GUEME: ") .. ac(O.takip); bT.BackgroundColor3 = O.takip and GRN or DRK
            bC.Text = L("CANLI YAZ: ", "LIVE TYPING: ", "EN VIVO: ") .. ac(O.canli); bC.BackgroundColor3 = O.canli and GRN or DRK
            for i, b in ipairs(tB) do b.BackgroundColor3 = i == O.tip and GRN or DRK end
            a1(); a2(); a3()
            bP.Text = O.yer == 1 and L("Yer: kafam\u{0131}n \u{00FC}st\u{00FC}", "Place: above head", "Lugar: sobre m\u{00ED}") or O.yer == 2 and L("Yer: \u{00F6}n\u{00FC}m", "Place: in front", "Lugar: delante") or L("Yer: arkam", "Place: behind", "Lugar: detr\u{00E1}s")
            bB.Text = O.bak == 1 and L("Bakt\u{0131}\u{011F}\u{0131} yer: kameram", "Faces: my camera", "Mira: mi c\u{00E1}mara") or L("Bakt\u{0131}\u{011F}\u{0131} yer: karakter y\u{00F6}n\u{00FC}", "Faces: character way", "Mira: como mi personaje")
            bL.Text = L("Arka levha: ", "Back plate: ", "Placa: ") .. ac(O.levha); bL.BackgroundColor3 = O.levha and GRN or DRK
            bZ.Text = math.floor(O.don + 0.5) .. "\u{00B0}" .. (O.don ~= 0 and L("  (s\u{0131}f\u{0131}rla)", "  (reset)", "  (cero)") or "")
            tM.Text = L("Blok: ", "Block: ", "Bloque: ") .. GENV.SPRB_MN(O.blok)
            for i, e in ipairs(gB) do e.s.Enabled = i == O.gec end
            tR.Text = O.gec == 8 and (Y.ik and L("KEND\u{0130} GE\u{00C7}\u{0130}\u{015E}\u{0130}N: 2. rengi se\u{00E7}", "YOUR BLEND: pick colour 2", "TU DEGRADADO: color 2") or L("KEND\u{0130} GE\u{00C7}\u{0130}\u{015E}\u{0130}N: 1. rengi se\u{00E7}", "YOUR BLEND: pick colour 1", "TU DEGRADADO: color 1")) or L("TEK RENK", "ONE COLOUR", "UN COLOR")
            for i, b in ipairs(rk) do b.Text = O.gec == 0 and i == O.tek and "\u{2713}" or O.gec == 8 and (i == O.c1 and "1" or i == O.c2 and "2") or "" end
            bD.Text = O.yon == 1 and L("Ge\u{00E7}i\u{015F}: soldan sa\u{011F}a", "Blend: left to right", "Degradado: izq. a der.") or L("Ge\u{00E7}i\u{015F}: yukar\u{0131}dan a\u{015F}a\u{011F}\u{0131}", "Blend: top to bottom", "Degradado: arriba abajo")
            bA.Text = L("Akan renk: ", "Flowing colour: ", "Color fluye: ") .. ac(O.akan); bA.BackgroundColor3 = O.akan and GRN or DRK
            bR.Text = (Y.rapAc and "\u{25BC} " or "\u{25BA} ") .. L("HATA RAPORU", "ERROR REPORT", "INFORME DE ERRORES") .. (IZ.kay[1] and IZ.kay[#IZ.kay].l and #IZ.kay[#IZ.kay].l > 0 and " (" .. #IZ.kay[#IZ.kay].l .. ")" or "")
            bR.BackgroundColor3 = IZ.kay[1] and #IZ.kay[#IZ.kay].l > 0 and RED or BLU
            bRk.Text = L("KOPYALA", "COPY", "COPIAR")
            if Y.rapAc then Y.rapCiz() end
            nt.Text = L("Yaz\u{0131}, boy, yaz\u{0131} tipi ve blok de\u{011F}i\u{015F}ince YAP'a (G\u{00DC}NCELLE) bas. Renk, yer ve y\u{00FC}kseklik hemen de\u{011F}i\u{015F}ir. Akan renk 3 saniyede bir boyar, boya aleti elinde kal\u{0131}r. Takip ederken Q / E bas\u{0131}l\u{0131} tut: yaz\u{0131} sola / sa\u{011F}a d\u{00F6}ner.", "After changing text, size, font or block press BUILD (UPDATE). Colour, place and height change at once. Flowing colour paints every 3 seconds and keeps the paint tool in your hand. While it follows you hold Q / E to turn it left / right.", "Tras cambiar texto, tama\u{00F1}o, fuente o bloque pulsa CREAR (ACTUALIZAR). Color, lugar y altura cambian al instante. El color que fluye pinta cada 3 segundos con la herramienta en la mano. Mientras te sigue, mant\u{00E9}n Q / E para girarlo.")
        end
        Y.draw = draw
        tb:GetPropertyChangedSignal("Text"):Connect(function()
            local l = harfler(tb.Text)
            if tb.Text == O.txt then return end
            O.txt = tb.Text; kaydet(); draw()
            Y.degT = os.clock(); Y.deg = true
        end)
        task.spawn(function()   -- yazmayi birakinca: canli yaz / onizleme tazele. Ayrica durum yazisi
            local t = 0
            while sf.Parent do
                task.wait(0.1); t = t + 0.1
                if Y.deg and os.clock() - Y.degT > 0.8 then
                    Y.deg = nil
                    if PV then onKur() end
                    if O.canli and (O.txt:find("%S") or sayac() > 0) then calis() end
                end
                if t > 0.7 then t = 0; if par.Visible then pcall(draw) end end
            end
        end)
        gradCiz(); draw()
    end
    GENV.SPRB_YAZI = Y
end
return true
-- SON Yazi
