:- use_module(library(clpq)).
:- style_check(-singleton).
:- initialization(main, main).

main :-
    { {{constraints}} },
    maplist(number, [X_SHOVEL, Y_SHOVEL, X_X, Y_X]),
    format('~w,~w~n~w,~w~n', [X_SHOVEL, Y_SHOVEL, X_X, Y_X]).
