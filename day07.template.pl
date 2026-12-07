:- use_module(library(clpq)).
:- style_check(-singleton).
:- initialization(main, main).

at(P, P).
from((X,Y), (DX,DY), (A,B)) :- {X = A+DX, Y = B+DY}.
between((X,Y), ((A,B),(C,D))) :- {2*X = A+C, 2*Y = B+D}.

main :-
    {{instructions}},
    P_SHOVEL = (SX,SY), P_X = (XX,XY),
    maplist(number, [SX,SY,XX,XY]),
    format('~w,~w~n~w,~w~n', [SX,SY,XX,XY]).
