-- SPRB_Yazi surum=1 api=1
-- Placer bunu kendisi indirir ve calistirir; tek basina calismaz. YAZI sekmesi: blokla yazi, BENI TAKIP ET
local A = ...
if type(A) ~= "table" or A.api ~= 1 then pcall(function() game:GetService("StarterGui"):SetCore("SendNotification", {Title = "SPRB", Text = "Once SPRB_Placer_v7b.lua acilmali", Duration = 8}) end) return end
local GENV, LP, WS, log = A.GENV, A.LP, A.WS, A.log
local K, SR, L, HS = GENV.SPRB_PKT, GENV.SPRB_SUR, GENV.SPRB_L, game:GetService("HttpService")
if not (K and K.yazi) then log("YAZI | placer eski, guncelle") return end
do
    -- ===== YAZI TIPLERI: buyuk harf boyu 21 birim, taban 0. ince/el: Hershey (kamu mali), cift: incenin dis cizgisi, piksel: Mr.Luk =====
local AL = "#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]^_`abcdefghijklmnopqrstuvwxyz{|}~"
local FN = {
    ince = {["!"]="7=j=M =A", ["\""]="C;j;[ KjK[", ["#"]="MIr;1 UrG1 ;WWW 9KUK", ["$"]="KCrC7 KrK7 UdQhKjCj=h9d9`=YQQUKUEQAK?C?=A9E", ["%"]="S^j9? CjGfGbE^A[=[9`;hCjMfSf^j UMQKOGOCS?[A^E^IYMUM", ["&"]="WbWbY^[QEI?A?=A9G;OKYO`MhIjEhCdEYWA`?bC", ["'"]="7=f;h=j?h?d;^", ["("]="?IrAh=`;U=CA;I1", [")"]="?9rAhE`GUECA;91", ["*"]="CC^CE 9WMK MW9K", ["+"]="WMdM? ;Q`Q", [","]="3=G;E9G;I=G=C9?", ["-"]="W;Q`Q", ["."]="3;G", ["/"]="O[r71", ["0"]="KEj?h;b9Q;G?AI?OASGUWSbOhEj", ["1"]="K?bIjI?", ["2"]="K;`?hCjKjQfS^MS9?U?", ["3"]="K=jSjGYMYQWSUUKSEOAI?=A9G", ["4"]="KMj9MWM MjM?", ["5"]="KQj=j;WC[OYSUUOSEOAC?=A9G", ["6"]="KSdQhKjAh=b;W;M=EAAG?OASEUKSSOWIYAW=S;M", ["7"]="KUjA? 9jUj", ["8"]="KCj=h;d=[OUUMUGSCK?C?=A9G9M?UMYQ[S`QhKjCj", ["9"]="KS[QUMQGO?Q;U9[;d?hGjMhQdS[SQQGMAC?=A;E", [":"]="3;U ;G", [";"]="3;U =G;E9G;I=G=C9?", ["<"]="S[d;Q[?", ["="]="W;W`W ;K`K", [">"]="S;d[Q;?", ["?"]="G9`;fAjIjOfQ^MWESEM EA", ["@"]="YWYU^Q`K`E[CUCOEKIIOISKUO K`G[EUEOII W`UK^IbMdSb^[fQjKjAf;^9Q=GEAQ?^E Y`WOWKYI", ["A"]="GEj5? EjU? ;MOM", ["B"]="M;j;? ;jMjUfW^SWMU ;UMUSSWMWGSAM?;?", ["C"]="MW`QhMjEj=d9Y9O=EAAE?M?QAWI", ["D"]="M;j;? ;jIjOhSdWYWOSEOAI?;?", ["E"]="I;j;? ;jUj ;UKU ;?U?", ["F"]="G;j;? ;jUj ;UKU", ["G"]="MW`QhMjEj=d9Y9O;I=EE?M?QAWIWO MOWO", ["H"]="O;j;? WjW? ;UWU", ["I"]="3;j;?", ["J"]="CKjKIICC?;A9C7M", ["K"]="M;j;? Wj;M EWW?", ["L"]="E;j;? ;?S?", ["M"]="S;j;? ;jK? [jK? [j[?", ["N"]="O;j;? ;jW? WjW?", ["O"]="OEjAh;`9Y9O=EAAE?M?QAWIYOYYUdQhMjEj", ["P"]="M;j;? ;jMjShWbW[SUMS;S", ["Q"]="OEjAh;`9Y9O=EAAE?M?QAWIYOYYUdQhMjEj KGW;", ["R"]="M;j;? ;jMjShWbW^SWMU;U IUW?", ["S"]="KUdQhKjCj=h9d9`=YQQUKUEQAK?C?=A9E", ["T"]="CCjC? 5jQj", ["U"]="O;j;K=EAAG?QAUEWKWj", ["V"]="G5jE? UjE?", ["W"]="S7jA? KjA? KjU? `jU?", ["X"]="K9jU? Uj9?", ["Y"]="G5jEUE? UjEU", ["Z"]="KUj9? 9jUj 9?U?", ["["]="?;r;1 =r=1 ;rIr ;1I1", ["\\"]="?3jO9", ["]"]="?ErE1 GrG1 9rGr 91G1", ["^"]="CCn3Q CnSQ", ["_"]="G31W1", ["`"]="3=`9[9W;U=W;Y9W", ["a"]="IQ[Q? QUI[C[;U9O;EC?I?QE", ["b"]="I;j;? ;UC[I[QUSOQEI?C?;E", ["c"]="GQUI[C[;U9O;EC?I?QE", ["d"]="IQjQ? QUI[C[;U9O;EC?I?QE", ["e"]="G9OQOOWI[C[;U9O;EC?I?QE", ["f"]=";Gj?h=b=? 7[E[", ["g"]="IQ[Q;O5I1C1?3 QUI[C[;U9O;EC?I?QE", ["h"]="I;j;? ;SE[K[OYQSQ?", ["i"]="3;j ;[;?", ["j"]="7?j ?[?9=351", ["k"]="E;j;? O[;G COQ?", ["l"]="3;j;?", ["m"]="`;[;? ;SE[K[OYQSQ? QS[[b[fYhSh?", ["n"]="I;[;? ;SE[K[OYQSQ?", ["o"]="IC[;U9K;E?AC?I?QESOQUMYI[C[", ["p"]="I;[;1 ;UC[I[QUSOQEI?C?;E", ["q"]="IQ[Q1 QUI[C[;U9O;EC?I?QE", ["r"]="=;[;? ;O=UAYE[K[", ["s"]="EOUMYG[;Y9U;QMKOEMAG?;A9E", ["t"]=";=j=G?AG? 7[E[", ["u"]="I;[;G=AA?G?QG Q[Q?", ["v"]="C7[C? O[C?", ["w"]="O9[A? I[A? I[Q? Y[Q?", ["x"]="E9[O? O[9?", ["y"]="C7[C? O[?7;351", ["z"]="EO[9? 9[O[ 9?O?", ["{"]="?ErAp=j=fC[CW?S Ap?hE^EYCU;QCMEIEE?;A3 ?OCKCG===9?5E1", ["|"]="3;r;1", ["}"]="?=rApEjEf?[?WCS ApCh=^=Y?UGQ?M=I=EC;A3 CO?K?GE=E9C5=1", ["~"]="S9K;U?WCWSM[O^S 9O;SCUOMWK[M^W", ["ı"]="3;[;?", ["İ"]="3;j;? ;p", ["ş"]="EOUMYG[;Y9U;QMKOEMAG?;A9E D?E;H8E5@5", ["Ş"]="KUdQhKjCj=h9d9`=YQQUKUEQAK?C?=A9E G?H;K8H5C5", ["ç"]="GQUI[C[;U9O;EC?I?QE E?F;I8F5A5", ["Ç"]="MW`QhMjEj=d9Y9O=EAAE?M?QAWI H?I;L8I5D5", ["ğ"]="IQ[Q;O5I1C1?3 QUI[C[;U9O;EC?I?QE =fAbIbMf", ["Ğ"]="MW`QhMjEj=d9Y9O;I=EE?M?QAWIWO MOWO @tDpLpPt", ["ö"]="IC[;U9K;E?AC?I?QESOQUMYI[C[ @b Lb", ["Ö"]="OEjAh;`9Y9O=EAAE?M?QAWIYOYYUdQhMjEj Cp Op", ["ü"]="I;[;G=AA?G?QG Q[Q? @b Lb", ["Ü"]="O;j;K=EAAG?QAUEWKWj Cp Op", ["á"]="IQ[Q? QUI[C[;U9O;EC?I?QE BbIg", ["é"]="G9OQOOWI[C[;U9O;EC?I?QE BbIg", ["ó"]="IC[;U9K;E?AC?I?QESOQUMYI[C[ CbJg", ["ú"]="I;[;G=AA?G?QG Q[Q? CbJg", ["ñ"]="I;[;? ;SE[K[OYQSQ? >bBfJbNf", ["Á"]="GEj5? EjU? ;MOM BoIu", ["É"]="I;j;? ;jUj ;UKU ;?U? EoLu", ["Í"]="3;j;? 8o?u", ["Ó"]="OEjAh;`9Y9O=EAAE?M?QAWIYOYYUdQhMjEj FoMu", ["Ú"]="O;j;K=EAAG?QAUEWKWj FoMu", ["Ñ"]="O;j;? ;jW? WjW? ApEtMpQt", ["â"]="IQ[Q? QUI[C[;U9O;EC?I?QE =fAbIbMf", ["í"]="3;[;? 9a?f", ["¿"]="GQAO;I7A7;;9C=IEMES E`", ["¡"]="7=7=S =`"},
    cift = {["!"]="<CmCJ<J<mCm ?A", ["\""]="HAX:X:mAmAX QXJXJmQmQX", ["#"]="R[HRHL-F/KHFH@-:/?H8H8NANBT:T:ZCZIvOtJZOZUv[tVZ^Z^TTTSN[N[H GNMNNTHTGN", ["$"]="PI4B4B=>>7E;JBCBT=V8_8e>kBlBuIuImJmJuQuQlUk]dW_QfQVVT[L[DU>Q=Q4J4J<I<I4 Bf?c?aB[Bf IYJXJgIgIY IBJBJQIRIB TFTJQOQCTF", ["%"]="X^PdJdDa>T;NBNHQMWP^P VIUDVC[D]HZJVI 7?UcMdMaJ[DX>X8_;kDmEoGmPiUi^m`obnejehbg<:7? ?aA_E`FeDf@e?a", ["&"]="]EWBdEjKnRjU_NVTM_`h[hTaTaVXH[DaCcGiDd;X>UBL<C<=?8F;QEW IR@M?HBCDBJBQGIR J[NaMfKfIdJ[", ["'"]="<9h?oEiEc>Y9]=d9h", ["("]="DFfB_AUCDF=P1K-A9<B:U<aAjKvPrFf", [")"]="DFjJaMUKBF9<-71A=DDFUD_Af7r<vFj", ["*"]="HIBBBBK:G7L?Q7V:[BWBaIaIWP[TVLQTLPGIKIB", ["+"]="]S<L<LN:N:TLTLgSgSTfTfNSNS<", [","]="8;C7G=NDGCFCB;:7?;C", ["-"]="]:TfTfN:N:T", ["."]="8=G", ["/"]="Tcs;-50]vcs", ["0"]="PGmSkXc[WXFS>L<?>:F8Q:c?kGm HgCe@a?Q@HCDKBODRHTWRaOeHg", ["1"]="PMoOnO<H<HcA^=bMo", ["2"]="P?jEmNmVhY]RQCB[B[<7<6>MUR_QdLgFgDf?[9_?j", ["3"]="PP]UZXW[KXCS>L<>>7H<KADKBPDSGTKRTOVEVDXOg<g<mZmZkP]", ["4"]="PS<L<LJ7J6LLkLmNmOnSmSlTkSiSP^P^JSJS< L`BPLPL`", ["5"]="PBgA]E_S]XW[OXCS>E<=>7H<KADFBPDRGTOSSPVFX;R:S=mWmWgBg", ["6"]="P9K:W<cAkNmVkZcT`QeMgEeBaAYL]SZXU[KXCS>I<B>=C;K9K AMBGEDJBPDSGTKSQPTKVETBQAM", ["7"]="P]lE;?=Vn]l ;jWj", ["8"]="P?X=Y:d=kEmNmVjY`VYTW[N[FXAN<E<=>8F8N?X JTCR?L?HADFBMBSETHTLORJT J[Q^R`QfMgFgBeAdB^J[", ["9"]="PROJL@N;S8[;f@kJmQkVfX^Y^YQVFQ>E<=>9F?IBDFBMDPHRO R[QbNeIgCe@b?[@WCTIRNTQWR[", [":"]="8=U =G", [";"]="8;C7G=NDGCFCB;:7?;C =U", ["<"]="XDQc@`;8P8R`hccDQ", ["="]="]fNfH:H:NfN fZfT:T:ZfZ", [">"]="XdRdP<;9@WQ9c<hdR", ["?"]="L;hBmLmThW]RUKQKJDJDUMYP_OdJgDg@d=[7^;h GA", ["@"]="_T<F>=E8Q:_AiMmTm`ig_jSgKcGeDT< _MbOcSa]`_^O^M_M VHRFLFKEIGEIBNBVE^MeOcTcVbWd[cSgNgEc@]?QBIIDSBZFVH VYS]O]LYKTKPMLSMUQVY", ["A"]="LKj]=V;PJ?J9;3=DjClElFnGmInJlLlKj MPGaAPMP", ["B"]="R^N^FW>P<:<:mPmZh^]XU^N OBSDVHVLSPORARABOB OXSZV_UdOgAgAXOX", ["C"]="RQeOgHgBb?X?PBGHBOBQDYM_JV>P<G<B>=C8N8Z=fFmPmVk__Y[Qe", ["D"]="RL<:<:mLmSkXf^Z^NXCS>L< ABKBPDSGVPVXSbPeKgAgAB", ["E"]="NA<:<:mAmAXQXQRARA< =jWj =?W?", ["F"]="LA<:<:mAmAXQXQRARA< =jWj", ["G"]="R^R^HV>P<F<=C:H8N8Z=fFmPmVk__Y[QeOgHgBb?X?P@JBGHBOBQDVJVLLLLR^R", ["H"]="TA<:<:mAmAXVXVm^m^<V<VRARA<", ["I"]="8AmA<:<:mAm", ["J"]="HQHNAF<<>8A6P<Q?DEBIEJJJmQmQH", ["K"]="R_>Y;GRALA<:<:L9M:N:mAmAUYo_jLW_>", ["L"]="JAmA<:<:mAm =?U?", ["M"]="X:<:i9l:m?nAmAkMHZkZm]nbmclbib<Z<ZXQ?R=P=O;M<L;K=I=J?AXA<:<", ["N"]="T_>^=^<Y;X<V<V>A_A<:<:i9k:l:m>n?mAmAkVJVm^m^@_>", ["O"]="TGmPmUkZf`Z`N]GV>P<G<B>=C8N8Z;bAkGm HgFe@^?X?PBGEDHBOBQDWKXPXXUbReOgHg", ["P"]="RA<:<:mPmWk^c^ZWRPPAPA< AVOVSXV]VaSeOgAgAV", ["Q"]="T_;Y6S=P<G<B>=C8N8Z;bAkGmPmUkZf`Z`N]GXA_; NBIGMLSFWKXPXXUbOgHgFe@^?X?PBGHBNB", ["R"]="R_>X;JRARA<:<:mPmWk^c^]WTQR_> LYMXOXSZV_VaSeOgAgAXJXLY", ["S"]="PReMgFgAe?c?aB]VT[L[DU>N<E<>>7E;JADFBMBRDTFTJQN=V8_8e>kEmNmUk]dW_Re", ["T"]="HImI<B<BmIm 7jSj", ["U"]="TALBGEDJBRDUGVLVm^m^JZCU>I<B>=C:J:mAmAL", ["V"]="LL=J=I;G<F;E=C=D?3l9nGHVn]lK?L=", ["W"]="XG=F;A;@=@?6l<nCMJjJlKnPnQlQjWM`nfl[?[=Z;U;T=T?M[G?G=", ["X"]="P]>W;IN<;7>FT7k<nIZWn]kMT]>", ["Y"]="LKTK<D<DS3j8nGZWn]jKT", ["Z"]="P]k<;7>Wn]k ;jWj ;?W?", ["["]="DC.:.:uCuC. =rKr =1K1", ["\\"]="D7nV8P51k7n", ["]"]="DM.D.DuMuM. ;rIr ;1I1", ["^"]="H7M1PBnAoDrGrJoInZPTMEh7M", ["_"]="L51Y1", ["`"]="88X8]?eD`@[DW=P7W8X", ["a"]="NXDWCW<P<P?L<D<;C8O;WD_L_P[P_W_WWXVWTWFXD FX@S?O@GFBJBPGPSJXFX", ["b"]="NL_VWYOVCL<D<A?A<:<:C9D:F:T9V:W:mAmA[D_L_ FBJBQGROQSJXFXASAGFB", ["c"]="LJXFX@S?O@GFBJBTIXDL<D<;C8O;WD_L_XVTQJX", ["d"]="NXDWCW<P<P?L<D<;C8O;WD_L_P[PmWmWWXVWTWFXD FX@S?O@GFBJBPGPSJXFX", ["e"]="L;C8R9R;WD_L_TYWL?L@GFBJBTIXDL<D<;C @ROROUJXFX@R", ["f"]="@DeC_K_KXCXC<<<<X6X6_<_<c?kLnMhDe", ["g"]="NT3L.E.=2@7F4J4O7P<P?L<D<;C8O;WD_L_P[P_W_WWXVWTWFXDWCW:T3 PSJXFX@S?O@GFBJBPGPS", ["h"]="NN_T[WTW<P<PROWMXIXAQA<:<:R9S:U:mAmAZF_N_", ["i"]="8A_A<:<:_A_ =j", ["j"]="<E8B05-43=6>:>_E_E8 Aj", ["k"]="JX?S:EJAFA<:<:F9G:H:mAmAOQaV[JOX?", ["l"]="8AmA<:<:mAm", ["m"]="eA<:<:R9S:U:_A_AZF_N_T[UX]_e_k[nTn<g<gRfWdX`XWQW<P<PROSPTOWIXAQA<", ["n"]="NA<:<:R9S:U:_A_AZF_N_T[WTW<P<PROWMXIXAQA<", ["o"]="ND_L_Q]VWYOVCL<E<@>;C8K;WD_ FX@S?K@GCDFBJBQGROQSNVKXFX", ["p"]="NA.:.:C9D:F:T9V:W:_A_A[D_L_VWYOVCL<D<A?A. AGFBJBQGROQSJXFXASAG", ["q"]="NW.P.P?L<D<;C8O;WD_L_P[P_W_WWXVWTWFXDWCW. PSJXFX@S?O@GFBJBPGPS", ["r"]="BA<:<:M9M:P:_A_A[G_Q_QXHXBSANA<", ["s"]="JMVIX@V?U@TRNUER>J<;>7F=I@DIBMDNEMH;N8U;]J_R]VTPQMV", ["t"]="@DDMAL;?><F<X6X6_<_<mCmC_K_KXCXCHDD", ["u"]="NBCHBPIP_W_WHXGWEW<P<P@K<C<=?:F:_A_AHBC", ["v"]="HJ=H=G;E<D;C=A=B?5^;`EGP`V^I?J=", ["w"]="TG=F;A;?=@?7^>`CKH[G^I`N`O^O[SKY``^W?W=V;Q;O=P?KOG?G=", ["x"]="JV>Q;FH<;7>BM7]<`FRQ`V]JMV>", ["y"]="H?05-33<6?9B@5^;`EHP`V^I?J=G<D5?0", ["z"]="J<;7>KX8X8_P_Q`U_U^V]UXSX<; ;?Q?", ["{"]="DF6L2H-D0A/<8<>BHBJ@L8P8R@VBXBZ<e<kAtCsIvLqFnEiK_KXHSEQHOKJKDE:F6", ["|"]="8AuA.:.:uAu", ["}"]="DEHK>K8F/C0?-;2A6B:<D<J?OBQ?S<X<_BiAn;q>vDsFtKkKeEZEXGVOROPGLEJEH", ["~"]="XAZFZVP[R^[dZcUeTaKZHPJER@P>G8H9M7N;WAZ", ["ı"]="8A_A<:<:_A_", ["İ"]="8AmA<:<:mAm =p", ["ş"]="JMVIX@V?U@TRNUER>J<;>7F=I@DIBMDNEMH;N8U;]J_R]VTPQMV F?G;J8H5B5", ["Ş"]="PReMgFgAe?c?aB]VT[L[DU>N<E<>>7E;JADFBMBRDTFTJQN=V8_8e>kEmNmUk]dW_Re I?J;M8K5E5", ["ç"]="LJXFX@S?O@GFBJBTIXDL<D<;C8O;WD_L_XVTQJX G?H;K8I5C5", ["Ç"]="RQeOgHgBb?X?PBGHBOBQDYM_JV>P<G<B>=C8N8Z=fFmPmVk__Y[Qe J?K;N8L5F5", ["ğ"]="NT3L.E.=2@7F4J4O7P<P?L<D<;C8O;WD_L_P[P_W_WWXVWTWFXDWCW:T3 PSJXFX@S?O@GFBJBPGPS ?fDbKbOf", ["Ğ"]="R^R^HV>P<F<=C:H8N8Z=fFmPmVk__Y[QeOgHgBb?X?P@JBGHBOBQDVJVLLLLR^R BtGpNpRt", ["ö"]="ND_L_Q]VWYOVCL<E<@>;C8K;WD_ FX@S?K@GCDFBJBQGROQSNVKXFX Bb Nb", ["Ö"]="TGmPmUkZf`Z`N]GV>P<G<B>=C8N8Z;bAkGm HgFe@^?X?PBGEDHBOBQDWKXPXXUbReOgHg Ep Qp", ["ü"]="NBCHBPIP_W_WHXGWEW<P<P@K<C<=?:F:_A_AHBC Bb Nb", ["Ü"]="TALBGEDJBRDUGVLVm^m^JZCU>I<B>=C:J:mAmAL Ep Qp", ["á"]="NXDWCW<P<P?L<D<;C8O;WD_L_P[P_W_WWXVWTWFXD FX@S?O@GFBJBPGPSJXFX DbKg", ["é"]="L;C8R9R;WD_L_TYWL?L@GFBJBTIXDL<D<;C @ROROUJXFX@R DbKg", ["ó"]="ND_L_Q]VWYOVCL<E<@>;C8K;WD_ FX@S?K@GCDFBJBQGROQSNVKXFX EbLg", ["ú"]="NBCHBPIP_W_WHXGWEW<P<P@K<C<=?:F:_A_AHBC EbLg", ["ñ"]="NA<:<:R9S:U:_A_AZF_N_T[WTW<P<PROWMXIXAQA< @bEfLbPf", ["Á"]="LKj]=V;PJ?J9;3=DjClElFnGmInJlLlKj MPGaAPMP DoKu", ["É"]="NA<:<:mAmAXQXQRARA< =jWj =?W? GoNu", ["Í"]="8AmA<:<:mAm :oAu", ["Ó"]="TGmPmUkZf`Z`N]GV>P<G<B>=C8N8Z;bAkGm HgFe@^?X?PBGEDHBOBQDWKXPXXUbReOgHg HoOu", ["Ú"]="TALBGEDJBRDUGVLVm^m^JZCU>I<B>=C:J:mAmAL HoOu", ["Ñ"]="T_>^=^<Y;X<V<V>A_A<:<:i9k:l:m>n?mAmAkVJVm^m^@_> CpHtOpSt", ["â"]="NXDWCW<P<P?L<D<;C8O;WD_L_P[P_W_WWXVWTWFXD FX@S?O@GFBJBPGPSJXFX ?fDbKbOf", ["í"]="8A_A<:<:_A_ ;aAf", ["¿"]="LT9L4B4;98D=KDODVKVKKBG?B@=D:J:O=QEWCT9 G`", ["¡"]="<<4<VCVC4<4 ?`"},
    el = {["!"]="9CjAh=O Ch=O CjEh=O 9A", ["\""]="GAj=[ Cj=[ SjO[ UjO[", ["#"]="MIr;1 UrG1 ;WWW 9KUK", ["$"]="MKr;7 UrE7 WbU`W^Y`WfOjGjAh=d?[SM =`QQSGOAI?;A7G9K;I9G", ["%"]="S^j9? CjGfGbE^A[=[9`;hCjMfSf^j UMQKOGOCS?[A^E^IYMUM", ["&"]="WbY`WbUdWb[[YMEE?9A7I;OMWQ[SdQhMjIhGdKKOEW?[?^E ??;A9I=OIU G^KMOGWA[A^C", ["'"]="9CfAhCjEf?^", ["("]="AQrCf;W9E?1 Il?[;K;A?1", [")"]="AErK^IKA=31 ErIbIWEG;7", ["*"]="EGjGQ =dQW Qd=W", ["+"]="WMdM? ;Q`Q", [","]="99?7A9C;?57", ["-"]="W;Q`Q", ["."]="7=A", ["/"]="Odr/1", ["0"]="MKjEhAd=^9O;CA?KAOESKWYUfOjKj KjGh?^;O=CA? E?IAQKUYSfOj", ["1"]="MKbA? OjC? Oj?^ Md?^", ["2"]="MAbC`A^?`ChOjUhW`QW=K5? OjShU`OWCO 7C9E=EGAMAQCSG =EG?M?QASG", ["3"]="MAbC`A^?`AfIjUhWdU[IU OjShUdU`OW EUIUQQSMQCI?A?;A7G9K;I9G IUMSQMOCI?", ["4"]="MShG? UjI? Uj7KWK", ["5"]="MEj;U EjYj EhYj ;UCYOWSQSKQEMAG?;A7G9K;I9G IYOUQKOEG?", ["6"]="MUdSbU`WdUhQjEh=^9O9G=AA?MASISOOUEWAU;M KjGh?^;O;E=A G?KAQIQQOU", ["7"]="M?j;^ YjWdEKA? S^GQAG?? =dCjGjQd ?fGhUdYj", ["8"]="MIjCh?bAWEUSWW^UhIj IjEhAbA[EU KUQWU^UdShOj EU=S7K9A??G?QCSMQQKU EU?S9K9E;A?? G?MAQGQOOS", ["9"]="MU[SWKQAS=Y=`ChIjShWbWYSKKA??;A9E;I=G;E AS?W?`AdIj ShUdUYQKMEE?", [":"]="9?Y 9A", [";"]="9?Y 9?7A9C;?57", ["<"]="S[d;Q[?", ["="]="W;W`W ;K`K", [">"]="S;d[Q;?", ["?"]="MAbC`A^?`AfIjWhYdW[ESEOGMKM QjUhW`U[OW CA", ["@"]="YWYU^K`E[CUCOEKIIOISKUO K`G[EUEOII W`UK^IbMdSb^[fQjKjAf;^9Q=GEAQ?^E Y`WOWKYI", ["A"]="K3?7ACOQjQ?KKAS=S;Q;M=IGAM?W?", ["B"]="QMfOdO^IKAA=?9A=WGfQj[h^d[[OU MUWQYGWCQ?K?GAEE", ["C"]="KK^MYU[W`UhKjEhAd;Y9I;CA?KAQI", ["D"]="QMjIhGdCO?E7?3?1A1E3G7G?AE?QAUEYM[`WhMjIfK[SQ^K", ["E"]="KObQ^U^W`UhOjAh?^CWIU=S9M9G=AI?OAUI", ["F"]="KG^?`=d?hEjYh^j ShGECA;?7A5I7K?I EUWU", ["G"]="Q3??IESIbIhEjAdCYGWOWUYY`WIQAC?=A9E7M", ["H"]="SA[=^;b=hAjGhI`?C;?7?5A5E AQSW^^dfbj[fW^QGQAU?YA`I", ["I"]="EOIGSC^CdGjKjOdMSGECA??7A5I7K?I", ["J"]="AG9?I=U=b?hGjKbK[=-;)7'5)73;9ME", ["K"]="SA[=^;b=hAjGhI`?C;?7?5A5E dddh`j[hOYGW KWMSMEQ?WA^I", ["L"]="I;QGSQ[S`QjMjIdEOAE9?5?3A3E5G9GI?SAWE", ["M"]="f=[9^7b9h?jChEd=? AMKfQjWhY`Q? UM`fhjlhndhAj?pAvI", ["N"]="S=[9^7b9h?jChEd=? AMKfQjUjYh[dUAW?^AdI", ["O"]="MKjEh;Y9Q;CA?KAUOWWUfOjKjGfIYQO[I", ["P"]="UMfOdO^IKAA=?9A;QCbGfQj[j`hdbbW[SUSOW", ["Q"]="OM^IWAU?YAdEhKjUhWdUUQOCC9?5?3A3E5G9GI?UAYE", ["R"]="UMfOdO^IKAA=?9A;Q?[GfQjYj^hbbb[^UYSMUQOQESAW?[AbI", ["S"]="K3?;EI[KhGjCdC`E[SOUGQAC?=A9E7M", ["T"]="IG^?`=d?hEjYh^j ShGECA;?7A5I7K?I", ["U"]="S=[9^7b9h?jChEd?EAAI?OCSK^j Y[UAW?^AdI", ["V"]="Q=[9^7b9h?jChEd?IA?IASM[d[hWjSdS`UY^S", ["W"]="[=[9^7b9h?jChEdC? WjC? WjS? pjlh`YS?", ["X"]="SC^?^=`?hCjKhM^IEKAO?WAYIWKSK bdbh`jWhO^CE;?7?5A5E", ["Y"]="Q=[9^7b9h?jChEd?I?EC?G?OEUOY[ ^jK1G)C'A)C3G9M?^I", ["Z"]="MM^IWAU?YAdEhQjUhWdW[QMCA9?7A7E9G?GCEG?G9C/?);'9);3?9E?WI", ["["]="?;r;1 =r=1 ;rIr ;1I1", ["\\"]="?3jO9", ["]"]="?ErE1 GrG1 9rGr 91G1", ["^"]="C?^CdG^ 9WCbMW CbC?", ["_"]="C3;S;", ["`"]="9Ej?bA^C`Ab", ["a"]="CEKCO?Q7O3I3E5A9?AAGQEGEAG?MASI", ["b"]="?3I?^AdAh?j;h9d5M5A9?AECQGGOI", ["c"]="9AM?Q7O3I5A??ECII", ["d"]="CEKCO;Q7O3I5A9?AAOj GQEGEAG?MASI", ["e"]="75C9E=K=O9Q5O3K5A=?AAGI", ["f"]="33I?YCdChAj=h;d7S)-))+'/)1/3A5?9?=ACI", ["g"]="AEKCO;Q7O3I5A9?=?CC GQ;-9)5'3)53QI", ["h"]="A3I=YAdAh?j;h9d3? 3?7I;O?QCQEOCECAE?KAQI", ["i"]="1:Z 3I7Q3E3A5?;AAI", ["j"]="1:Z 3I7Q+-))%'#)%3AI", ["k"]="?3I=YAdAh?j;h9d3? 3?;OCQEOEK;I ;I?GC?IAOI", ["l"]="33I?^AdAh?j;h9d5M5A7?=ACI", ["m"]="U3I7O;Q=O9? ;EAOIQKMG? IEOOSQWQYOWEWAY?`AfI", ["n"]="G3I7O;Q=O9? ;EAOEQIQKOIEIAK?QAWI", ["o"]="??Q;Q5M3I5A=?CCEKCO?Q=O?GIEOI", ["p"]="A3I9S+' 7K9O=QEOGGEC?? 7AA?KCQI", ["q"]="AEKCO;Q7O3I5A9?AA GQ9-9);'?)A/A=QI", ["r"]="=3I9S9O?OAM?CA?GAMI", ["s"]="93I9S9O?E?A;? 3A7???CAII", ["t"]="53I;W Aj5A7?;??AEI 5YCY", ["u"]="A3I7Q3A5?9?=AEK GQCECAE?KAQI", ["v"]="A3I7Q5A7??ACEEQ EQIGQI", ["w"]="M9Q5M3G5?9?AE EQAEAAC?G?OEQQ QQUG^I", ["x"]="C3I7O?QAOAAC?I?OCSI MOKQGQ;?7?5A", ["y"]="A3I7Q3A5?9?=AEK GQ;-9)5'3)53QI", ["z"]="?3I7O;Q?QCMAE=A7?;==39)5'3)53OI", ["{"]="?ErAp=j=fC[CW?S Ap?hE^EYCU;QCMEIEE?;A3 ?OCKCG===9?5E1", ["|"]="3;r;1", ["}"]="?=rApEjEf?[?WCS ApCh=^=Y?UGQ?M=I=EC;A3 CO?K?GE=E9C5=1", ["~"]="S9K;U?WCWSM[O^S 9O;SCUOMWK[M^W", ["ı"]="13I7Q3E3A5?;AAI", ["İ"]="EOIGSC^CdGjKjOdMSGECA??7A5I7K?I Bp", ["ş"]="93I9S9O?E?A;? 3A7???CAII >??;B8?5:5", ["Ş"]="K3?;EI[KhGjCdC`E[SOUGQAC?=A9E7M D?E;H8E5@5", ["ç"]="9AM?Q7O3I5A??ECII >??;B8?5:5", ["Ç"]="KK^MYU[W`UhKjEhAd;Y9I;CA?KAQI H?I;L8I5D5", ["ğ"]="AEKCO;Q7O3I5A9?=?CC GQ;-9)5'3)53QI :[>WFWJ[", ["Ğ"]="Q3??IESIbIhEjAdCYGWOWUYY`WIQAC?=A9E7M >tBpJpNt", ["ö"]="??Q;Q5M3I5A=?CCEKCO?Q=O?GIEOI ;W GW", ["Ö"]="MKjEh;Y9Q;CA?KAUOWWUfOjKjGfIYQO[I Dp Pp", ["ü"]="A3I7Q3A5?9?=AEK GQCECAE?KAQI <W HW", ["Ü"]="S=[9^7b9h?jChEd?EAAI?OCSK^j Y[UAW?^AdI Gp Sp", ["á"]="CEKCO?Q7O3I3E5A9?AAGQEGEAG?MASI @WG]", ["é"]="75C9E=K=O9Q5O3K5A=?AAGI :WA]", ["ó"]="??Q;Q5M3I5A=?CCEKCO?Q=O?GIEOI >WE]", ["ú"]="A3I7Q3A5?9?=AEK GQCECAE?KAQI ?WF]", ["ñ"]="G3I7O;Q=O9? ;EAOEQIQKOIEIAK?QAWI =WA[IWM[", ["Á"]="K3?7ACOQjQ?KKAS=S;Q;M=IGAM?W? BoIu", ["É"]="KObQ^U^W`UhOjAh?^CWIU=S9M9G=AI?OAUI EoLu", ["Í"]="EOIGSC^CdGjKjOdMSGECA??7A5I7K?I ?oFu", ["Ó"]="MKjEh;Y9Q;CA?KAUOWWUfOjKjGfIYQO[I GoNu", ["Ú"]="S=[9^7b9h?jChEd?EAAI?OCSK^j Y[UAW?^AdI JoQu", ["Ñ"]="S=[9^7b9h?jChEd=? AMKfQjUjYh[dUAW?^AdI EpItQpUt", ["â"]="CEKCO?Q7O3I3E5A9?AAGQEGEAG?MASI ;[?WGWK[", ["í"]="13I7Q3E3A5?;AAI 8V>[", ["¿"]="MW?UAWCYAW;O7A9?=AESMSQQSMS G7C9AACEII U`", ["¡"]="9;7=9AQ ;9AQ ;799AQ E`"},
    piksel = {["A"]="7213112115211031563151551", ["B"]="7011711516212145165121751", ["C"]="7116102151761", ["D"]="70117115162151751", ["E"]="70171021614411761", ["F"]="7017102161441", ["G"]="711610215443165131751", ["H"]="7011761171451", ["I"]="70171321607314731", ["J"]="7611605121751", ["K"]="601175111421133111421351146115711", ["L"]="701171761", ["M"]="7011761172211421113115311", ["N"]="70117611712112311341145115611", ["O"]="71151021562151751", ["P"]="70117115162121451", ["Q"]="71151021562144511561117416711", ["R"]="70117115162121451351146115711", ["S"]="711510212145165121751", ["T"]="701713216", ["U"]="7011661161751", ["V"]="70114611415115511261146113711", ["W"]="70117611734112511451116115611", ["X"]="70111611112115211231143113411251145111611561107116711", ["Y"]="70111611112115211231143113414", ["Z"]="701715211431134112511161207112751", ["a"]="513314414153106111731", ["b"]="50117133144131731", ["c"]="5134104131741", ["d"]="54117133104131731", ["e"]="513310413441215311741", ["f"]="42121121603112321", ["g"]="513410413441517311931", ["h"]="50117232114114414", ["i"]="311110321141407112711", ["j"]="431112321341508111921", ["k"]="5011743113411152136114711", ["l"]="30121121607112711", ["m"]="503151311331124144414", ["n"]="50315232114114414", ["o"]="51331041344131731", ["p"]="50317133144131731", ["q"]="51341041344161731", ["r"]="50315232114114411", ["s"]="513410411153146110741", ["t"]="511160311232146112721", ["u"]="50314431536111721", ["v"]="503134313161136112711", ["w"]="503144314251217113711", ["x"]="5031143111411341125111611361107114711", ["y"]="503134316163108111931", ["z"]="5035134112511161207112731", ["0"]="7115102156215531144113511261217113731", ["1"]="621171211031107213731", ["2"]="7115102116212145105131761", ["3"]="71151021162122441651206111751", ["4"]="70114521614416411", ["5"]="701710213145165120761", ["6"]="7214112110314145165121751", ["7"]="7017152114311341125111612", ["8"]="71151021262121451051265121751", ["9"]="7115102126214145156111741", ["!"]="101150711", ["\""]="4", ["#"]="721174117032133115321052135115521", ["$"]="5211712113221031114113411451106213611", ["%"]="701226111521244113511261156221711", ["&"]="4", ["'"]="4", ["("]="421211211031316112721", [")"]="401212211331326110721", ["*"]="71211521133130431443116115611", ["+"]="5221504213421", [","]="215120711", ["-"]="70471", ["."]="10611", ["/"]="76111521143113411251116110711", [":"]="102110611", [";"]="4", ["<"]="65111321113110411151136115711", ["="]="503510551", [">"]="60111221143115411451126110711", ["?"]="71151021162115311342135113711", ["@"]="721311211521103133321631124115411352116112731", ["["]="4", ["\\"]="4", ["]"]="4", ["^"]="4", ["_"]="70771", ["{"]="4", ["|"]="4", ["}"]="4", ["~"]="4", ["Ğ"]="72032111151210215443165131751", ["Ş"]="7115102121451651217512821", ["İ"]="730180131413107314731", ["Ö"]="720124012111131115111021562151751", ["Ç"]="71161021517612821", ["Ü"]="720114011011661161751", ["ğ"]="500114011113113410413441517311931", ["ş"]="5134104111531461107412821", ["ı"]="30321141407112711", ["ö"]="5111131111331041344131731", ["ç"]="51341041317412821", ["ü"]="5111131110314431536111721", ["Á"]="74012212112115211031563151551", ["É"]="7401201171131512114411761", ["Í"]="7401201415121321607314731", ["Ó"]="7401211315111021562151751", ["Ú"]="74011011661161751", ["Ñ"]="7102140210117611712112311341145115611", ["á"]="5311113314414153106111731", ["é"]="5311113310413441215311741", ["í"]="321110321141407112711", ["ó"]="531111331041344131731", ["ú"]="531110314431536111721", ["ñ"]="5112141110315232114114414", ["¿"]="73111331224111511061166111751", ["¡"]="101110315", ["Â"]="4", ["â"]="4"},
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
            for a, b, c, e in d:sub(2):gmatch("(%d)(%d)(%d)(%d)") do g.r[#g.r + 1] = {tonumber(a) * 3, 24 - tonumber(b) * 3, tonumber(c) * 3, tonumber(e) * 3} end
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
    local O = {txt = "", tip = 1, boy = 3, kal = 0.25, gec = 1, c1 = 3, c2 = 9, tek = 1, yon = 1, blok = "Neon", levha = false, takip = true, bak = 1, yer = 1, yuk = 2, canli = false, akan = false}
    pcall(function() if isfile(FA) then local d = HS:JSONDecode(readfile(FA)); for k, v in pairs(O) do if type(d[k]) == type(v) then O[k] = d[k] end end end end)
    local function sinir(v, a, b, d) return (type(v) == "number" and v == v) and math.clamp(v, a, b) or d end
    O.tip = math.floor(sinir(O.tip, 1, 5, 1)); O.boy = sinir(O.boy, 1, 12, 3); O.kal = sinir(O.kal, 0.2, 1.5, 0.25); O.gec = math.floor(sinir(O.gec, 0, 8, 1)); O.yuk = sinir(O.yuk, -5, 100, 2)
    O.yon = O.yon == 2 and 2 or 1; O.bak = O.bak == 2 and 2 or 1; O.yer = math.floor(sinir(O.yer, 1, 3, 1)); O.akan = false; O.canli = false
    for _, k in ipairs({"c1", "c2", "tek"}) do O[k] = math.floor(sinir(O[k], 1, #PAL, 1)) end
    local ENC = 60   -- en fazla harf
    local function harfler(s) local l = {}; pcall(function() for _, c in utf8.codes(s) do l[#l + 1] = utf8.char(c) end end) return l end
    do local l = harfler(O.txt); if #l > ENC then O.txt = table.concat(l, "", 1, ENC) end end
    local kay = 0
    local function kaydet() kay = kay + 1; local n = kay; task.delay(1, function() if n == kay then pcall(function() writefile(FA, HS:JSONEncode(O)) end) end end) end
    local Y = {p = {}, faz = 0}   -- p: anahtar -> {m = model, e = parca, c = renk}
    GENV.SPRB_YAZI = Y
    Y.O = O; Y.TIP = TIP; Y.GEC = GEC
    -- ===== YERLESIM: yazi -> parcalar. Sola dayali: sona harf eklenince eskiler yerinden oynamaz =====
    local function genis() local c = A.v2Ctx(); return c and math.min(c.zone.Size.X, c.zone.Size.Z) - 12 or 88 end
    local function plan(txt)
        local f = TIP[O.tip][1]; local ff = f == "kalin" and "ince" or f
        local u = O.boy / 21
        local t = math.max(0.2, f == "kalin" and O.kal * 2.2 or f == "cift" and O.kal * 0.75 or O.kal)
        local ara = f == "kalin" and O.kal * 1.4 or 0
        local mw, yok = math.min(genis(), O.boy * 24), 0   -- satir en fazla ~25 harf
        local sat, cur, x = {}, {}, 0
        local function yeni() sat[#sat + 1] = {l = cur, w = x}; cur = {}; x = 0 end
        for _, ch in ipairs(harfler(txt)) do
            if ch == "\n" then yeni()
            elseif ch == " " then cur[#cur + 1] = {x = x, w = 11 * u, bos = true}; x = x + 11 * u
            elseif ch ~= "\r" then
                local g = glif(ff, ch)
                if g then
                    local w = g.w * u + ara
                    if x + w > mw and #cur > 0 then   -- satir doldu: son bosluktan, yoksa harften bol
                        local k; for i = #cur, 1, -1 do if cur[i].bos then k = i break end end
                        local kal = {}
                        if k then for i = k + 1, #cur do kal[#kal + 1] = cur[i] end; for i = #cur, k, -1 do cur[i] = nil end; x = #cur > 0 and cur[#cur].x + cur[#cur].w or 0 end
                        yeni()
                        for _, h in ipairs(kal) do h.x = x; cur[#cur + 1] = h; x = x + h.w end
                    end
                    cur[#cur + 1] = {x = x, w = w, g = g, ch = ch}; x = x + w
                else yok = yok + 1 end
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
        if #it == 0 then return {it = it, yok = yok, harf = 0} end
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
        return {it = it, yok = yok, harf = nh, x0 = mnx, x1 = mxx, y0 = mny, y1 = mxy, cx = (lx0 + lx1) / 2, by = ly0, h = ly1 - ly0, w = lx1 - lx0}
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
        return p, y
    end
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
            if #ms > 0 then ok, e = pcall(SR.go, ms, {name = L("YAZI", "TEXT", "TEXTO"), follow = true, yz = yz}) end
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
        local l = K.yazi.yer({box = box}, c.zone)
        local zl = CFrame.new(l.Position - Vector3.new((a.X + b.X) / 2, a.Y, (a.Z + b.Z) / 2)) * R
        local got, eks = {}, 0
        for s0 = 1, #add, 200 do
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
        local ok = pcall(function() rf:InvokeServer(pk) end)
        if ok then for _, u in ipairs(up) do u[1].c = u[2] end end
        return #pk
    end
    local function uygula(P)   -- istenen yazi ile duran yaziyi karsilastir, sadece farki yap
        local t0 = os.clock()
        local n0 = sayac()
        local want, add, rem = {}, {}, {}
        for _, e in ipairs(P.it) do want[e.k] = e; if not Y.p[e.k] then add[#add + 1] = e end end
        for k, v in pairs(Y.p) do if want[k] then v.e = want[k] else rem[#rem + 1] = v.m end end
        if #add == 0 and #rem == 0 then Y.P = P; boya(); return true end
        local c = A.v2Ctx(); if not c then return nil, L("Arsa yok", "No plot", "Sin parcela") end
        local yeni = #rem >= n0   -- eskiden kalan yok: bastan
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
                got, B, eks = arsada(add, (CFrame.new(z.Position):Inverse() * z):Inverse() * R, P)
            end)
            if not ok then log("YAZI HATASI: " .. tostring(e)) got, B = nil, "?" end
            if bizim and not dur() then Y.kilit = nil return nil, L("Durdurulamad\u{0131}", "Could not stop", "No se pudo parar") end
            Y.kilit = nil
            if not got then return nil, B end
            local kal, kl = gotur(got, B, simdi())
            if kal > 0 then local l, no = {}, {}; for _, q in ipairs(kl) do l[#l + 1] = q.m; no[q.m] = true end; A.busy = true; sil(l); A.busy = false; for e2, m in pairs(got) do if no[m] then got[e2] = nil end end; eks = eks + kal end
            if #rem > 0 then A.busy = true; sil(rem); A.busy = false end
        end
        for e, m in pairs(got) do Y.p[e.k] = {m = m, e = e, c = renk(e, P)} end
        Y.P = P
        ozellik(got)
        if not yeni then boya() end
        K.yazi.birak(Y.el)
        log(string.format("YAZI | %s | +%d -%d blok, eksik %d, toplam %d | %.1f sn", yeni and "bastan" or "guncelleme", #add - eks, #rem, eks, (sayac()), os.clock() - t0))
        if eks > 0 then A.notify(eks .. L(" par\u{00E7}a konamad\u{0131}, tekrar YAP'a bas", " pieces missing, press BUILD again", " piezas faltan, pulsa CREAR")) end
        if yeni and not O.takip then   -- takip kapali: bir kere yerine goturulur, orada kalir
            local p, y = hedef()
            local G = eskiB and ePx and (eskiB * CFrame.new(ePx.cx, ePx.by, 0) * CFrame.new(-P.cx, -P.by, 0)) or p and taban(P, p, y)
            local _, ms = sayac(); local ev; for _, v in pairs(Y.p) do ev = v break end
            if G and ev then SR.go(ms, {name = L("YAZI", "TEXT", "TEXTO"), to = {ev.m, G * ev.e.cf}}) end
        end
        return true
    end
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
    Y.yap = calis; Y.takip = takip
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
        PV = {f = f, c = A.RunS.Heartbeat:Connect(function() pcall(yaz) end), n = #pr}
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
        local nt = lab(row(56), 0, 1, 10); nt.TextColor3 = C(150, 155, 170); nt.TextYAlignment = Enum.TextYAlignment.Top
        local function ac(v) return v and L("A\u{00C7}IK", "ON", "SI") or L("KAPALI", "OFF", "NO") end
        local son, sonP
        draw = function()
            local im = O.txt .. "|" .. O.tip .. "|" .. O.boy .. "|" .. O.kal .. "|" .. tostring(O.levha) .. O.blok .. tostring(O.canli)
            if im ~= son then son = im; sonP = plan(O.txt) end
            local n = sayac()
            local nh = #harfler(O.txt)
            st.Text = Y.is and L("Yap\u{0131}l\u{0131}yor...", "Building...", "Creando...")
                or nh .. " / " .. ENC .. L(" harf", " letters", " letras") .. "   " .. L("Gereken blok: ", "Blocks needed: ", "Bloques: ") .. #sonP.it .. "   " .. L("Sende: ", "You have: ", "Tienes: ") .. math.max(0, GENV.SPRB_Avail(O.blok .. "Block"))
                    .. (sonP.yok > 0 and "\n" .. sonP.yok .. L(" harf bu yaz\u{0131} tipinde yok", " characters not in this font", " letras no existen en esta fuente") or #sonP.it > 700 and "\n" .. L("\u{00C7}ok blok: kurmak uzun s\u{00FC}rer", "Many blocks: takes longer", "Muchos bloques: tarda m\u{00E1}s") or Y.tk and "\n" .. L("Seni takip ediyor", "Following you", "Te sigue") or n > 0 and "\n" .. L("Yerinde duruyor", "Standing still", "Est\u{00E1} quieto") or "")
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
            tM.Text = L("Blok: ", "Block: ", "Bloque: ") .. GENV.SPRB_MN(O.blok)
            for i, e in ipairs(gB) do e.s.Enabled = i == O.gec end
            tR.Text = O.gec == 8 and (Y.ik and L("KEND\u{0130} GE\u{00C7}\u{0130}\u{015E}\u{0130}N: 2. rengi se\u{00E7}", "YOUR BLEND: pick colour 2", "TU DEGRADADO: color 2") or L("KEND\u{0130} GE\u{00C7}\u{0130}\u{015E}\u{0130}N: 1. rengi se\u{00E7}", "YOUR BLEND: pick colour 1", "TU DEGRADADO: color 1")) or L("TEK RENK", "ONE COLOUR", "UN COLOR")
            for i, b in ipairs(rk) do b.Text = O.gec == 0 and i == O.tek and "\u{2713}" or O.gec == 8 and (i == O.c1 and "1" or i == O.c2 and "2") or "" end
            bD.Text = O.yon == 1 and L("Ge\u{00E7}i\u{015F}: soldan sa\u{011F}a", "Blend: left to right", "Degradado: izq. a der.") or L("Ge\u{00E7}i\u{015F}: yukar\u{0131}dan a\u{015F}a\u{011F}\u{0131}", "Blend: top to bottom", "Degradado: arriba abajo")
            bA.Text = L("Akan renk: ", "Flowing colour: ", "Color fluye: ") .. ac(O.akan); bA.BackgroundColor3 = O.akan and GRN or DRK
            nt.Text = L("Yaz\u{0131}, boy, yaz\u{0131} tipi ve blok de\u{011F}i\u{015F}ince YAP'a (G\u{00DC}NCELLE) bas. Renk, yer ve y\u{00FC}kseklik hemen de\u{011F}i\u{015F}ir. Akan renk 3 saniyede bir boyar, boya aleti elinde kal\u{0131}r.", "After changing text, size, font or block press BUILD (UPDATE). Colour, place and height change at once. Flowing colour paints every 3 seconds and keeps the paint tool in your hand.", "Tras cambiar texto, tama\u{00F1}o, fuente o bloque pulsa CREAR (ACTUALIZAR). Color, lugar y altura cambian al instante. El color que fluye pinta cada 3 segundos con la herramienta en la mano.")
        end
        Y.draw = draw
        tb:GetPropertyChangedSignal("Text"):Connect(function()
            local l = harfler(tb.Text)
            if #l > ENC then tb.Text = table.concat(l, "", 1, ENC) return end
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
